import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import "../"
import "../../"
import "../../reusables"
import "../../reusables/guide"

GuideTab {
    id: communityTabRoot

    property bool skipConfirm: false
    readonly property string skipConfirmPath: Caching.stateDir + "/guide/skip_preset_confirm"

    FileView {
        path: communityTabRoot.skipConfirmPath
        printErrors: false
        watchChanges: true
        onFileChanged: reload()
        onLoaded: communityTabRoot.skipConfirm = text().trim() === "1"
    }

    function requestApply(preset) {
        if (skipConfirm) {
            CommunityPresets.apply(preset);
        } else {
            confirmPopup.openFor(preset);
        }
    }

    onVisibleChanged: {
        if (!visible) {
            confirmPopup.close();
            presetFilePicker.close();
        }
    }

    // Ryoku: a shared .serp.zip opens from here (upstream opens it through the file
    // type it registers with the desktop, which Ryoku does not do).
    function openPresetFile() {
        presetFilePicker.openWithOptionalPath("");
    }

    FilePicker {
        id: presetFilePicker
        rootObj: communityTabRoot.rootObj
        titleText: I18n.t("guide.general.presets.import.picker", "Select preset file")
        nameFilters: ["*.serp.zip"]
        onFileSelected: function(filePath, fileName) {
            CommunityPresets.openInstallFile(String(filePath).replace(/^file:\/\//, ""));
        }
    }

    ApplyPresetConfirmPopup {
        id: confirmPopup
        rootObj: communityTabRoot.rootObj
        onConfirmed: function(preset, dontShowAgain) {
            if (dontShowAgain) {
                communityTabRoot.skipConfirm = true;
                Quickshell.execDetached(["bash", "-c", "mkdir -p \"$(dirname \"$1\")\" && printf '1\\n' > \"$1\"", "_", communityTabRoot.skipConfirmPath]);
            }
            CommunityPresets.apply(preset);
        }
    }

    GuideScrollView {
        rootObj: communityTabRoot.rootObj

        CommunityPresetsView {
            tab: communityTabRoot
        }
    }
}
