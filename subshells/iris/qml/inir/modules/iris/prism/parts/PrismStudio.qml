pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Widgets
import inir.services
import inir.modules.common
import inir.modules.common.glyph
import inir.modules.iris.settings
import inir.modules.iris.state
import inir.modules.iris.style
import inir.modules.iris.edit
import inir.modules.iris.prism.core
import inir.modules.iris.prism.controls

// Style opens on the desktop as it is worn now: every row under it is read here as it changes, and a look pointed in the
// gallery tries itself on. The picture comes out of the night, so the words have their own ground in any wallpaper.
Item {
    id: root
    signal closeAsked()
    property bool active: true

    readonly property color words: IrisDesign.wears("settings") ? IrisTone.ink : "#f4f4f6" // iris-literal: words on the poster's night, the same in every scheme
    readonly property real pad: PrismTheme.dp(24)
    readonly property bool narrow: root.width < PrismTheme.dp(620)
    readonly property var tried: PrismState.triedLook
    readonly property var retained: ({ look: null })
    readonly property var look: {
        if (root.active || !root.retained.look) {
            void Config.revision
            root.retained.look = root.tried ? IrisThemes.swatch(root.tried) : IrisThemes.swatch({ id: "", values: IrisThemes.current() })
        }
        return root.retained.look
    }
    readonly property bool own: !root.tried && (!IrisThemes.active || IrisThemes.modified)
    readonly property string facts: [root.look.glass ? Translation.tr("Glass") : Translation.tr("Solid"),
        root.look.shape < 0.75 ? Translation.tr("Sharp") : root.look.shape > 1.15 ? Translation.tr("Round") : Translation.tr("Soft"),
        String(root.look.titleFont).split(",")[0].replace(/ (Nerd Font( Mono| Propo)?|NF|NFM|NFP)$/, "")].join(" · ")

    implicitHeight: Math.round(Math.max(PrismTheme.dp(250), Math.min(PrismTheme.dp(340), root.width * 0.36)))

    ClippingRectangle {
        id: poster
        anchors.fill: parent
        radius: PrismTheme.cardRadius
        // Under Album the picture melts into the page itself.
        color: IrisDesign.wears("settings") ? IrisTone.deep : PrismTheme.night

        Item {
            id: desk
            anchors.fill: parent
            IrisThemeStage {
                anchors.fill: parent
                look: root.look
                lead: root.narrow ? 0 : Math.round(poster.width * 0.36)
            }
        }
        GlyphDissolve {
            surface: "settings"
            id: leaving
            anchors.fill: desk
            source: desk
            way: root.narrow ? 90 : 180
            start: root.narrow ? 0.4 : 0.5
            end: 0.86
            ragged: 0.2
        }
        GlyphField {
            surface: "settings"
            anchors.fill: desk
            source: leaving
            tracker: poster
            active: PrismTheme.motion
            tint: root.look.accent
        }

        Column {
            x: root.pad
            y: root.narrow ? Math.round(poster.height - height - keys.height - PrismTheme.dp(34)) : root.pad
            width: root.narrow ? poster.width - 2 * root.pad : Math.round(poster.width * 0.36)
            spacing: PrismTheme.dp(5)
            PrismText {
                width: parent.width
                text: root.tried ? String(root.tried.name) : IrisDesign.wears("settings") ? IrisDesign.name : IrisThemes.active ? String(IrisThemes.active.name) : Translation.tr("Your own")
                color: root.words
                font.family: root.look.titleFont
                font.pixelSize: PrismTheme.display
                font.weight: Font.DemiBold
                font.letterSpacing: -PrismTheme.display * 0.015
                wrapMode: Text.WordWrap
                maximumLineCount: 2
                lineHeight: 0.96
            }
            PrismText {
                width: parent.width
                text: root.tried ? Translation.tr("Press it to wear it") : IrisDesign.wears("settings") ? Translation.tr("Every page takes its colour from your picture") : root.own && IrisThemes.active ? Translation.tr("With your changes") : root.facts
                color: Qt.alpha(root.words, 0.66)
                font.pixelSize: PrismTheme.body
                wrapMode: Text.WordWrap
                maximumLineCount: 2
            }
            Item { width: 1; height: PrismTheme.dp(6) }
            Row {
                spacing: PrismTheme.dp(6)
                Repeater {
                    model: [root.look.accent, root.look.highlight, root.look.surface]
                    Rectangle {
                        required property color modelData
                        required property int index
                        width: PrismTheme.dp(index === 0 ? 34 : 18)
                        height: PrismTheme.dp(18)
                        radius: Math.min(height / 2, PrismTheme.dp(9) * Math.min(1, root.look.shape))
                        color: modelData
                        border.width: index === 2 ? 1 : 0
                        border.color: Qt.alpha(root.words, 0.22)
                        Behavior on color { enabled: !Recolour.moving; ColorAnimation { duration: PrismTheme.ms(220); easing.type: Easing.OutCubic } }
                    }
                }
            }
        }

        Flow {
            id: keys
            x: root.pad
            width: root.narrow ? poster.width - 2 * root.pad : Math.round(poster.width * 0.42)
            anchors.bottom: parent.bottom
            anchors.bottomMargin: PrismTheme.dp(20)
            spacing: PrismTheme.dp(8)
            PrismPill {
                tone: IrisDesign.wears("settings") ? "solid" : "art"
                glyph: "touch_app"
                text: Translation.tr("Edit on the desktop")
                onClicked: {
                    root.closeAsked()
                    IrisState.openCustomize("")
                }
            }
            PrismPill {
                visible: root.own
                tone: IrisDesign.wears("settings") ? "quiet" : "dark"
                glyph: "bookmark_add"
                text: Translation.tr("Save this look")
                onClicked: IrisThemes.save(Translation.tr("My theme %1").arg(IrisThemes.user.length + 1), "")
            }
            PrismRound {
                id: share
                property bool done: false
                overArt: !IrisDesign.wears("settings")
                smoked: !IrisDesign.wears("settings")
                implicitWidth: PrismTheme.dp(34)
                glyph: share.done ? "check" : "ios_share"
                activeFocusOnTab: true
                Keys.onReturnPressed: share.clicked()
                Keys.onSpacePressed: share.clicked()
                Accessible.role: Accessible.Button
                Accessible.name: Translation.tr("Copy to share")
                onClicked: {
                    const worn = root.own ? { id: "shared", name: Translation.tr("Your own"), values: IrisThemes.differences(IrisThemes.current()) } : IrisThemes.active
                    Quickshell.clipboardText = IrisThemes.exportText(worn)
                    share.done = true
                    shareRest.restart()
                }
                Timer { id: shareRest; interval: 1600; onTriggered: share.done = false }
            }
        }
    }
}
