pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import inir
import inir.services
import inir.modules.common
import inir.modules.ansi.style
import "Options.js" as Options
import inir.host

// Settings over the desktop, and its page names for whoever opens one by name.
Scope {
    id: root

    readonly property bool overlay: Config.options?.ansi?.settings?.overlay ?? true
    property bool held: false       // kept until it has folded away
    Connections {
        target: GlobalStates
        function onSettingsOverlayOpenChanged(): void { if (GlobalStates.settingsOverlayOpen) root.held = true }
    }
    readonly property var pageKeys: Options.pages.map(page => page.id)
    Binding { target: GlobalStates; property: "settingsPageKeys"; value: root.pageKeys }
    // Only its own: the family coming in may have given its names already.
    Component.onDestruction: if (String(GlobalStates.settingsPageKeys) === String(root.pageKeys)) GlobalStates.settingsPageKeys = []

    LazyLoader {
        active: root.overlay && (GlobalStates.settingsOverlayOpen || root.held)
        component: TWindow {
            id: window
            open: GlobalStates.settingsOverlayOpen
            namespace: "ansi-settings"
            screen: GlobalStates.focusedScreen ?? Quickshell.screens[0]
            veil: 0.3
            shown: open || reveal.shown
            blurs: reveal.blurs ? [reveal.region] : []
            onDismissed: if (!view.stepOut()) GlobalStates.settingsOverlayOpen = false
            onOpenChanged: if (!window.open) view.remember()

            // A page asked for by name or number; taken once, so a plain opening later comes back where it was left.
            function follow(): void {
                const key = GlobalStates.settingsOverlayRequestedKey
                const page = GlobalStates.settingsOverlayRequestedPage
                if (key.length === 0 && page < 0) return
                view.goTo(key.length > 0 ? key : page)
                GlobalStates.settingsOverlayRequestedKey = ""
                GlobalStates.settingsOverlayRequestedPage = -1
            }
            Component.onCompleted: { view.recall(); window.follow() }
            Connections {
                target: GlobalStates
                function onSettingsOverlayRequestedKeyChanged(): void { window.follow() }
                function onSettingsOverlayRequestedPageChanged(): void { window.follow() }
            }
            Binding { target: GlobalStates; property: "settingsOverlayCurrentPage"; value: view.pageIndex }
            TReveal {
                id: reveal
                open: window.open
                width: Math.min(Tui.cw * 150, Tui.snapW(parent.width - Tui.cw * 6))
                height: Math.min(Tui.ch * 44, Tui.snapH(parent.height - Tui.ch * 5))
                x: Math.round((parent.width - width) / 2)
                y: Math.round((parent.height - height) / 2)
                focus: true
                onGone: root.held = false
                MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons }
                AnsiSettingsView {
                    id: view
                    anchors.fill: parent
                    windowed: false
                    focus: true
                    onCloseRequested: GlobalStates.settingsOverlayOpen = false
                    onWindowRequested: key => {
                        GlobalStates.openSettingsWindow(key, "")
                        GlobalStates.setSettingsOverlay(false)
                        GlobalStates.settingsOverlayOpen = false
                    }
                }
            }
        }
    }
}
