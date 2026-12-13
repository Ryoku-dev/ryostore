import QtQuick
import "../../../Core"
import "../../../Core/Windows"
import "../../../Modules/PowerMenu"

// Upstream draws its power menu only inside the bar. Without the minflair bar
// it floats in upstream's OverlayWindow, the same frame its launcher and
// clipboard use when they are not inside the bar.
OverlayWindow {
    id: root

    widgetId: "powerMenu"
    enableShadow: true
    preferredWidth: content.implicitWidth + (contentPadding * 2)
    preferredHeight: content.implicitHeight + (contentPadding * 2)

    PowerMenuContent {
        id: content

        widget: root
        anchors.fill: parent
    }

}
