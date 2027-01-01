import QtQuick
import "../common"

// A year of days, a week a column (squares.frag). `days` is
// [{ date: "2026-12-30", count, level 0..4 }], in order.
Item {
    id: root

    property var days: []
    property bool want: true
    property real come: 1
    readonly property var over: root.hit >= 0 && root.hit < root.days.length ? root.days[root.hit] : null
    signal clicked

    property int hit: -1
    // Which day of the week the first one is, Sunday first, as GitHub has it.
    readonly property int lead: root.days.length > 0 ? root.dateOf(root.days[0]).getDay() : 0
    readonly property int weeks: Math.max(1, Math.ceil((root.lead + root.days.length) / 7))
    readonly property real pitch: root.width / root.weeks
    implicitHeight: Math.round(root.pitch * 7) + 18

    function dateOf(d) {
        const p = String(d.date).split("-").map(Number);
        return new Date(p[0], p[1] - 1, p[2]);
    }

    // The months over their first week; none that would touch the next.
    readonly property var months: {
        const out = [];
        let last = -1;
        for (let i = 0; i < root.days.length; i += 7) {
            const date = root.dateOf(root.days[i]), m = date.getMonth(), col = Math.floor((root.lead + i) / 7);
            if (m === last)
                continue;
            last = m;
            if (col > root.weeks - 3)
                break;
            if (out.length > 0 && col - out[out.length - 1].col < 3)
                out.pop();
            out.push({
                col: col,
                name: I18n.lang === "ja" ? (m + 1) + "月" : I18n.cap(date.toLocaleDateString(I18n.locale, "MMM").replace(".", ""))
            });
        }
        return out;
    }
    Repeater {
        model: root.months
        delegate: Txt {
            required property var modelData
            x: modelData.col * root.pitch
            height: 14
            text: modelData.name
            font.pixelSize: 11
            color: Theme.text3
        }
    }

    Canvas {
        id: sheet
        width: root.weeks
        height: 7
        visible: false
        renderTarget: Canvas.Image
        antialiasing: false
        onPaint: {
            const c = sheet.getContext("2d");
            c.clearRect(0, 0, sheet.width, sheet.height);
            root.days.forEach((d, i) => {
                c.fillStyle = Qt.rgba(d.level / 4, 1, 0, 1);
                c.fillRect(Math.floor((root.lead + i) / 7), (root.lead + i) % 7, 1, 1);
            });
        }
        onWidthChanged: sheet.requestPaint()
        onAvailableChanged: sheet.requestPaint()
        Connections {
            target: root
            function onDaysChanged() {
                sheet.requestPaint();
            }
        }
    }
    ShaderEffectSource {
        id: sheetKept
        width: root.weeks
        height: 7
        visible: false
        smooth: false
        sourceItem: sheet
        textureSize: Qt.size(root.weeks, 7)
    }
    ShaderEffect {
        id: year
        y: 18
        width: root.width
        height: Math.round(root.pitch * 7)
        visible: root.days.length > 0
        readonly property vector2d size: Qt.vector2d(width, height)
        readonly property vector2d grid: Qt.vector2d(root.weeks, 7)
        readonly property vector2d at: root.hit < 0 ? Qt.vector2d(-9, -9) : Qt.vector2d(Math.floor((root.lead + root.hit) / 7), (root.lead + root.hit) % 7)
        readonly property vector2d now: Qt.vector2d(Math.floor((root.lead + root.days.length - 1) / 7), (root.lead + root.days.length - 1) % 7)
        readonly property real side: root.pitch - 2.1
        readonly property real t: glints.t
        readonly property real come: root.come
        readonly property real kind: Theme.ryoku ? 1 : 0
        readonly property real day: Theme.light ? 1 : 0
        readonly property color accent: Theme.accent
        readonly property color line: Theme.text1
        readonly property color gold: Theme.gold
        readonly property var data: sheetKept
        fragmentShader: Qt.resolvedUrl("../shaders/squares.frag.qsb")
    }
    // Only ice glints; stamps lie still.
    Pulse {
        id: glints
        anchors.fill: parent
        want: root.want && !Theme.ryoku
    }
    MouseArea {
        anchors.fill: year
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onPositionChanged: m => {
            const i = Math.floor(m.x / root.pitch) * 7 + Math.max(0, Math.min(6, Math.floor(m.y / root.pitch))) - root.lead;
            root.hit = i >= 0 && i < root.days.length ? i : -1;
        }
        onExited: root.hit = -1
        onClicked: root.clicked()
    }
}
