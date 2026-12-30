import QtQuick
import "../../../kit"

// The skewed key at the far left opens the launcher.
Item {
    id: root
    signal clicked()
    implicitWidth: Look.px(62); implicitHeight: Look.px(38)
    scale: 1 - 0.06 * press.flash
    Accessible.role: Accessible.Button; Accessible.name: "Applications"; Accessible.onPressAction: root.clicked()
    Slab { anchors.fill: parent; lean: 0.32; radius: Look.px(12); color: Look.hair }
    Slab { anchors.fill: parent; anchors.margins: 1; lean: 0.32; radius: Look.px(11); color: press.hot ? Look.volt : Look.voltA }
    Slab { anchors.fill: parent; anchors.margins: Look.px(5); lean: 0.32; radius: Look.px(8); color: press.hot || press.flash > 0 ? Look.volt : Look.void_ }
    Row {
        anchors.centerIn: parent; spacing: Look.px(4)
        Repeater {
            model: 3
            Slab {
                required property int index
                width: Look.px(6); height: Look.px(press.hot ? 16 - 3 * Math.abs(index - 1) : 12); lean: 0.32; radius: Look.px(2)
                anchors.verticalCenter: parent.verticalCenter
                color: press.hot || press.flash > 0 ? Look.onVolt : Look.voltA
                Behavior on height { NumberAnimation { duration: Look.snap } }
            }
        }
    }
    Press { id: press; anchors.fill: parent; onActed: root.clicked(); onHotChanged: Look.beat(root, hot) }
    Component.onDestruction: Look.beat(root, false)
}
