import QtQuick

// A round glyph button. on fills it with volt.
Item {
    id: root
    property string icon: ""
    property bool on: false
    property real size: 40
    property real iconSize: size * 0.5
    property color tone: Look.volt
    property string tip: ""
    property alias press: press
    signal clicked()
    signal altClicked()
    implicitWidth: Look.px(size); implicitHeight: Look.px(size)
    scale: 1 - 0.07 * press.flash
    Accessible.role: Accessible.Button
    Accessible.name: tip || icon
    Accessible.onPressAction: root.clicked()
    readonly property bool lit: on || press.flash > 0.02
    Capsule {
        anchors.fill: parent
        rim: Look.px(3)
        rimColor: press.hot ? Look.rimHi : Look.rim
        fill: root.lit ? (press.flash > 0.02 ? Look.volt : root.tone) : Look.panel
    }
    Icon { anchors.centerIn: parent; name: root.icon; size: root.iconSize; color: root.lit ? Look.readable(root.tone) : Look.paper }
    Press {
        id: press; anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onActed: m => m && m.button === Qt.RightButton ? root.altClicked() : root.clicked()
    }
}
