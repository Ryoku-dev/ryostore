import "../../services"
import ".."
import "."
import "../functions"
import QtQuick
import shell.barkit as HyperionShape
import QtQuick.Layouts
import Quickshell

RippleButton {
    id: lightDarkButtonRoot
    required property bool dark
    property color previewBg: dark ? ColorUtils.colorWithHueOf("#3f3838", Appearance.m3colors.m3primary) : 
        ColorUtils.colorWithHueOf("#F7F9FF", Appearance.m3colors.m3primary)
    property color previewFg: dark ? Qt.lighter(previewBg, 2.2) : ColorUtils.mix(previewBg, "#292929", 0.85)
    padding: 5
    Layout.fillWidth: true
    colBackground: Appearance.colors.colLayer2
    toggled: Appearance.m3colors.darkmode === dark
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
    contentItem: Item {
        anchors.centerIn: parent
        implicitWidth: buttonContentLayout.implicitWidth
        implicitHeight: buttonContentLayout.implicitHeight
        ColumnLayout {
            id: buttonContentLayout
            anchors.centerIn: parent
            HyperionShape.StyleRect {
                Layout.alignment: Qt.AlignHCenter
                implicitWidth: 250
                implicitHeight: skeletonColumnLayout.implicitHeight + 10 * 2
                radius: lightDarkButtonRoot.buttonRadius - lightDarkButtonRoot.padding
                color: lightDarkButtonRoot.previewBg
                border {
                    width: 1
                    color: Appearance.m3colors.m3outlineVariant
                }

                // Some skeleton items
                ColumnLayout {
                    id: skeletonColumnLayout
                    anchors.fill: parent
                    anchors.margins: 10
                    spacing: 10
                    RowLayout {
                        HyperionShape.StyleRect {
                            radius: Appearance.rounding.full
                            color: lightDarkButtonRoot.previewFg
                            implicitWidth: 50
                            implicitHeight: 50
                        }
                        ColumnLayout {
                            spacing: 4
                            HyperionShape.StyleRect {
                                radius: Appearance.rounding.unsharpenmore
                                color: lightDarkButtonRoot.previewFg
                                Layout.fillWidth: true
                                implicitHeight: 22
                            }
                            HyperionShape.StyleRect {
                                radius: Appearance.rounding.unsharpenmore
                                color: lightDarkButtonRoot.previewFg
                                Layout.fillWidth: true
                                Layout.rightMargin: 45
                                implicitHeight: 18
                            }
                        }
                    }
                    StyledProgressBar {
                        Layout.topMargin: 5
                        Layout.bottomMargin: 5
                        Layout.fillWidth: true
                        value: 0.7
                        wavy: true
                        animateWave: lightDarkButtonRoot.toggled
                        highlightColor: lightDarkButtonRoot.toggled ? Appearance.m3colors.m3primary : lightDarkButtonRoot.previewFg
                        trackColor: ColorUtils.mix(lightDarkButtonRoot.previewBg, lightDarkButtonRoot.previewFg, 0.5)
                    }
                    RowLayout {
                        spacing: 2
                        HyperionShape.StyleRect {
                            radius: Appearance.rounding.full
                            color: lightDarkButtonRoot.toggled ? Appearance.m3colors.m3primary : lightDarkButtonRoot.previewFg
                            Layout.fillWidth: true
                            implicitHeight: 30
                            MaterialSymbol {
                                visible: lightDarkButtonRoot.toggled
                                anchors.centerIn: parent
                                horizontalAlignment: Text.AlignHCenter
                                text: "check"
                                iconSize: 20
                                color: lightDarkButtonRoot.toggled ? Appearance.m3colors.m3onPrimary : lightDarkButtonRoot.previewBg
                            }
                        }
                        HyperionShape.StyleRect {
                            radius: Appearance.rounding.unsharpenmore
                            color: lightDarkButtonRoot.toggled ? Appearance.m3colors.m3secondaryContainer : lightDarkButtonRoot.previewFg
                            Layout.fillWidth: true
                            implicitHeight: 30
                        }
                        Rectangle {
                            topLeftRadius: Appearance.rounding.unsharpenmore
                            bottomLeftRadius: Appearance.rounding.unsharpenmore
                            topRightRadius: Appearance.rounding.full
                            bottomRightRadius: Appearance.rounding.full
                            color: lightDarkButtonRoot.toggled ? Appearance.m3colors.m3secondaryContainer : lightDarkButtonRoot.previewFg
                            Layout.fillWidth: true
                            implicitHeight: 30
                        }
                    }
                }
            }
            StyledText {
                Layout.fillWidth: true
                text: dark ? Translation.tr("Dark") : Translation.tr("Light")
                color: lightDarkButtonRoot.toggled ? Appearance.m3colors.m3onPrimary : Appearance.colors.colOnLayer2
                horizontalAlignment: Text.AlignHCenter
            }
        }
    }
}
