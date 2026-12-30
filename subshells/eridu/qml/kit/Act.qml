import QtQuick

// The game's button: a rimmed capsule, a round disk with a glyph at the left, italic words.
Item {
    id: root
    property string text: ""
    property string icon: ""
    property color disk: Look.rimHi
    property bool primary: false      // filled with volt
    property bool danger: false
    property bool enabled_: true
    property alias hot: press.hot
    property alias press: press
    signal clicked()
    implicitHeight: Look.px(46)
    implicitWidth: row.implicitWidth + Look.px(icon ? 34 : 44)
    activeFocusOnTab: true
    Keys.forwardTo: press
    opacity: enabled_ ? 1 : 0.45
    scale: 1 - 0.04 * press.flash
    Accessible.role: Accessible.Button
    Accessible.name: text
    Accessible.onPressAction: root.clicked()

    readonly property bool lit: root.primary || press.flash > 0.02
    onPrimaryChanged: Look.beat(root, root.primary && root.visible)
    onVisibleChanged: Look.beat(root, root.primary && root.visible)
    Component.onCompleted: Look.beat(root, root.primary && root.visible)
    Component.onDestruction: Look.beat(root, false)

    Capsule {
        anchors.fill: parent
        rim: Look.px(4)
        rimColor: root.danger ? Look.danger : root.activeFocus ? Look.volt : press.hot ? Look.rimHi : Look.rim
        fill: root.lit ? Look.volt : Look.panel
    }
    Row {
        id: row
        anchors.verticalCenter: parent.verticalCenter
        x: root.icon ? Look.px(9) : (root.width - width) / 2
        spacing: Look.px(10)
        Rectangle {
            visible: root.icon !== ""
            width: Look.px(28); height: width; radius: width / 2
            anchors.verticalCenter: parent.verticalCenter
            color: root.lit && root.disk === Look.rimHi ? Look.onVolt : root.disk
            Icon { anchors.centerIn: parent; name: root.icon; size: 18; color: root.lit && root.disk === Look.rimHi ? Look.volt : "#FFFFFF" }
        }
        Say { voice: "act"; size: 17; text: root.text; color: root.lit ? Look.onVolt : Look.paper; anchors.verticalCenter: parent.verticalCenter }
    }
    Press { id: press; anchors.fill: parent; enabled: root.enabled_; focus: true; onActed: root.clicked() }
}
