pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Widgets
import inir.services
import inir.modules.common
import inir.modules.common.glyph
import inir.modules.common.widgets
import inir.modules.shared.wallpaperSelector
import inir.modules.nihil.style

// The online gallery on one sheet of glass. The chosen wallpaper stands at its near end, whole height, and comes apart
// into the glass; its name and keys lie on it. The catalog runs on from there.
Item {
    id: root

    required property var host
    readonly property var blurRegion: NihilStyle.nativeBlurAvailable ? glass.region : null
    readonly property real pad: NihilStyle.s(20)
    readonly property real gap: NihilStyle.s(12)
    readonly property real key: NihilStyle.s(36)
    readonly property real stage: Math.round(Math.min(root.width * 0.44, root.height * 0.95))

    function focusField(): void { field.input.forceActiveFocus(); field.input.selectAll() }
    function focusPictures(): void { mosaic.forceActiveFocus() }
    function toStart(): void { mosaic.toStart() }

    NGlass {
        id: glass
        anchors.fill: parent
        radius: NihilStyle.radiusWindow
        followPointer: true
    }

    Item {
        id: scene
        width: root.stage
        height: root.height
        CatalogPicture {
            id: picture
            anchors.fill: parent
            entry: root.host.selected
            playing: !root.host.enlarged
        }
        // The one shade its name reads on.
        Rectangle {
            anchors.bottom: parent.bottom
            width: parent.width
            height: Math.min(parent.height, words.height + NihilStyle.s(150))
            visible: picture.ready
            gradient: Gradient {
                GradientStop { position: 0; color: Qt.alpha(NihilStyle.pictureShade, 0) }
                GradientStop { position: 0.5; color: Qt.alpha(NihilStyle.pictureShade, 0.6) }
                GradientStop { position: 1; color: Qt.alpha(NihilStyle.pictureShade, 0.86) }
            }
        }
    }
    GlyphDissolve {
        anchors.fill: scene
        source: scene
        visible: picture.ready
        moving: true
        way: 0
        start: 0.66
        end: 1
        radius: glass.radius
    }
    MouseArea {
        anchors.fill: scene
        enabled: root.host.selected !== null
        cursorShape: Qt.PointingHandCursor
        onClicked: root.host.togglePreview()
    }

    Column {
        id: words
        x: root.pad + NihilStyle.s(4)
        anchors.bottom: parent.bottom
        anchors.bottomMargin: root.pad + NihilStyle.s(2)
        width: root.stage - 2 * root.pad - NihilStyle.s(28)
        spacing: NihilStyle.s(4)
        NText {
            width: parent.width
            text: root.host.warning || (root.host.selected ? root.host.title : Translation.tr("Online wallpapers"))
            wrapMode: Text.Wrap
            maximumLineCount: 2
            elide: Text.ElideRight
            font.family: NihilStyle.titleFontFamily
            font.pixelSize: NihilStyle.s(28)
            font.weight: Font.Medium
            color: picture.ready ? NihilStyle.pictureInk : NihilStyle.text
        }
        NText {
            width: parent.width
            visible: text.length > 0
            text: root.host.facts.join(" · ")
            elide: Text.ElideRight
            figures: true
            font.pixelSize: NihilStyle.textSmall
            color: Qt.alpha(picture.ready ? NihilStyle.pictureInk : NihilStyle.text, 0.76)
        }
        Item { width: 1; height: NihilStyle.s(8) }
        Row {
            spacing: NihilStyle.s(8)
            component OnPicture: NButton {
                height: NihilStyle.s(38)
                tone: Qt.alpha(NihilStyle.pictureShade, 0.5)
                hoverFill: Qt.alpha(NihilStyle.pictureShade, 0.76)
                hoverBorder: Qt.alpha(NihilStyle.pictureInk, 0.24)
                ink: NihilStyle.pictureInk
                NFocusRing {}
            }
            OnPicture {
                highlighted: true
                label: root.host.applyText
                enabled: root.host.canApply
                // Its place holds while it counts.
                width: Math.round(applyMeasure.advanceWidth + NihilStyle.s(28))
                onClicked: root.host.download()
                TextMetrics { id: applyMeasure; text: Translation.tr("Download and apply"); font.family: NihilStyle.fontFamily; font.pixelSize: NihilStyle.textBody; font.weight: Font.Medium }
            }
            OnPicture {
                visible: !!root.host.selected?.file_url_4k
                label: root.host.sharp ? "4K" : "HD"
                Accessible.name: Translation.tr("Resolution") + " " + label
                onClicked: root.host.sharp = !root.host.sharp
            }
            OnPicture {
                visible: root.host.selected !== null
                width: height
                icon: "open_in_full"
                Accessible.name: Translation.tr("Preview")
                onClicked: root.host.togglePreview()
            }
            OnPicture {
                visible: root.host.pageUrl.length > 0
                width: height
                icon: "open_in_new"
                Accessible.name: Translation.tr("Source")
                onClicked: root.host.openPage()
            }
        }
    }

    Item {
        id: side
        anchors { left: scene.right; right: parent.right; top: parent.top; bottom: parent.bottom; topMargin: root.pad; rightMargin: root.pad }

        NField {
            id: field
            width: parent.width - root.key - NihilStyle.s(8)
            height: root.key + NihilStyle.s(4)
            glyph: "search"
            clearable: true
            value: root.host.typed
            placeholder: Translation.tr("Search %1").arg(root.host.sourceName)
            onEdited: text => { root.host.typed = text; if (text.length === 0 && root.host.query.length > 0) root.host.look("") }
            onStepped: by => { if (by > 0) root.focusPictures() }
            onEntered: root.host.look(field.text)
        }
        NButton {
            anchors.right: parent.right
            width: field.height
            height: field.height
            icon: "close"
            Accessible.name: Translation.tr("Close")
            onClicked: root.host.dismiss()
        }

        component Words: ListView {
            id: strip
            property string current: ""
            signal chosen(string value)
            width: parent.width
            height: NihilStyle.s(30)
            orientation: ListView.Horizontal
            spacing: NihilStyle.s(2)
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            delegate: NButton {
                required property var modelData
                height: strip.height
                label: modelData.label
                tone: "transparent"
                ink: NihilStyle.textSecondary
                highlighted: String(modelData.value) === strip.current
                enabled: !root.host.waiting
                Accessible.role: Accessible.RadioButton
                Accessible.checked: highlighted
                onClicked: strip.chosen(String(modelData.value))
            }
        }
        // Pictures on one line and what moves on the next: every catalog in sight.
        Words {
            id: still
            anchors { top: field.bottom; topMargin: root.gap }
            model: root.host.sources.filter(source => !source.live)
            current: root.host.provider
            onChosen: value => root.host.chooseSource(value)
        }
        Words {
            id: live
            anchors { top: still.bottom; topMargin: NihilStyle.s(2) }
            model: root.host.sources.filter(source => source.live)
            current: root.host.provider
            onChosen: value => root.host.chooseSource(value)
        }
        NRule {
            id: rule
            anchors { top: live.bottom; topMargin: NihilStyle.s(8) }
            width: parent.width
        }
        Words {
            anchors { top: rule.bottom; topMargin: NihilStyle.s(8) }
            width: parent.width - fit.width - root.gap
            model: root.host.ideas
            current: root.host.query
            onChosen: value => root.host.look(value === root.host.query ? "" : value)
        }
        NSegmented {
            id: fit
            anchors { top: rule.bottom; topMargin: NihilStyle.s(8); right: parent.right }
            width: Math.min(parent.width * 0.5, Math.max(NihilStyle.s(230), (widest + NihilStyle.s(16)) * options.length))
            height: NihilStyle.s(30)
            accessibleName: Translation.tr("Resolution")
            options: root.host.fits
            current: root.host.fit
            onPicked: value => root.host.setFit(value)
        }

        CatalogMosaic {
            id: mosaic
            anchors { left: parent.left; right: parent.right; top: fit.bottom; bottom: parent.bottom; topMargin: root.gap; bottomMargin: NihilStyle.s(4) }
            enabled: !root.host.waiting
            images: root.host.images
            current: root.host.index
            loading: root.host.busy
            rowHeight: NihilStyle.s(Math.max(128, Math.min(190, root.height * 0.2)))
            gap: NihilStyle.s(6)
            radius: NihilStyle.radiusSmall
            ground: NihilStyle.fill
            onPicked: index => root.host.index = index
            onOpened: root.host.togglePreview()
            onEnded: root.host.more()
            // What is on is lit from its lower edge.
            mark: Item {
                id: lit
                readonly property var tile: parent?.tile ?? null
                opacity: tile?.drawn ?? 0
                visible: opacity > 0
                Rectangle {
                    anchors.fill: parent
                    radius: mosaic.radius
                    gradient: Gradient {
                        GradientStop { position: 0.5; color: Qt.alpha(NihilStyle.highlight, 0) }
                        GradientStop { position: 1; color: Qt.alpha(NihilStyle.highlight, 0.42) }
                    }
                }
                Rectangle {
                    anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: NihilStyle.s(7) }
                    width: Math.min(parent.width * 0.4, NihilStyle.s(56)) * lit.opacity
                    height: NihilStyle.s(3)
                    radius: height / 2
                    color: NihilStyle.highlight
                }
                Rectangle {
                    anchors.fill: parent
                    radius: mosaic.radius
                    color: "transparent"
                    border.width: NihilStyle.s(2)
                    border.color: NihilStyle.accent
                    visible: lit.tile?.focused ?? false
                }
            }
            foot: Item {
                implicitHeight: more.visible ? NihilStyle.s(48) : 0
                NButton {
                    id: more
                    anchors.centerIn: parent
                    visible: root.host.busy || root.host.failed || root.host.hasMore
                    enabled: !root.host.busy
                    label: root.host.busy ? Translation.tr("Loading…") : root.host.failed ? Translation.tr("Retry") : Translation.tr("More")
                    onClicked: root.host.failed ? root.host.retry() : root.host.more()
                }
            }
        }
        Column {
            anchors.centerIn: mosaic
            visible: root.host.images.length === 0 && !root.host.busy
            spacing: root.gap
            NEmpty {
                width: Math.min(mosaic.width, NihilStyle.s(340))
                icon: root.host.emptyGlyph
                title: root.host.emptyText
            }
            NButton {
                anchors.horizontalCenter: parent.horizontalCenter
                visible: root.host.failed
                label: Translation.tr("Retry")
                onClicked: root.host.retry()
            }
        }
    }
}
