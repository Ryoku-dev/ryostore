pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import shell.services as Ryoku
import Ryoku.Ui.Singletons as Ui
import "../../../chroma" as C

// CHROMA's bar entry: the part of upstream shell.qml (aethctl/chroma-shell
// ac23177b) that draws the bar and the surfaces hanging off it. One instance
// on the primary output (frameHost "primary"); upstream's ChromaBar keeps its
// own Variants over the screens and shows on the bar monitor CHROMA's
// settings pick.
//
// This part draws the context drawer, the notification rail and the theme
// panel itself, each loaded only while open. The launcher, clipboard,
// control centre and settings are Ryoku surfaces: setting their flags asks
// Ryoku for the part the user selected (ChromaShell routes them). The toast
// rail is the item's notification card part, the launcher, clipboard,
// control centre, OSD and desktop widgets are their own parts.
Scope {
    id: root

    required property var modelData

    C.ChromaShell {
        id: chroma

        local: ["drawerOpen", "notificationCenterOpen", "themePanelOpen"]
        monitor: chroma.resolvedBarMonitor

        // The clock reads `now`; the media progress bar and the drawer's
        // position read the player, which the same 1 s timer nudges.
        clockWanted: chroma.showClock
            || (chroma.hasMedia && (chroma.showMedia || chroma.drawerOpen))
        // The bar clock steps through the palette every 22 ticks.
        tickWanted: chroma.showClock
        tickStep: 22
        // The bar's media module draws the spectrum while a player is up;
        // the drawer draws it while open.
        spectrumWanted: chroma.showSpectrum
            && ((chroma.showMedia && chroma.hasMedia) || chroma.drawerOpen)
    }

    // Ryoku's surfaces keep clear of the edge CHROMA's bar sits on.
    Binding {
        target: Ryoku.Shells
        property: "activeBarEdge"
        value: chroma.barPosition === "TOP" ? "top" : "bottom"
    }

    // CHROMA's notification timeout times the banners (upstream's toast
    // interval clamp), while the bar runs.
    Binding {
        target: Ryoku.Shells
        property: "notificationMs"
        value: Math.max(3500, Math.min(20000, chroma.notificationTimeout * 1000))
    }

    Component.onDestruction: Ryoku.Shells.notificationMs = 0

    C.ChromaBar {
        shell: chroma
    }

    LazyLoader {
        active: chroma.drawerOpen

        C.ContextDrawer {
            shell: chroma
        }
    }

    LazyLoader {
        active: chroma.notificationCenterOpen

        C.NotificationCentre {
            shell: chroma
        }
    }

    LazyLoader {
        active: chroma.themePanelOpen

        C.ThemePanel {
            shell: chroma
        }
    }

    // Ryoku's desktop widget editor (the Stage Editor's widget catalogue)
    // stands in for upstream's widget edit mode: CHROMA's desktop widgets are
    // Ryoku-hosted faces (chromaClock, chromaMusic, chromaSystem, chromaCava),
    // added, moved, reset and removed there. Ryoku publishes no editor state,
    // so the toggle remembers what it last asked for.
    property bool widgetEditing: false

    function openWidgetEditor() {
        root.widgetEditing = true
        Ui.Spawn.run(["qs", "-c", "shell", "ipc", "call", "desktop",
            "editSection", "widgets", chroma.resolvedBarMonitor])
    }

    function closeWidgetEditor() {
        root.widgetEditing = false
        Ui.Spawn.run(["qs", "-c", "shell", "ipc", "call", "desktop", "editDone"])
    }

    // Upstream's global shortcuts (appid "chroma"). Ryoku binds chords on
    // every compositor in Settings > Keyboard shortcuts; a chord bound to
    // `qs -c shell ipc call shell openSurface '' 'chroma#<name>'` reaches the
    // shortcut through Ryoku's surface bus. The bus has no key-up, so
    // released follows pressed at once.
    component CustomShortcut: QtObject {
        id: shortcut

        property string name: ""
        property string description: ""

        signal pressed
        signal released

        readonly property Connections route: Connections {
            target: Ryoku.ShellState

            function onSurfaceRequested(id, mon, context) {
                if (shortcut.name !== "" && id === "chroma#" + shortcut.name) {
                    shortcut.pressed()
                    shortcut.released()
                }
            }
        }
    }

    CustomShortcut {
        name: "launcher"
        description: "Toggle the CHROMA application launcher"
        onPressed: chroma.launcherOpen = !chroma.launcherOpen
    }

    CustomShortcut {
        name: "clipboard"
        description: "Toggle the CHROMA clipboard manager"
        onPressed: chroma.clipboardOpen = !chroma.clipboardOpen
    }

    CustomShortcut {
        name: "control-center"
        description: "Toggle the CHROMA control centre"
        onPressed: chroma.controlCenterOpen = !chroma.controlCenterOpen
    }

    CustomShortcut {
        name: "notifications"
        description: "Toggle the CHROMA notification rail"
        onPressed: chroma.notificationCenterOpen = !chroma.notificationCenterOpen
    }

    CustomShortcut {
        name: "themes"
        description: "Toggle the CHROMA theme panel"
        onPressed: chroma.themePanelOpen = !chroma.themePanelOpen
    }

    CustomShortcut {
        name: "settings"
        description: "Toggle the CHROMA settings application"
        onPressed: chroma.settingsOpen = !chroma.settingsOpen
    }

    IpcHandler {
        target: "chroma"

        function toggleLauncher(): void {
            chroma.launcherOpen = !chroma.launcherOpen
        }

        function toggleClipboard(): void {
            chroma.clipboardOpen = !chroma.clipboardOpen
        }

        function openClipboard(): void {
            chroma.clipboardOpen = true
        }

        // Ryoku owns the clipboard surface; close it there.
        function closeClipboard(): void {
            chroma.clipboardOpen = false
            Ryoku.ShellState.closeSurface("clipboard", chroma.resolvedBarMonitor)
        }

        // Ryoku's clipboard history (was backend/chroma-clipboardctl clear).
        function clearClipboard(): void {
            Ryoku.Clipboard.clear()
        }

        function setClipboardPrivate(enabled: bool): void {
            chroma.settingsStore.clipboardPrivate = enabled
            chroma.settingsStore.scheduleSave()
        }

        function toggleControl(): void {
            chroma.controlCenterOpen = !chroma.controlCenterOpen
        }

        function toggleNotifications(): void {
            chroma.notificationCenterOpen = !chroma.notificationCenterOpen
        }

        function toggleThemes(): void {
            chroma.themePanelOpen = !chroma.themePanelOpen
        }

        function toggleSettings(): void {
            chroma.settingsOpen = !chroma.settingsOpen
        }

        function toggleWidgetEdit(): void {
            if (root.widgetEditing)
                root.closeWidgetEditor()
            else
                root.openWidgetEditor()
        }

        function openWidgetEdit(): void {
            root.openWidgetEditor()
        }

        function closeWidgetEdit(): void {
            root.closeWidgetEditor()
        }

        // Ryoku has no call that places a face directly: the widget
        // catalogue opens, where the CHROMA faces are added.
        function addDesktopWidget(type: string): void {
            root.openWidgetEditor()
        }

        // Ryoku has no per-monitor widget reset: the editor opens, where the
        // placed faces are removed or re-placed.
        function resetDesktopWidgets(): void {
            root.openWidgetEditor()
        }

        function cycleTheme(step: int): void {
            chroma.cycleTheme(step)
        }

        function setTheme(index: int): void {
            chroma.applyTheme(index)
        }
    }
}
