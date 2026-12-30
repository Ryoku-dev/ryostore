import QtQuick

// Back: the skewed capsule with the red rim, always top left. solid makes it the red close key.
Item {
    id: root
    property bool solid: false
    property string icon: solid ? "close" : "reply"
    signal clicked()
    implicitWidth: Look.px(72); implicitHeight: Look.px(44)
    scale: 1 - 0.06 * press.flash
    Accessible.role: Accessible.Button; Accessible.name: solid ? "Close" : "Back"; Accessible.onPressAction: root.clicked()
    Slab { anchors.fill: parent; lean: 0.28; radius: Look.px(16); color: Look.hair }
    Slab { anchors.fill: parent; anchors.margins: 1; lean: 0.28; radius: Look.px(15); color: press.hot ? Qt.lighter(Look.danger, 1.25) : Look.danger }
    Slab { visible: !root.solid; anchors.fill: parent; anchors.margins: Look.px(5); lean: 0.28; radius: Look.px(11); color: press.flash > 0 ? Look.volt : "#0C0C0C" }
    Icon { anchors.centerIn: parent; name: root.icon; size: 25; color: "#ffffff" }
    Press { id: press; anchors.fill: parent; onActed: root.clicked() }
}
