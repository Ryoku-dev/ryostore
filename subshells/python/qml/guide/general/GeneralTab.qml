import QtQuick
import QtQuick.Layouts
import "../"
import "../../"
import "../../reusables"
import "../../reusables/guide"
import "../plugins"

GuideTab {
    id: generalTabRoot

    onVisibleChanged: {
        if (!visible) {
            generalCfg.flush();
            if (langDropdown.isOpen) langDropdown.closePopup();
            if (locationPopupLoader.item) locationPopupLoader.item.close();
            isLocEditOpen = false;
        }
    }

    ConfigSection {
        id: generalCfg
        section: "general"
        defaults: ({
            "language": "en",
            "openGuideAtStartup": false,
            "wallpaperDir": "",
            "workspaceCount": 8,
            "avatarPath": "",
            "muteSfx": false,
            "sfxVolume": 100,
            "quickactions": true,
            "quickactionsFreeFullscreenEdges": false,
            "settingsSeparateWindow": false,
            "autoUpdate": true
        })
    }

    readonly property var generalSettings: generalCfg.values
    readonly property string currentLanguage: generalSettings.language !== undefined ? String(generalSettings.language) : I18n.currentLang
    readonly property bool muteSfx: Boolean(generalSettings.muteSfx !== undefined ? generalSettings.muteSfx : false)
    readonly property real sfxVolume: Number(generalSettings.sfxVolume !== undefined ? generalSettings.sfxVolume : 100)
    readonly property bool quickactions: Boolean(generalSettings.quickactions !== undefined ? generalSettings.quickactions : true)
    readonly property bool quickactionsFreeFullscreenEdges: Boolean(generalSettings.quickactionsFreeFullscreenEdges)
    readonly property bool settingsSeparateWindow: Boolean(generalSettings.settingsSeparateWindow)
    readonly property bool autoUpdate: Boolean(generalSettings.autoUpdate !== undefined ? generalSettings.autoUpdate : true)
    property bool isLocEditOpen: false

    property alias langDropdown: profileSection.langDropdown

    readonly property string currentAvatarSourcePath: {
        let saved = (generalSettings && generalSettings.avatarPath !== undefined) ? String(generalSettings.avatarPath) : "";
        let path = saved !== "" ? saved : (SystemInfo.avatarPath || "");
        if (path.startsWith("file://")) {
            path = path.substring(7);
        }
        return path;
    }

    readonly property var languageCodes: I18n.languageCodes
    readonly property var languageNames: I18n.languageNames

    function setGeneralSetting(key, value) {
        if (!Config.dataReady) return;
        generalCfg.set(key, value);
    }

    function setGeneralSettingDebounced(key, value) {
        if (!Config.dataReady) return;
        generalCfg.setDebounced(key, value, 100);
    }

    function flushGeneralSettings() {
        generalCfg.flush();
    }

    function openImagePicker(initialPath) {
        imagePickerLoader.active = true;
        imagePickerLoader.item.openPicker(initialPath);
    }

    function openLocationPopup() {
        locationPopupLoader.active = true;
        locationPopupLoader.item.open();
    }

    Loader {
        id: imagePickerLoader
        active: false
        sourceComponent: ImagePicker {
            rootObj: generalTabRoot.rootObj
            onImageSelected: function(filePath, fileName) {
                generalTabRoot.setGeneralSetting("avatarPath", filePath);
            }
            onClosed: Qt.callLater(function() {
                if (!opened) imagePickerLoader.active = false;
            })
        }
    }

    Loader {
        id: locationPopupLoader
        active: false
        sourceComponent: LocationInfo {
            rootObj: generalTabRoot.rootObj
            onClosed: Qt.callLater(function() {
                if (!opened) locationPopupLoader.active = false;
            })
        }
    }

    GuideScrollView {
        rootObj: generalTabRoot.rootObj

        GeneralProfileSection { id: profileSection; tab: generalTabRoot }

        GeneralAudioSection { tab: generalTabRoot }

        GeneralBehaviorSection { tab: generalTabRoot }

        PluginCards { page: "general"; tab: generalTabRoot }

        GeneralTimeSection { tab: generalTabRoot }

        GeneralLocationSection { id: locationSection; tab: generalTabRoot }
    }
}
