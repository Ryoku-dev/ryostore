import inir
import QtQuick
import Quickshell
import inir.services
import inir.modules.common
import inir.modules.nihil.style
import inir.host

// NiHiL's Settings as its own window. It draws no frame of its own besides the view's head (move, fill the screen,
// close), so it looks the same under Niri and Umbriel, which leave decorations to the app.
Window {
    id: root

    visible: true
    title: Translation.tr("NiHiL Settings")
    width: 1260
    height: 830
    minimumWidth: 860
    minimumHeight: 520
    color: NihilStyle.background
    onClosing: {
        view.remember()
        Host.closeSettings()
    }

    Connections {
        target: Hub
        ignoreUnknownSignals: true
        function onNavigationRequested(): void { view.goTo("hub") }
    }

    NihilSettingsView {
        id: view
        anchors.fill: parent
        windowed: true
        onCloseRequested: root.close()
        // The shell opens the overlay on this page; this window has nothing left to show.
        onOverlayRequested: index => {
            Quickshell.execDetached([Host.shellPath("scripts/inir"), "ipc", "settings", "openOverlayAt", String(index)])
            Host.closeSettings()
        }
        // `inir settingsNav open <page>` and the shell's own links name the page to start on; else it is where it was left.
        Component.onCompleted: {
            const start = GlobalStates.settingsWindowPage ?? ""
            if (start.length > 0)
                view.goTo(start)
            else
                view.recall()
        }
    }
}
