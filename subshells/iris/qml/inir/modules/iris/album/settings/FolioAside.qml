pragma ComponentBehavior: Bound
import QtQuick
import inir.services
import inir.modules.common
import inir.modules.iris.components
import inir.modules.iris.style
import inir.modules.iris.settings
import inir.modules.iris.prism.core
import inir.modules.iris.prism.model
import inir.modules.iris.prism.controls

// The side column: the person's own cards, in their order (iris.appearance.settingsAside). Customize arranges them where
// they stand: dragged, taken off, or added from the ones below. It never says what the page beside it already says.
Item {
    id: root
    property bool active: true
    property string pageId: ""
    property bool everywhere: false
    property bool arranging: false
    signal reach(var row)
    signal pictureAsked()
    onActiveChanged: if (!root.active) root.arranging = false

    readonly property real pad: PrismTheme.dp(12)
    readonly property var catalog: [
        { id: "profile", label: "Profile", glyph: "person" },
        { id: "page", label: "This page", glyph: "article" },
        { id: "player", label: "Now playing", glyph: "music_note" },
        { id: "agenda", label: "Up next", glyph: "calendar_month" },
        { id: "forecast", label: "Forecast", glyph: "partly_cloudy_day" },
        { id: "vitals", label: "Vitals", glyph: "monitor_heart" }
    ]
    readonly property var blocks: {
        const ids = Array.from(Config.options?.iris?.appearance?.settingsAside ?? ["profile", "page", "player"], String)
        return ids.filter((id, at) => root.catalog.some(card => card.id === id) && ids.indexOf(id) === at)
    }
    readonly property var spare: root.catalog.filter(card => !root.blocks.includes(card.id))
    readonly property string playerForm: String(Config.options?.iris?.appearance?.settingsPlayer ?? "cover")
    function nameOf(id: string): string { return Translation.tr(root.catalog.find(card => card.id === id)?.label ?? id) }
    // Through Settings' own rows, so Ctrl+Z takes a card back like any other change.
    function write(path: string, value: var): void {
        const row = PrismModel.rows.find(row => row.path === path)
        if (row) PrismModel.write(row, value)
        else Config.setNestedValue(path, value)
    }
    function arrange(order: var): void { root.write("iris.appearance.settingsAside", order) }

    readonly property var faces: ({ profile: personCard, page: pageCard, player: playerCard, agenda: agendaCard, forecast: forecastCard, vitals: vitalsCard })
    Component {
        id: personCard
        FolioPerson {
            // Home opens on the person's own name already.
            readonly property bool shown: root.arranging || !root.everywhere || PrismState.searching
            visible: shown
            implicitHeight: shown ? PrismTheme.dp(48) : 0
            dated: root.blocks.includes("agenda")
            onPictureAsked: root.pictureAsked()
        }
    }
    Component {
        id: pageCard
        FolioPageCard {
            active: root.active
            pageId: root.pageId
            everywhere: root.everywhere
            arranging: root.arranging
            onReach: row => root.reach(row)
        }
    }
    Component { id: playerCard; FolioNowPlaying { form: root.playerForm; active: root.active && root.visible } }
    Component { id: agendaCard; FolioGlance { kind: "agenda"; active: root.active && root.visible } }
    Component { id: forecastCard; FolioGlance { kind: "forecast"; active: root.active && root.visible } }
    Component { id: vitalsCard; FolioGlance { kind: "vitals"; active: root.active && root.visible } }

    Flickable {
        id: scroll
        y: PrismTheme.dp(50)
        width: root.width
        height: foot.y - y
        // Room over the first card for the key on its corner.
        contentHeight: stack.y + stack.implicitHeight + PrismTheme.dp(16)
        boundsBehavior: Flickable.StopAtBounds
        clip: true
        Column {
            id: stack
            x: root.pad
            y: PrismTheme.dp(8)
            width: root.width - 2 * root.pad
            spacing: PrismTheme.dp(18)
            FolioArrange {
                width: parent.width
                d: PrismTheme.density * PrismTheme.fine
                gap: PrismTheme.dp(12)
                radius: PrismTheme.rowRadius
                order: root.blocks
                arranging: root.arranging
                nameOf: id => root.nameOf(id)
                optionOf: id => id !== "player" ? null : ({
                    glyph: root.playerForm === "bar" ? "album" : "view_agenda",
                    name: root.playerForm === "bar" ? Translation.tr("Cover") : Translation.tr("Bar"),
                    run: () => root.write("iris.appearance.settingsPlayer", root.playerForm === "bar" ? "cover" : "bar")
                })
                onArranged: order => root.arrange(order)
                card: Item {
                    id: face
                    readonly property string piece: String(parent?.piece ?? "")
                    implicitHeight: held.item?.implicitHeight ?? 0
                    Loader { id: held; width: parent.width; sourceComponent: root.faces[face.piece] ?? null }
                }
            }
            Column {
                visible: root.arranging && root.spare.length > 0
                width: parent.width
                spacing: PrismTheme.dp(10)
                PrismText {
                    x: PrismTheme.dp(4)
                    text: Translation.tr("Add")
                    color: PrismTheme.ink2
                    font.pixelSize: PrismTheme.small
                    font.weight: Font.DemiBold
                }
                FolioGallery {
                    width: parent.width
                    d: PrismTheme.density * PrismTheme.fine
                    radius: PrismTheme.rowRadius
                    ink: PrismTheme.ink
                    textSize: PrismTheme.small
                    items: root.arranging ? root.spare : []
                    onPicked: id => root.arrange(root.blocks.concat([id]))
                }
            }
        }
    }
    IrisScrollEdge {
        flick: scroll
        anchors.fill: scroll
        blurs: false
        reach: PrismTheme.dp(28)
        veil: PrismTheme.glass ? "transparent" : PrismTheme.canvas
    }

    // The column's own key, always in the same place: it opens the arranging and ends it.
    Item {
        id: foot
        y: root.height - height
        width: root.width
        height: key.height + 2 * root.pad
        PrismPill {
            id: key
            x: root.pad
            y: root.pad
            tone: root.arranging ? "solid" : "bare"
            glyph: root.arranging ? "check" : ""
            text: root.arranging ? Translation.tr("Done") : Translation.tr("Customize")
            onClicked: root.arranging = !root.arranging
        }
    }
}
