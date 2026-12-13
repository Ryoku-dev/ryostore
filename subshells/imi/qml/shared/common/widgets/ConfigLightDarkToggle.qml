import QtQuick
import QtQuick.Layouts
import Quickshell
import "../../services"
import ".."
import "."

RowLayout {
    id: lightDarkToggleRoot
    property string text: ""

    Layout.alignment: Qt.AlignHCenter
    Layout.fillWidth: true
    Layout.preferredHeight: 60
    uniformCellSizes: true

    component SmallLightDarkPreferenceButton: RippleButton {
        id: smallLightDarkPreferenceButton
        required property bool dark
        property color colText: enabled ? toggled ? Appearance.colors.colOnPrimary : Appearance.colors.colOnLayer2 : Appearance.colors.colOnLayer3
        padding: 5
        Layout.fillWidth: true
        toggled: Appearance.m3colors.darkmode === dark
        colBackground: Appearance.colors.colLayer2
        onClicked: {
            // The separate wallpaper goes with the mode; the mode is the theme's.
            if (Config.options?.background?.useSeparateLightModeWallpaper) {
                const path = dark ? Config.options.background.wallpaperPath : Config.options.background.lightModeWallpaperPath;
                if (path && path !== "") {
                    if (dark)
                        Wallpapers.apply(path, true);
                    else
                        Wallpapers.applyLightModeWallpaper(path);
                }
            }
            MaterialThemeLoader.setDarkMode(dark);
        }
        StyledToolTip {
            extraVisibleCondition: !smallLightDarkPreferenceButton.enabled
            text: Translation.tr("Custom color scheme has been selected")
        }
        contentItem: Item {
            anchors.centerIn: parent
            RowLayout {
                anchors.centerIn: parent
                spacing: 10
                MaterialSymbol {
                    Layout.alignment: Qt.AlignHCenter
                    iconSize: 30
                    text: dark ? "dark_mode" : "light_mode"
                    fill: toggled ? 1 : 0
                    color: smallLightDarkPreferenceButton.colText
                }
                StyledText {
                    Layout.alignment: Qt.AlignHCenter
                    text: dark ? Translation.tr("Dark") : Translation.tr("Light")
                    font.pixelSize: Appearance.font.pixelSize.smaller
                    color: smallLightDarkPreferenceButton.colText
                }
            }
        }
    }

    SmallLightDarkPreferenceButton {
        Layout.preferredHeight: 60
        dark: false
    }
    SmallLightDarkPreferenceButton {
        Layout.preferredHeight: 60
        dark: true
    }
}
