import QtQuick
import Quickshell
import Quickshell.Io
import "services"
import "modules/common"
import "modules/tansu/quickPanel"
import "modules/tansu/notificationPopup"
import "modules/tansu/framing"

// The complete Tansu subshell's own scene: the parts upstream's shell.qml builds
// once for the whole desktop and that no Ryoku component kind hosts. That is the
// one phone (QuickPanel: quick controls, the Apps screen, notifications, media,
// the Wallpapers and the Settings), its notification alerts (the phone's buzz or
// upstream's popup stack, Settings › General › Notification alert) and the
// picture framer. The bar, dock, launcher, OSD, lock screen, polkit prompt,
// overview, cheatsheet, recording indicator, power menu, wallpaper picker and
// desktop widgets are separate contributions the default preset selects.
Scope {
    id: root
    required property var modelData

    readonly property bool primary: !!root.modelData && Quickshell.screens.length > 0
        && root.modelData.name === Quickshell.screens[0].name
    readonly property var phone: phoneLoader.item

    Loader {
        id: phoneLoader
        active: root.primary
        sourceComponent: Scope {
            id: scene
            readonly property alias panel: panel

            QuickSource {
                id: quickState
                active: panel.up || panel.settingsShown
                targetScreen: panel.targetScreen
            }

            NotificationSource {
                id: notificationState
                doNotDisturb: !quickState.notificationsOn
                quietWhenFullscreen: SettingsService.flag("notify.quietFullscreen")
                alertStyle: SettingsService.get("notify.style")
                popupsSuppressed: panel.up
            }

            NotificationPopup {
                source: notificationState
            }

            AppSource {
                id: appState
            }

            QuickPanel {
                id: panel
                source: quickState
                notificationSource: notificationState
                appSource: appState
            }

            Variants {
                model: Quickshell.screens
                delegate: LazyLoader {
                    id: framerLoader
                    required property var modelData
                    active: PanelImages.framing !== ""
                        && (PanelImages.framingScreen === "" || framerLoader.modelData.name === PanelImages.framingScreen)
                    FramerWindow { modelData: framerLoader.modelData }
                }
            }
        }
        onLoaded: PhoneLink.panel = item.panel
    }

    Connections {
        target: phoneLoader
        function onItemChanged() {
            if (!phoneLoader.item && PhoneLink.panel)
                PhoneLink.panel = null;
        }
    }

    // Hub's Subshell settings action ([shell.settings] in item.toml) and the
    // phone's own verbs, named after the item.
    IpcHandler {
        target: root.primary ? "tansu" : ""
        function settings(): void { if (root.phone) root.phone.panel.openSettings(root.modelData); }
        function toggle(): void { if (root.phone) root.phone.panel.toggleOn(root.modelData); }
        function show(): void { if (root.phone) root.phone.panel.openOn(root.modelData); }
        function hide(): void { if (root.phone) root.phone.panel.close(); }
    }
}
