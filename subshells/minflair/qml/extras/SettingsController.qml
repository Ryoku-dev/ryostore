import QtQuick
import "../Core/Services"
import "../Core/Windows"
import "../Modules/Settings"

// Super+. opens minflair's own settings window. The bar hosts it while it is worn; without the bar it is drawn here.
Item {
    id: root

    readonly property bool shown: AppState.settingsShown

    function show(mon) {
        if (!root.shown)
            AppState.openWidget("minflair_settings");
    }

    function hide() {
        if (root.shown)
            AppState.toggleWidget("minflair_settings");
    }

    function toggle(mon) {
        if (root.shown)
            root.hide();
        else
            root.show(mon);
    }

    WidgetLoader {
        widgetId: "minflair_settings"
        exclusive: false
        enabled: !SettingsService.barPresent
        on_IsActiveChanged: AppState.settingsShown = _isActive
        Component.onDestruction: if (enabled) AppState.settingsShown = false

        sourceComponent: Component {
            Settings {
            }
        }
    }
}
