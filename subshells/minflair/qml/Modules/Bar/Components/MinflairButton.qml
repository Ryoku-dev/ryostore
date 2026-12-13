import QtQuick
import "../../../Core"
import "../../../Core/Components"
import "../../../Core/Services"
import ".."

BarButton {
    id: root

    property int iconSize: Constants.size2Xl + 4
    property bool enableIntervalAnim: true

    widgetId: "dashboard"
    implicitWidth: minflair.implicitWidth
    implicitHeight: minflair.implicitHeight
    height: implicitHeight

    AnimatedMinflair {
        id: minflair

        anchors.centerIn: parent
        iconSize: root.iconSize
        enableIntervalAnim: root.enableIntervalAnim

        Behavior on scale {
            NumberAnimation {
                duration: Constants.animFast
                easing.type: Easing.OutQuad
            }

        }

    }

}
