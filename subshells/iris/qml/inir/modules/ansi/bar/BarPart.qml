pragma ComponentBehavior: Bound

import QtQuick
import inir.modules.common
import inir.modules.ansi.style

// One part of a status line. It says how many cells it wants at each level of tightness, and the line gives every part
// the same level: 0 its name, its gauge and its value; 1 no gauge; 2 the value alone.
MouseArea {
    id: root

    property string partId: ""
    property string label: ""           // what it does, for a reader and the hint
    property string name: ""            // the short word before it
    property string value: ""
    property bool raw: true
    property real gauge: -1
    property color tone: Tui.fg
    property color gaugeTone: Tui.accent
    // The colour the person gave this part, over what it would be written in.
    readonly property string given: String(Config.options?.ansi?.bar?.tones?.[root.partId] ?? "")
    readonly property color accent: Tui.tint(root.given, Tui.dress("bar").accent)
    readonly property color ink: Tui.tint(root.given, root.tone)
    property bool strong: false
    property bool filled: false         // written in reverse
    property bool wanted: true
    // A part that takes what room is left, from `least` up to `most` cells.
    property bool elastic: false
    property int least: 8
    property int most: 40
    // Set by the line.
    property int level: 0
    property int room: 0
    property bool names: true
    property bool gauges: true
    property bool open: false
    // A part that draws itself says its width in cells, and whether it can do with `least` of them.
    property int own: -1
    property bool shrinks: false
    readonly property int gaugeCols: Math.round(Tui.clamp(Number(Config.options?.ansi?.bar?.gaugeWidth ?? 5), 3, 16))
    default property alias content: inside.data
    signal used(int button)
    signal turned(int by)

    readonly property bool showsName: root.names && root.name.length > 0 && root.level < 2
    readonly property bool showsGauge: root.gauges && root.gauge >= 0 && root.level < 1
    function colsAt(level: int): int {
        if (!root.wanted) return 0
        if (root.own >= 0) return root.shrinks ? Math.min(root.least, root.own) : root.own
        const text = root.elastic ? root.least : root.value.length
        return text + (root.names && root.name.length > 0 && level < 2 ? root.name.length + (text > 0 || root.gauge >= 0 ? 1 : 0) : 0)
            + (root.gauges && root.gauge >= 0 && level < 1 ? root.gaugeCols + 1 : 0) + (root.filled ? 2 : 0)
    }
    readonly property int cols: root.elastic && root.wanted ? Math.max(Math.min(root.least, root.wish), Math.min(root.wish, root.room)) : root.colsAt(root.level)
    readonly property int wish: Math.min(root.most, root.own >= 0 ? root.own : root.value.length + (root.showsName ? root.name.length + 1 : 0))

    visible: root.wanted
    width: root.cols * Tui.cw
    height: Tui.ch
    hoverEnabled: true
    acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
    cursorShape: Qt.PointingHandCursor
    onClicked: mouse => root.used(mouse.button)
    property real _turn: 0
    onWheel: wheel => {
        root._turn += wheel.angleDelta.y || wheel.angleDelta.x
        const steps = Math.trunc(root._turn / 120)
        if (steps === 0) return
        root._turn -= steps * 120
        root.turned(steps)
    }
    Accessible.role: Accessible.Button
    Accessible.name: root.label + (root.value.length > 0 ? " " + root.value : "")
    Accessible.onPressAction: root.used(Qt.LeftButton)

    Rectangle {
        anchors.fill: parent
        anchors.leftMargin: root.filled ? 0 : -Tui.cw
        anchors.rightMargin: root.filled ? 0 : -Tui.cw
        color: root.filled ? root.ink : root.open ? Tui.cursorRow : root.containsMouse ? Tui.hover : "transparent"
    }
    Row {
        visible: root.own < 0
        x: root.filled ? Tui.cw : 0
        TText { id: word; visible: root.showsName; width: implicitWidth + Tui.cw; elide: Text.ElideNone; label: true; say: root.name; color: root.open ? root.accent : Tui.dim }
        TGauge { visible: root.showsGauge; width: Tui.cw * root.gaugeCols; value: Math.max(0, root.gauge); tone: Tui.tint(root.given, root.gaugeTone); end: tone }
        Item { visible: root.showsGauge; width: Tui.cw; height: 1 }
        TText {
            width: root.elastic ? Math.max(0, root.width - (word.visible ? word.width : 0)) : implicitWidth
            elide: root.elastic ? Text.ElideRight : Text.ElideNone
            label: !root.raw
            say: root.value
            color: root.filled ? Tui.inkOn(root.ink) : root.open ? root.accent : root.ink
            font.bold: root.strong
        }
    }
    Item { id: inside; anchors.fill: parent }
}
