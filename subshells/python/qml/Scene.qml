// Python is based on Serpantinum by ilyamiro, AGPL-3.0-or-later.
import QtQuick
import Quickshell
import "."
import "polkit" as Policy
import "guide/general"
import "whatsnew"

Item {
    property var modelData: null
    width: 0
    height: 0

    // Ryoku: the complete subshell runs upstream's first-launch check (the welcome
    // splash once, then the release notes after an update), as Shell.qml does.
    Component.onCompleted: {
        Runtime.subshellUsers++;
        FirstLaunch.checkFirstLaunch();
    }
    Component.onDestruction: Qt.callLater(function() { Runtime.subshellUsers--; })

    Policy.PythonPolkit {}
    Loader {
        active: Config.getSetting("general", {}).quickactions !== false
        sourceComponent: Floating {}
    }

    // Upstream Shell.qml's release-notes window and community preset install popup,
    // each loaded only while open.
    LazyLoader {
        active: WhatsNew.isOpen
        WhatsNewPopup {}
    }
    LazyLoader {
        active: CommunityPresets.popupOpen
        PresetInstallPopup {}
    }
}
