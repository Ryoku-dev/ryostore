import QtQuick
import "../../../kit"

// One entry of a list: solid paper when it is the current one.
Item {
    id: root
    property string text: ""
    property string note: ""
    property bool current: false
    property bool busy: false
    default property alias extra: tail.data
    readonly property color ink: current ? Look.ground : Look.paper
    signal clicked()
    height: Look.px(44)
    activeFocusOnTab: true
    Accessible.role: Accessible.Button; Accessible.name: text + (note ? ", " + note : ""); Accessible.onPressAction: root.clicked()
    Keys.onReturnPressed: press.fire()
    Keys.onSpacePressed: press.fire()
    Rectangle { anchors.fill: parent; color: root.current ? Look.paper : press.containsMouse || root.activeFocus ? Look.alpha(Look.paper, 0.1) : "transparent" }
    Rectangle { width: parent.width; height: 1; anchors.bottom: parent.bottom; color: root.activeFocus ? Look.paper : Look.line }
    Press { id: press; anchors.fill: parent; onActed: root.clicked() }
    Say { x: Look.px(10); width: parent.width - x - tail.width - Look.px(20) - tag.width - Look.px(10); anchors.verticalCenter: parent.verticalCenter; size: 14; weight: root.current ? 680 : 500; color: root.ink; text: root.text }
    Say { id: tag; anchors { right: tail.left; rightMargin: Look.px(10); verticalCenter: parent.verticalCenter } voice: "micro"; size: 10; color: root.current ? Look.ground : Look.ash; text: root.note }
    Row { id: tail; anchors { right: parent.right; rightMargin: Look.px(8); verticalCenter: parent.verticalCenter } spacing: Look.px(6) }
    Scrawl { kind: "circle"; on: root.busy; hot: root.busy; anchors.fill: parent; anchors.margins: Look.px(3); ink: Look.red }
}
