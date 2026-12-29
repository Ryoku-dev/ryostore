import QtQuick
import "../common"
import "../services"

// Temperature over the next hours: a single 2 px line in the accent, the
// first, lowest and highest points labelled, hour ticks underneath, and a
// crosshair with the exact value under the pointer.
Item {
    id: root

    property var hours: []
    property int hover: -1

    readonly property real padTop: 20
    readonly property real padBottom: 24
    readonly property var temps: root.hours.map(h => h.temp)
    readonly property real lo: Math.min(...root.temps)
    readonly property real hi: Math.max(...root.temps)

    function px(i) {
        return root.hours.length > 1 ? 8 + i * (root.width - 16) / (root.hours.length - 1) : root.width / 2;
    }
    function py(t) {
        const span = Math.max(1, root.hi - root.lo);
        return root.padTop + (1 - (t - root.lo) / span) * (root.height - root.padTop - root.padBottom);
    }
    function labelled(i) {
        const t = root.temps[i];
        return i === 0 || t === root.lo && root.temps.indexOf(t) === i || t === root.hi && root.temps.indexOf(t) === i;
    }

    Accessible.role: Accessible.Chart
    Accessible.name: I18n.t("nextHours") + ": " + root.hours.map(h => I18n.hour(h.time) + " " + Math.round(h.temp) + "°").join(", ")

    Canvas {
        id: line
        anchors.fill: parent
        renderStrategy: Canvas.Cooperative
        onPaint: {
            const ctx = getContext("2d");
            ctx.reset();
            if (root.hours.length < 2)
                return;
            // Recessive baseline
            ctx.strokeStyle = Theme.hairline;
            ctx.lineWidth = 1;
            ctx.beginPath();
            ctx.moveTo(0, height - root.padBottom + 0.5);
            ctx.lineTo(width, height - root.padBottom + 0.5);
            ctx.stroke();
            // Smooth line through the points
            ctx.strokeStyle = Theme.accent;
            ctx.lineWidth = 2;
            ctx.lineJoin = "round";
            ctx.lineCap = "round";
            ctx.beginPath();
            for (let i = 0; i < root.hours.length; i++) {
                const x = root.px(i), y = root.py(root.temps[i]);
                if (i === 0)
                    ctx.moveTo(x, y);
                else {
                    const px = root.px(i - 1), py = root.py(root.temps[i - 1]);
                    const mx = (px + x) / 2;
                    ctx.bezierCurveTo(mx, py, mx, y, x, y);
                }
            }
            ctx.stroke();
        }
        Connections {
            target: root
            function onHoursChanged() {
                line.requestPaint();
            }
            function onWidthChanged() {
                line.requestPaint();
            }
        }
        Connections {
            target: Theme
            function onAccentChanged() {
                line.requestPaint();
            }
        }
    }

    Repeater {
        model: root.hours.length

        delegate: Item {
            id: point
            required property int index
            readonly property real cx: root.px(point.index)
            readonly property real cy: root.py(root.temps[point.index] ?? 0)

            // Marker: 8 px, with a surface ring so it reads on the line.
            Rectangle {
                x: point.cx - 4
                y: point.cy - 4
                width: 8
                height: 8
                radius: 4
                color: Theme.accent
                border.width: 2
                border.color: Theme.card
                visible: root.labelled(point.index) || root.hover === point.index
            }
            Txt {
                visible: root.labelled(point.index) && root.hover < 0
                x: Math.max(0, Math.min(root.width - width, point.cx - width / 2))
                y: point.cy - 20
                text: Math.round(root.temps[point.index] ?? 0) + "°"
                mono: true
                color: Theme.text2
            }
            Txt {
                visible: point.index % 2 === 0 || root.hover === point.index
                x: Math.max(0, Math.min(root.width - width, point.cx - width / 2))
                y: root.height - 18
                text: I18n.hour(root.hours[point.index]?.time)
                mono: true
                color: Theme.text3
            }
        }
    }

    // Crosshair and tooltip
    Rectangle {
        visible: root.hover >= 0
        x: root.px(Math.max(0, root.hover))
        y: root.padTop - 8
        width: 1
        height: root.height - root.padTop - root.padBottom + 8
        color: Theme.hairlineStrong
    }
    Rectangle {
        visible: root.hover >= 0
        readonly property real cx: root.px(Math.max(0, root.hover))
        x: Math.max(0, Math.min(root.width - width, cx - width / 2))
        y: -8
        width: tip.implicitWidth + 16
        height: 24
        radius: Theme.rCtrl
        color: Theme.raised
        border.width: 1
        border.color: Theme.hairline

        Txt {
            id: tip
            anchors.centerIn: parent
            text: root.hover >= 0 ? I18n.hour(root.hours[root.hover]?.time) + "  " + Math.round(root.temps[root.hover] ?? 0) + "°" : ""
            mono: true
        }
    }

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        onPositionChanged: mouse => {
            const n = root.hours.length;
            if (n < 2)
                return;
            const i = Math.round((mouse.x - 8) / ((root.width - 16) / (n - 1)));
            root.hover = Math.max(0, Math.min(n - 1, i));
        }
        onExited: root.hover = -1
    }
}
