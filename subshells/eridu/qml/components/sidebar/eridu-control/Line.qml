import QtQuick
import "../../../kit"

// One thing to pick in a list: the current one is a volt capsule.
Item {
    id: root
    property string icon: ""
    property string text: ""
    property string note: ""
    property bool current: false
    property bool busy: false
    signal clicked()
    default property alias tail: end.data
    implicitHeight: Look.px(42); height: implicitHeight
    activeFocusOnTab: true
    Accessible.role: Accessible.Button; Accessible.name: text + " " + note; Accessible.onPressAction: root.clicked()
    scale: 1 - 0.02 * press.flash
    Rectangle {
        anchors.fill: parent; radius: height / 2
        color: root.current || press.flash > 0.02 ? Look.volt : press.hot ? Look.rim : Look.shell
        Behavior on color { ColorAnimation { duration: Look.snap } }
    }
    FocusRing { on: root.activeFocus }
    readonly property color ink: current || press.flash > 0.02 ? Look.onVolt : Look.paper
    Icon {
        id: glyph; x: Look.px(14); anchors.verticalCenter: parent.verticalCenter; name: root.busy ? "progress_activity" : root.icon; size: 20; color: root.ink
        RotationAnimator on rotation { running: root.busy && root.visible && !Look.calm; from: 0; to: 360; duration: 900; loops: Animation.Infinite; onRunningChanged: if (!running) glyph.rotation = 0 }
    }
    Say { anchors { left: glyph.right; leftMargin: Look.px(10); right: sub.left; rightMargin: Look.px(8); verticalCenter: parent.verticalCenter } size: 14; font.weight: Font.Bold; color: root.ink; text: root.text }
    Say { id: sub; anchors { right: end.left; rightMargin: Look.px(8); verticalCenter: parent.verticalCenter } size: 12; color: root.current ? Look.onVolt : Look.steel; text: root.note; width: Math.min(implicitWidth, root.width * 0.34) }
    Press { id: press; anchors.fill: parent; onPressed: root.forceActiveFocus(); onActed: root.clicked() }
    Keys.onReturnPressed: press.fire()
    Keys.onSpacePressed: press.fire()
    Row { id: end; spacing: Look.px(5); anchors { right: parent.right; rightMargin: Look.px(6); verticalCenter: parent.verticalCenter } }
}
