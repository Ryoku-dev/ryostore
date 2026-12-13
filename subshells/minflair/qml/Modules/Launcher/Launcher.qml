import QtQuick
import "../../Core"
import "../../Core/Windows"

OverlayWindow {
    id: root

    widgetId: "launcher"
    enableShadow: true
    preferredWidth: content.implicitWidth + (contentPadding * 2)
    preferredHeight: content.implicitHeight + (contentPadding * 2)
    initialFocusItem: content.initialFocusItem
    onWidgetOpened: {
        content.resetLauncher();
    }

    LauncherContent {
        id: content

        widget: root
        anchors.fill: parent
    }

}
