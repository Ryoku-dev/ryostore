pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
import inir.services
import inir.modules.common
import inir.modules.common.glyph
import inir.modules.common.widgets
import inir.modules.shared.wallpaperSelector
import inir.modules.iris.style
import inir.modules.iris.components

// The online gallery as a film's page: the chosen wallpaper opens it from edge to edge and melts into the page where its
// name stands, and the rest of the catalog comes up from under it. Scrolling folds the picture away; its name and what
// to do with it stay.
Item {
    id: root

    required property var host
    readonly property real d: IrisStyle.density
    // A dialog: it wears what the cards wear.
    readonly property string irisPlace: "cards"
    readonly property bool album: IrisDesign.wears("cards")
    readonly property int pad: Math.round(20 * root.d)
    readonly property int gap: Math.round(12 * root.d)
    // With nothing to show there is no picture to open on.
    readonly property int full: root.host.selected === null && !root.host.busy ? root.least : Math.round(Math.max(root.least, Math.min(root.height * 0.54, root.width * 0.4)))
    readonly property int least: tools.height + foot.height + 2 * root.pad + root.gap

    function focusField(): void { field.forceActiveFocus(); field.selectAll() }
    function focusPictures(): void { mosaic.forceActiveFocus() }
    function toStart(): void { mosaic.toStart() }

    IrisSurface {
        id: page
        anchors.fill: parent
        radius: IrisStyle.radiusPlate
        raised: true
    }

    CatalogMosaic {
        id: mosaic
        anchors { fill: parent; leftMargin: root.pad; rightMargin: root.pad }
        enabled: !root.host.waiting
        images: root.host.images
        current: root.host.index
        loading: root.host.busy
        lead: root.full + root.gap
        cover: head.height
        rowHeight: Math.round(Math.max(150, Math.min(220, root.height * 0.25)) * root.d)
        gap: Math.round(8 * root.d)
        radius: root.album ? Math.round(6 * root.d) : IrisStyle.radiusTile // iris-literal: a print's corner on the page
        inset: Math.round(6 * root.d)
        ground: IrisStyle.fillQuiet
        onPicked: index => root.host.index = index
        onOpened: root.host.togglePreview()
        onEnded: root.host.more()
        mark: Rectangle {
            readonly property var tile: parent?.tile ?? null
            radius: mosaic.radius + mosaic.inset
            color: "transparent"
            border.width: Math.round(2 * root.d)
            border.color: root.album ? IrisStyle.text : IrisStyle.accent
            opacity: tile?.drawn ?? 0
        }
        foot: Item {
            implicitHeight: root.host.busy || root.host.failed || root.host.hasMore ? Math.round(52 * root.d) : root.pad
            IrisButton {
                anchors.centerIn: parent
                visible: root.host.busy || root.host.failed || root.host.hasMore
                enabled: !root.host.busy
                quiet: true
                text: root.host.busy ? Translation.tr("Loading…") : root.host.failed ? Translation.tr("Retry") : Translation.tr("More")
                onClicked: root.host.failed ? root.host.retry() : root.host.more()
            }
        }
    }

    Item {
        id: head
        width: parent.width
        height: Math.max(root.least, root.full - mosaic.contentY)

        Item {
            id: scene
            anchors.fill: parent
            clip: true
            CatalogPicture {
                id: picture
                width: parent.width
                height: root.full
                y: Math.round((head.height - root.full) * 0.4)
                entry: root.host.selected
                playing: !root.host.enlarged
            }
        }
        GlyphDissolve {
            anchors.fill: parent
            source: scene
            visible: picture.ready
            moving: true
            way: 90
            start: 0.5
            end: 0.98
            radius: page.radius
            points: 0
            ragged: 0
            grain: 0
        }
        MouseArea {
            anchors.fill: parent
            enabled: root.host.selected !== null
            cursorShape: Qt.PointingHandCursor
            onClicked: root.host.togglePreview()
        }
        // What an ink needs over a bright picture, at the head and under the name.
        Rectangle {
            width: parent.width
            height: tools.height + 3 * root.pad
            topLeftRadius: page.radius
            topRightRadius: page.radius
            gradient: Gradient {
                GradientStop { position: 0; color: Qt.alpha(IrisStyle.surfaceOpaque, 0.86) }
                GradientStop { position: 0.55; color: Qt.alpha(IrisStyle.surfaceOpaque, 0.62) }
                GradientStop { position: 1; color: Qt.alpha(IrisStyle.surfaceOpaque, 0) }
            }
        }
        Rectangle {
            anchors.bottom: parent.bottom
            width: parent.width
            height: Math.min(parent.height, foot.height + 4 * root.pad)
            gradient: Gradient {
                GradientStop { position: 0; color: Qt.alpha(IrisStyle.surfaceOpaque, 0) }
                GradientStop { position: 0.5; color: Qt.alpha(IrisStyle.surfaceOpaque, 0.5) }
                GradientStop { position: 1; color: Qt.alpha(IrisStyle.surfaceOpaque, 0) }
            }
        }

        RowLayout {
            id: tools
            anchors { left: parent.left; right: parent.right; top: parent.top; margins: root.pad }
            height: Math.round(36 * root.d)
            spacing: Math.round(8 * root.d)
            IrisSegmented {
                Layout.preferredHeight: tools.height
                Layout.preferredWidth: Math.max(fitWidth, Math.round(150 * root.d))
                accessibleName: Translation.tr("Kind")
                options: [{ value: false, label: Translation.tr("Pictures") }, { value: true, label: Translation.tr("Live") }]
                current: root.host.live
                onPicked: value => root.host.chooseSource((value ? Wallhaven.liveProviderIds : Wallhaven.pictureProviderIds)[0])
            }
            IrisSegmented {
                Layout.preferredHeight: tools.height
                Layout.preferredWidth: Math.round(needTotal + 2 * inset + 12 * root.d)
                Layout.maximumWidth: root.width - Math.round(440 * root.d)
                accessibleName: Translation.tr("Source")
                options: root.host.sources.filter(source => source.live === root.host.live)
                current: root.host.provider
                onPicked: value => root.host.chooseSource(value)
            }
            Item { Layout.fillWidth: true; Layout.maximumWidth: root.gap }
            IrisField {
                id: field
                Layout.fillWidth: true
                Layout.minimumWidth: Math.round(120 * root.d)
                Layout.preferredHeight: tools.height
                enabled: !root.host.waiting
                placeholderText: Translation.tr("Search %1").arg(root.host.sourceName)
                text: root.host.typed
                onTextEdited: root.host.typed = text
                onAccepted: root.host.look(text)
                Keys.onDownPressed: root.focusPictures()
            }
            IrisIconButton {
                implicitWidth: tools.height
                materialIcon: "close"
                tooltip: Translation.tr("Close")
                Accessible.name: Translation.tr("Close")
                onClicked: root.host.dismiss()
            }
        }

        ColumnLayout {
            id: foot
            anchors { left: parent.left; right: parent.right; bottom: parent.bottom; leftMargin: root.pad; rightMargin: root.pad }
            spacing: root.gap
            RowLayout {
                Layout.fillWidth: true
                spacing: Math.round(8 * root.d)
                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.minimumWidth: 0
                    spacing: Math.round(2 * root.d)
                    IrisText {
                        Layout.fillWidth: true
                        text: root.host.warning || (root.host.selected ? root.host.title : Translation.tr("Online wallpapers"))
                        elide: Text.ElideRight
                        color: root.host.warning ? IrisStyle.danger : IrisStyle.text
                        font.family: IrisStyle.fontTitle
                        font.pixelSize: IrisStyle.typeTitleL
                        font.weight: IrisStyle.weight(Font.Bold)
                    }
                    IrisText {
                        Layout.fillWidth: true
                        text: root.host.facts.join(" · ") || " "
                        elide: Text.ElideRight
                        color: IrisStyle.textSecondary
                        font.pixelSize: IrisStyle.typeMeta
                    }
                }
                IrisSegmented {
                    visible: !!root.host.selected?.file_url_4k
                    Layout.preferredHeight: Math.round(36 * root.d)
                    Layout.preferredWidth: Math.max(fitWidth, Math.round(100 * root.d))
                    accessibleName: Translation.tr("Resolution")
                    options: [{ value: true, label: "4K" }, { value: false, label: "HD" }]
                    current: root.host.sharp
                    onPicked: value => root.host.sharp = value
                }
                IrisIconButton {
                    visible: root.host.pageUrl.length > 0
                    implicitWidth: Math.round(36 * root.d)
                    materialIcon: "open_in_new"
                    tooltip: Translation.tr("Source")
                    Accessible.name: Translation.tr("Source")
                    onClicked: root.host.openPage()
                }
                IrisIconButton {
                    implicitWidth: Math.round(36 * root.d)
                    materialIcon: "open_in_full"
                    enabled: root.host.selected !== null
                    tooltip: Translation.tr("Preview")
                    Accessible.name: Translation.tr("Preview")
                    onClicked: root.host.togglePreview()
                }
                IrisButton {
                    implicitHeight: Math.round(36 * root.d)
                    implicitWidth: Math.round(applyMetrics.advanceWidth + 40 * root.d)
                    buttonRadius: IrisStyle.capsule(height)
                    buttonRadiusPressed: IrisStyle.capsule(height)
                    emphasized: true
                    text: root.host.applyText
                    enabled: root.host.canApply
                    onClicked: root.host.download()
                    TextMetrics { id: applyMetrics; font.family: IrisStyle.fontMain; font.pixelSize: IrisStyle.typeLabel; font.weight: IrisStyle.weight(Font.DemiBold); text: Translation.tr("Download and apply") }
                }
            }
            RowLayout {
                Layout.fillWidth: true
                spacing: root.gap
                ListView {
                    Layout.fillWidth: true
                    implicitHeight: Math.round(32 * root.d)
                    orientation: ListView.Horizontal
                    spacing: Math.round(6 * root.d)
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds
                    // Its subjects, and what this picture is of.
                    model: root.host.ideas.concat(root.host.tags.slice(root.host.selected?.title ? 0 : 1, 6).map(tag => ({ value: tag, label: tag })))
                    delegate: IrisChip {
                        required property var modelData
                        implicitHeight: Math.round(32 * root.d)
                        label: modelData.label
                        selected: modelData.value === root.host.query
                        enabled: !root.host.waiting
                        onClicked: root.host.look(selected ? "" : modelData.value)
                    }
                }
                IrisSegmented {
                    Layout.preferredHeight: Math.round(32 * root.d)
                    Layout.preferredWidth: fitWidth
                    accessibleName: Translation.tr("Resolution")
                    options: root.host.fits
                    current: root.host.fit
                    onPicked: value => root.host.setFit(value)
                }
            }
        }
    }

    Column {
        anchors { horizontalCenter: parent.horizontalCenter; top: head.bottom; topMargin: root.pad }
        width: Math.min(parent.width - 2 * root.pad, Math.round(360 * root.d))
        spacing: root.gap
        visible: root.host.images.length === 0 && !root.host.busy
        IrisEmpty {
            width: parent.width
            glyph: root.host.emptyGlyph
            text: root.host.emptyText
        }
        IrisButton {
            anchors.horizontalCenter: parent.horizontalCenter
            visible: root.host.failed
            text: Translation.tr("Retry")
            onClicked: root.host.retry()
        }
    }
}
