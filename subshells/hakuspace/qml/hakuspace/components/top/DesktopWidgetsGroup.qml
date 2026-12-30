import QtQuick
import "../../config/UiCatalog.js" as UiCatalog
import "../../services"
import ".."

TopModule {
    required property string screenName
    objectName: "desktop-widgets-launcher"
    icon: UiCatalog.icons.widgets
    visible: DesktopWidgetService.enabled
    tooltip: "Desktop Widgets"
    Accessible.role: Accessible.Button
    Accessible.name: tooltip
    // Ryoku: its desktop places the widgets, HakuSpace's among them.
    onClicked: RyokuSession.openHub("widgets")
}
