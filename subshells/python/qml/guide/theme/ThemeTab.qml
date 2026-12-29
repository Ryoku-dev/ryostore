import QtQuick
import QtQuick.Layouts
import Quickshell
import "../../"
import "../../reusables"
import "../../reusables/guide"
import "../plugins"

// Ryoku: upstream's community banner is kept (it leads to the Community presets tab),
// with Ryoku's "Desktop appearance" row below it, which opens Ryoku Settings › Style;
// the appearance rows (ThemeAppearanceSection) and the colour themes list
// (ThemePresetsSection) are upstream's, each theme applied through Ryoku.
ThemeTabState {
    id: themeTabRoot

    property alias fontDropdown: appearanceSection.fontDropdown
    property alias scrollView: scrollView

    property real gridAvailableWidth: Math.max(0, scrollView.contentColumn.width - rootObj.s(24))
    property real tileWidth: Math.max(rootObj.s(80), (gridAvailableWidth - 3 * rootObj.s(10)) / 4)

    onVisibleChanged: {
        if (!visible) {
            if (fontDropdown.isOpen) fontDropdown.closePopup();
        }
    }

    // Ryoku: palettes are Ryoku's, so "Create" opens Ryoku's colour scheme setting
    // (Ryogami's Colours, Settings › Style's "Change the colour scheme") instead of
    // upstream's ThemeEditor.
    function openThemeEditorForNew() {
        Quickshell.execDetached(["ryogami", "wallpaper", "settings", "colours"]);
    }

    GuideScrollView {
        id: scrollView
        rootObj: themeTabRoot.rootObj

        ThemeCommunityBanner { tab: themeTabRoot; scrollView: scrollView }

        SettingsBlob {
            Layout.fillWidth: true
            SettingsRow {
                rootObj: themeTabRoot.rootObj
                title: qsTr("Desktop appearance")
                description: qsTr("Wallpaper, fonts, colours and light or dark mode are chosen in Ryoku Settings.")
                ClickButton {
                    buttonText: qsTr("Open Appearance")
                    onClicked: Quickshell.execDetached(["ryoku-shell", "hub", "open", "style"])
                }
            }
        }

        ThemeAppearanceSection { id: appearanceSection; tab: themeTabRoot }

        ThemeChristmasRow { tab: themeTabRoot; scrollView: scrollView }

        ThemePresetsSection { tab: themeTabRoot; scrollView: scrollView }

        PluginCards { page: "appearance"; tab: themeTabRoot }
    }
}
