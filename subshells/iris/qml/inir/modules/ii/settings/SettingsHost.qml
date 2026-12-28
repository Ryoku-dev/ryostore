import inir
import QtQuick
import Quickshell
import inir.services
import inir.modules.ii.settings
import inir.modules.common

// Material's Settings while it is the one in use: its page names for everyone who opens a page by name, and the
// overlay when Settings opens inside the shell.
Scope {
    id: root

    readonly property bool overlay: Config.options?.material?.settingsUi?.overlayMode ?? false

    readonly property var pageKeys: SettingsPageRegistry.pages.map(page => page.key)
    Binding { target: GlobalStates; property: "settingsPageKeys"; value: root.pageKeys }

    Component.onCompleted: DevNavigation.registerSettingsPages(SettingsPageRegistry.pages)
    // Another family's Settings has its own names, given already if it came in first, or none.
    Component.onDestruction: {
        if (String(GlobalStates.settingsPageKeys) === String(root.pageKeys)) GlobalStates.settingsPageKeys = []
        DevNavigation.registerSettingsPages([])
    }

    LazyLoader {
        active: root.overlay
        component: SettingsOverlay {}
    }
}
