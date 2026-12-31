// Ryoku adapter: rewritten from upstream's About / Update page. The Ryoku store
// installs and updates this item, so upstream's Update card (UpdateService) and its
// Welcome tour (WelcomeService) are gone; its plugin update and get cards are here. The
// version comes from the item's own qml/VERSION file; "What's new" is dropped
// because the item ships no changelog for it to read.
import QtQuick
import Quickshell.Io
import "../../../services"
import "../../common"
import "../../common/widgets"

// About: what this shell is, which version, and who made the parts.
SettingsPage {
    id: page

    readonly property string upstreamUrl: "https://github.com/Blapples/SekaiPop"

    readonly property string version: versionFile.loaded ? versionFile.text().trim() : ""

    FileView {
        id: versionFile
        path: Directories.shell + "/VERSION"
        blockLoading: true
        printErrors: false
    }

    SectionCard {
        id: heroCard
        title: "This shell"

        // The mark: the same cyan-mint ring the selected tab has, big.
        Item {
            width: 96
            height: 96

            Rectangle {
                x: mt.quickFlat ? 0 : 5
                y: 4
                width: 90
                height: 90
                radius: 45
                color: mt.pLineShadow
                antialiasing: true
            }

            Rectangle {
                width: 90
                height: 90
                radius: 45
                color: mt.pSurface
                border.width: 5
                border.color: mt.pLine
                antialiasing: true

                Rectangle {
                    anchors.fill: parent
                    anchors.margins: 11
                    radius: width / 2
                    antialiasing: true
                    gradient: Gradient {
                        GradientStop { position: 0.0; color: mt.accentMint }
                        GradientStop { position: 1.0; color: mt.accentCyan }
                    }

                    MaterialIcon {
                        anchors.centerIn: parent
                        size: 38
                        name: "palette"
                        weight: mt.settingsIconWeight
                        fill: mt.iconFill
                        color: mt.colBorder
                    }
                }
            }
        }

        Column {
            width: page.fullWidth - 96 - 16
            spacing: 2

            Text {
                text: "Tansu"
                color: mt.pInk
                font.family: mt.fontFamily
                font.pixelSize: 34
                font.weight: Font.ExtraBold
                font.styleName: mt.fontStyleBold
            }

            Text {
                text: "A bar and phone panel for Ryoku, styled like a phone."
                color: mt.pInkSub
                font.family: mt.fontFamily
                font.pixelSize: 17
            }

            Row {
                spacing: 10
                topPadding: 8

                SettingChip {
                    label: "v" + (page.version !== "" ? page.version : "—")
                    icon: "sell"
                    selected: true
                    enabled: false
                }

                SettingChip {
                    label: SettingsService.changedCount === 0 ? "Default settings"
                        : SettingsService.changedCount + (SettingsService.changedCount === 1 ? " setting changed" : " settings changed")
                    icon: "tune"
                }
            }
        }

        Text {
            width: page.fullWidth
            wrapMode: Text.WordWrap
            text: "Based on SekaiPop by Blapples (" + page.upstreamUrl + ")"
            color: mt.pInkSub
            font.family: mt.fontFamily
            font.pixelSize: 15
            font.weight: Font.DemiBold

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: Qt.openUrlExternally(page.upstreamUrl)
            }
        }
    }

    // The plugins' own update and getting new ones (docs/PLUGIN-INSTALL.md).
    SettingsPluginsUpdate {
        id: pluginsCard
        settingsPage: page
    }

    SettingsGetPlugins {
        id: getCard
        settingsPage: page
    }

    // Desktop > Plugins' "Update in About" lands on the Plugins card.
    function takeTarget() {
        const t = PluginRepoService.aboutTarget
        if (t === "" || !page.visible)
            return
        PluginRepoService.aboutTarget = ""
        Qt.callLater(() => page.scrollToItem(t === "get" ? getCard : pluginsCard))
    }

    onVisibleChanged: if (visible) Qt.callLater(page.takeTarget)

    Connections {
        target: PluginRepoService
        function onAboutTargetChanged() { page.takeTarget() }
    }

    SectionCard {
        title: "Credits"

        Repeater {
            model: [
                { who: "Blapples", what: "The original shell Tansu is based on (GPL-3.0)" },
                { who: "dodo986", what: "The Tansu port: the bar and the phone, wired to Ryoku's services" },
                { who: "Ryoku", what: "The desktop, its services and its palette" },
                { who: "end4 · dots-hyprland", what: "The foundation of the original shell: the Anti-Flashbang shaders and how the pages are organised (GPL-3.0)" },
                { who: "pCtrade · end4-pC", what: "Inspiration for the shell's customizability, his support, and the aurora, dots, mirror and ring visualizers" },
                { who: "p3dro", what: "The Discord Voice service, ported from his fork of Illogical Impulse" },
                { who: "ilyaMiro · Serpentium", what: "The equalizer engine behind the equalizer pad" },
                { who: "Quickshell", what: "The toolkit this is drawn with" },
                { who: "InioX · matugen", what: "Colours drawn from the wallpaper" },
                { who: "Material Symbols & Google Sans Flex", what: "Every icon and every letter" },
                { who: "emojibase", what: "The emoji data in the launcher (MIT)" },
                { who: "Lyric providers", what: "Lyrics from LRCLIB, LyricsPlus, NetEase, QQ Music and Kugou" }
            ]

            delegate: Column {
                required property var modelData
                width: page.halfWidth
                spacing: 1

                Text {
                    width: parent.width
                    elide: Text.ElideRight
                    text: modelData.who
                    color: mt.pInk
                    font.family: mt.fontFamily
                    font.pixelSize: 17
                    font.weight: Font.ExtraBold
                    font.styleName: mt.fontStyleBold
                }

                Text {
                    width: parent.width
                    wrapMode: Text.WordWrap
                    text: modelData.what
                    color: mt.pInkSub
                    font.family: mt.fontFamily
                    font.pixelSize: 15
                }
            }
        }
    }
}
