import QtQuick
import "Tacet.js" as Tacet

// A row of Tacet glyphs with their glow: the bodies on a Canvas with the
// reference's own Bézier calls, the glow (each glyph's silhouette blurred
// by its own brightness, tacet_glow.frag then tacet_under.frag) and the
// played line under them. The owner keeps the glyphs and their state for
// the frame (`drawn`: px, S, b, time, wob, amps), sends the brightness with
// send() and asks for a repaint.
Item {
    id: root

    property real k: 1
    property real pad: 0
    property real span: width
    property int count: 18
    // The line, px from the top.
    property real cy: height / 2
    // The played line runs from pad to head; at pad there is none.
    property real head: pad
    property real line: Math.max(1, 1.8 * root.k)
    property var glyphs: []
    property var drawn: []
    // With it, paints are timed into `stats` (Date.now() counts whole ms:
    // averages hold over many paints, maxima are rounded up).
    property bool debug: false
    property var stats: ({
            paints: 0,
            paintMs: 0,
            paintMax: 0,
            rasters: 0,
            rasterMs: 0,
            rasterMax: 0,
            start: 0
        })

    // The glyphs' brightness, one number each (at most 32).
    function send(b) {
        const v = i => b[i] ?? 0;
        glow.b0 = under.b0 = Qt.vector4d(v(0), v(1), v(2), v(3));
        glow.b1 = under.b1 = Qt.vector4d(v(4), v(5), v(6), v(7));
        glow.b2 = under.b2 = Qt.vector4d(v(8), v(9), v(10), v(11));
        glow.b3 = under.b3 = Qt.vector4d(v(12), v(13), v(14), v(15));
        if (root.count > 16) {
            glow.b4 = under.b4 = Qt.vector4d(v(16), v(17), v(18), v(19));
            glow.b5 = under.b5 = Qt.vector4d(v(20), v(21), v(22), v(23));
            glow.b6 = under.b6 = Qt.vector4d(v(24), v(25), v(26), v(27));
            glow.b7 = under.b7 = Qt.vector4d(v(28), v(29), v(30), v(31));
        }
    }
    function repaint() {
        canvas.requestPaint();
    }

    // The glow's first pass, drawn only into its texture.
    ShaderEffect {
        id: glow
        width: root.width
        height: root.height
        property var src: canvas
        readonly property vector2d size: Qt.vector2d(width, height)
        readonly property real pad: root.pad
        readonly property real span: root.span
        readonly property real k: root.k
        readonly property real count: root.count
        property vector4d b0
        property vector4d b1
        property vector4d b2
        property vector4d b3
        property vector4d b4
        property vector4d b5
        property vector4d b6
        property vector4d b7
        readonly property real day: Theme.light ? 1 : 0
        fragmentShader: Qt.resolvedUrl("../shaders/tacet_glow.frag.qsb")
    }
    ShaderEffectSource {
        id: glowPass
        visible: false
        sourceItem: glow
        hideSource: true
        format: ShaderEffectSource.RGBA16F
    }

    // The glow and the played line, under the glyphs. Its brightness is set
    // by send() too: bound to the first pass, each of the eight would cost
    // ten times as much (Sound.qml).
    ShaderEffect {
        id: under
        width: root.width
        height: root.height
        property var glow: glowPass
        property var src: canvas
        readonly property vector2d size: Qt.vector2d(width, height)
        readonly property real pad: root.pad
        readonly property real span: root.span
        readonly property real k: root.k
        readonly property real head: root.head
        readonly property real cy: root.cy
        readonly property real line: root.line
        readonly property real count: root.count
        property vector4d b0
        property vector4d b1
        property vector4d b2
        property vector4d b3
        property vector4d b4
        property vector4d b5
        property vector4d b6
        property vector4d b7
        readonly property real day: Theme.light ? 1 : 0
        fragmentShader: Qt.resolvedUrl("../shaders/tacet_under.frag.qsb")
    }

    // The bodies.
    Canvas {
        id: canvas
        width: root.width
        height: root.height
        renderTarget: Canvas.Image
        renderStrategy: Canvas.Immediate

        onPaint: {
            const x = getContext("2d");
            x.setTransform(1, 0, 0, 1, 0, 0);
            x.clearRect(0, 0, width, height);
            const t0 = root.debug ? Date.now() : 0;
            root.stats.start = t0;
            const n = Math.min(root.glyphs.length, root.drawn.length);
            for (let i = 0; i < n; i++)
                Tacet.paint(x, root.glyphs[i], root.drawn[i], root.cy);
            x.setTransform(1, 0, 0, 1, 0, 0);
            if (root.debug) {
                const ms = Date.now() - t0;
                root.stats.paints++;
                root.stats.paintMs += ms;
                root.stats.paintMax = Math.max(root.stats.paintMax, ms);
            }
        }
        // With the Immediate strategy the glyphs are rasterized before this,
        // on the same thread: the time since onPaint began is the whole cost.
        onPainted: {
            const st = root.stats;
            if (!root.debug || st.start === 0)
                return;
            const ms = Date.now() - st.start;
            st.rasters++;
            st.rasterMs += ms;
            st.rasterMax = Math.max(st.rasterMax, ms);
            st.start = 0;
        }
    }
}
