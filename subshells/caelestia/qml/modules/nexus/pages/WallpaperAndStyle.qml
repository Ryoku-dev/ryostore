pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import shell.services as Ryoku
import "../../../port/components"
import "../../../port/core"
import "../../../config"
import "../../../port/i18n"
import "../../../port/scheme"
import "../../../components"
import "../../../components/controls"
import "../../../components/widgets"
import "../common"

PageBase {
    id: root

    title: Tr.tr("Wallpaper & style")

    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        width: root.cappedWidth
        spacing: Tokens.spacing.large

        ClipRect {
            id: wallWrapper

            Layout.alignment: Qt.AlignHCenter
            implicitWidth: {
                const screen = root.nState.screen;
                return implicitHeight / screen.height * screen.width;
            }
            implicitHeight: {
                const screen = root.nState.screen;
                const cWidth = root.cappedWidth;
                return Math.min(Math.round(cWidth * 0.4), cWidth / screen.width * screen.height);
            }

            color: Colours.tPalette.surfaceContainer
            radius: Tokens.rounding.large

            Loader {
                anchors.centerIn: parent
                opacity: 0
                active: opacity > 0

                sourceComponent: ColumnLayout {
                    spacing: Tokens.spacing.extraSmall

                    MaterialIcon {
                        Layout.alignment: Qt.AlignHCenter
                        text: "hide_image"
                        color: Colours.palette.onSurfaceVariant
                        fontStyle: Tokens.font.icon.extraLarge
                    }

                    StyledText {
                        Layout.alignment: Qt.AlignHCenter
                        text: Tr.tr("Wallpaper disabled")
                        color: Colours.palette.onSurfaceVariant
                        font: Tokens.font.body.large
                    }
                }

                Behavior on opacity {
                    Anim {
                        type: Anim.SlowEffects
                    }
                }
            }

            WallpaperImpl {
                anchors.fill: parent
                opacity: 1

                Behavior on opacity {
                    Anim {
                        type: Anim.SlowEffects
                    }
                }
            }
        }

        ButtonRow {
            Layout.alignment: Qt.AlignHCenter
            spacing: Tokens.spacing.small

            IconTextButton {
                icon: "wallpaper"
                text: Tr.tr("Wallpapers")
                font: Tokens.font.body.large
                isRound: true
                shapeMorph: true
                type: IconTextButton.Tonal
                horizontalPadding: Tokens.padding.extraLarge
                verticalPadding: Tokens.padding.medium
                disabled: false
                onClicked: root.nState.openSubPage(1) // Wallpaper page
            }

            IconTextButton {
                icon: "palette"
                text: Tr.tr("Colours")
                font: Tokens.font.body.large
                isRound: true
                shapeMorph: true
                type: IconTextButton.Tonal
                horizontalPadding: Tokens.padding.extraLarge
                verticalPadding: Tokens.padding.medium
                onClicked: root.nState.openSubPage(3) // Colours page
            }
        }

        // Ryogami draws the wallpaper, so upstream's on and off switch opens its settings
        NavRow {
            first: true
            icon: "wallpaper"
            text: Tr.tr("Display wallpaper")
            subtext: Tr.tr("Wallpaper engine settings")
            onClicked: Quickshell.execDetached(["ryogami", "wallpaper", "settings"])
        }

        // the change itself is drawn by port/WallpaperTransitions.qml, on a Ryoku that hands it over
        NavRow {
            readonly property bool handOver: Ryoku.Shells.wallpaperOverlay !== undefined
            readonly property string transition: CUtils.enumToString(Config.background, "wallpaperTransition") ?? ""

            Layout.topMargin: Tokens.spacing.extraSmall / 2 - parent.spacing
            icon: "animation"
            text: Tr.tr("Wallpaper transition")
            subtext: handOver ? Tr.tr("%1, click for the next one").arg(transition.replace(/([a-z])([A-Z])/g, "$1 $2")) : Tr.tr("Needs a newer Ryoku")
            // ponytail: one row that steps through the 27, a scrolling list if people ask for one
            onClicked: if (handOver)
                GlobalConfig.background.wallpaperTransition = (Config.background.wallpaperTransition + 1) % 27
        }

        ToggleRow {
            Layout.topMargin: Tokens.spacing.extraSmall / 2 - parent.spacing

            text: Tr.tr("Transparency")
            // TRANSLATORS: %1/%2 = opacity values from 0 to 1 for the base surface and layered surfaces
            subtext: Tr.tr("Base %1, layers %2").arg(Tokens.transparency.base).arg(Tokens.transparency.layers)
            checked: Tokens.transparency.enabled
            onToggled: GlobalConfig.appearance.transparency.enabled = checked
        }

        ToggleRow {
            Layout.topMargin: Tokens.spacing.extraSmall / 2 - parent.spacing

            text: Tr.tr("Blur")
            subtext: Tr.tr("Blur shell surfaces")
            disabled: !Tokens.transparency.enabled
            checked: Tokens.transparency.blurEnabled
            onToggled: GlobalConfig.appearance.transparency.blurEnabled = checked
        }

        ToggleRow {
            Layout.topMargin: Tokens.spacing.extraSmall / 2 - parent.spacing

            last: true
            text: Tr.tr("Dark theme")
            checked: Colours.mode === ColoursImpl.Dark
            onToggled: Colours.setMode(checked ? ColoursImpl.Dark : ColoursImpl.Light)
        }
    }
}
