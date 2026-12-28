import inir
import QtQuick
import Quickshell
import inir.services
import inir.modules.common
import inir.modules.ansi.style
import inir.host

// Settings in a window of its own. The view draws its own frame, so it looks the same under Niri and Umbriel.
Window {
    id: root

    visible: true
    title: Translation.tr("ANSi Settings")
    width: 1200
    height: 800
    minimumWidth: 760
    minimumHeight: 480
    color: Tui.bg
    onClosing: { view.remember(); Host.closeSettings() }

    Connections {
        target: Hub
        ignoreUnknownSignals: true
        function onNavigationRequested(): void { view.goTo("hub") }
    }
    AnsiSettingsView {
        id: view
        anchors.fill: parent
        focus: true
        windowed: true
        onCloseRequested: root.close()
        onOverlayRequested: index => {
            view.remember()
            Quickshell.execDetached([Host.shellPath("scripts/inir"), "ipc", "settings", "openOverlayAt", String(index)])
            Host.closeSettings()
        }
        // The page a link named, else where it was left.
        Component.onCompleted: {
            const start = GlobalStates.settingsWindowPage ?? ""
            view.recall()
            if (start.length > 0) view.goTo(start)
        }
    }
}
