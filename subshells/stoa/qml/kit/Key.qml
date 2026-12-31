import QtQuick

// A button: a hairline pill or box that prints solid under the pointer.
Item {
    id: root
    property string text: ""
    property string icon: ""
    property bool on: false
    property bool danger: false
    property bool pill: false
    property bool bare: false
    property real size: 12
    property bool enabled_: true
    property alias press: press
    signal clicked(var mouse)
    readonly property bool lit: enabled_ && (press.flash > 0.4 || root.on)
    readonly property color ink: lit ? (danger ? "#FFFFFF" : Look.ground) : danger && press.hot ? "#FFFFFF" : Look.paper
    implicitWidth: row.implicitWidth + Look.px(icon && !text ? 14 : 26); implicitHeight: Look.px(32)
    opacity: enabled_ ? 1 : 0.35
    activeFocusOnTab: enabled_
    Keys.onReturnPressed: press.fire()
    Keys.onSpacePressed: press.fire()
    Accessible.role: Accessible.Button; Accessible.name: text || icon; Accessible.onPressAction: root.clicked(null)
    Rectangle {
        anchors.fill: parent; radius: root.pill ? height / 2 : 0
        color: root.lit ? (root.danger ? Look.red : Look.paper) : "transparent"
        border.width: root.bare && !root.lit ? 0 : root.activeFocus ? 2 : 1; border.color: root.danger ? Look.red : root.activeFocus || press.hot ? Look.paper : Look.line
    }
    // under the pointer the ink runs in from the left
    Rectangle {
        visible: !root.lit && root.enabled_; radius: root.pill ? height / 2 : 0
        height: parent.height; width: parent.width * run; property real run: press.containsMouse ? 1 : 0
        color: root.danger ? Look.red : Look.alpha(Look.paper, 0.14)
        Behavior on run { NumberAnimation { duration: Look.quick; easing.type: Easing.OutCubic } }
    }
    Row {
        id: row
        anchors.centerIn: parent; spacing: Look.px(7)
        Icon { visible: root.icon !== ""; name: root.icon; size: root.size * 1.5; color: root.ink; anchors.verticalCenter: parent.verticalCenter }
        Say { visible: root.text !== ""; voice: "micro"; weight: 640; size: root.size; text: root.text; color: root.ink; anchors.verticalCenter: parent.verticalCenter; width: root.width > 0 && implicitWidth > root.width - Look.px(16) ? root.width - Look.px(16) : implicitWidth }
    }
    Press { id: press; anchors.fill: parent; enabled: root.enabled_; onActed: m => root.clicked(m) }
}
