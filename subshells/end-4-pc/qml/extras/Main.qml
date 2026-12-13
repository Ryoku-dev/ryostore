import QtQuick
import Quickshell
import shell.services as Ryoku
import "../ryoku"
import "../end4pc/modules/common"
import "../end4pc/services"

// The parts of end-4-PC that only the complete subshell brings: the left
// sidebar (AI chat, translator, anime, football), media controls with their
// equalizer, the overlay widgets, the on-screen keyboard, screen corners, the
// screen frame, the desktop menu, the drop shelf and the settings window. Each
// draws its own windows on every output, so only the primary output's entry
// acquires them.
Item {
    id: root
    required property var modelData
    readonly property bool primary: Ryoku.Screens.uniqueByName(Quickshell.screens)[0]?.name === modelData?.name

    Component.onCompleted: if (root.primary) {
        Panels.acquire("extras", {
            sidebarLeft: Qt.resolvedUrl("../end4pc/modules/ii/sidebarLeft/SidebarLeft.qml"),
            mediaControls: Qt.resolvedUrl("../end4pc/modules/ii/mediaControls/MediaControls.qml"),
            onScreenKeyboard: Qt.resolvedUrl("../end4pc/modules/ii/onScreenKeyboard/OnScreenKeyboard.qml"),
            overlay: Qt.resolvedUrl("../end4pc/modules/ii/overlay/Overlay.qml"),
            screenCorners: Qt.resolvedUrl("../end4pc/modules/ii/screenCorners/ScreenCorners.qml"),
            settings: Qt.resolvedUrl("../end4pc/modules/ii/settings/Settings.qml"),
            desktopMenu: Qt.resolvedUrl("../end4pc/modules/ii/desktopMenu/DesktopMenu.qml"),
            dropShelf: Qt.resolvedUrl("../end4pc/modules/ii/dropover/DropShelfPanel.qml"),
            frame: Qt.resolvedUrl("../end4pc/modules/ii/frame/ScreenFrame.qml"),
            equalizer: Qt.resolvedUrl("../end4pc/modules/ii/equalizer/EqualizerPopup.qml"),
            welcome: Qt.resolvedUrl("../end4pc/welcome.qml")
        })
        // Upstream greets on its first run with its welcome app, and starts the
        // autostart apps of its settings once per session.
        FirstRunExperience.load();
        HyprlandConfig.runAutostart(false);
    }
    Timer {
        interval: Math.max(1000, Config.options.wallpaperSelector.changeInterval)
        running: root.primary && Config.ready && Config.options.wallpaperSelector.changeInterval > 0
        repeat: true
        onTriggered: Wallpapers.randomFromCurrentFolder()
    }
    Connections {
        target: Config
        enabled: root.primary
        function onReadyChanged() {
            HyprlandConfig.runAutostart(false);
        }
    }
    Component.onDestruction: if (root.primary) Panels.release("extras")
}
