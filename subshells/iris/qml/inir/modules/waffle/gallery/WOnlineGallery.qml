pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.modules.common
import inir.modules.common.glyph
import inir.modules.shared.wallpaperSelector
import inir.modules.waffle.looks

// The online gallery as a Fluent store: search in the title bar, the sources in the navigation pane, and the chosen
// wallpaper as the spotlight over the catalog, losing focus toward its own words.
Item {
    id: root

    required property var host
    readonly property var blurRegion: Lattice.blurs ? sheet.region : null
    readonly property int pad: Lattice.space6

    function focusField(): void { field.take(); field.input.selectAll() }
    function focusPictures(): void { mosaic.forceActiveFocus() }
    function toStart(): void { mosaic.toStart() }

    LSurface {
        id: sheet
        anchors.fill: parent
        level: "flyout"
        elevation: 40
    }

    LText {
        id: heading
        x: root.pad
        height: Lattice.s(56)
        width: nav.width - Lattice.space4
        text: Translation.tr("Online wallpapers")
        kind: "bodyStrong"
    }
    LField {
        id: field
        anchors.horizontalCenter: parent.horizontalCenter
        y: Math.round((heading.height - height) / 2)
        width: Math.min(Lattice.s(460), parent.width - 2 * (heading.x + heading.width + Lattice.space5))
        glyph: "search"
        clearable: true
        navigates: true
        enabled: !root.host.waiting
        value: root.host.typed
        placeholder: Translation.tr("Search %1").arg(root.host.sourceName)
        onEdited: value => { root.host.typed = value; if (value.length === 0 && root.host.query.length > 0) root.host.look("") }
        onEntered: root.host.look(field.input.text)
        onStepped: by => { if (by > 0) root.focusPictures() }
        onEscaped: root.host.dismiss()
    }
    LButton {
        anchors { right: parent.right; rightMargin: Lattice.space4; verticalCenter: heading.verticalCenter }
        kind: "subtle"
        icon: "dismiss"
        tip: Translation.tr("Close")
        onClicked: root.host.dismiss()
    }

    Flickable {
        id: nav
        anchors { left: parent.left; top: heading.bottom; bottom: parent.bottom; leftMargin: Lattice.space3; bottomMargin: Lattice.space4 }
        width: Lattice.s(204)
        contentHeight: list.implicitHeight
        boundsBehavior: Flickable.StopAtBounds
        clip: true
        activeFocusOnTab: true
        Keys.onUpPressed: root.host.nextSource(-1)
        Keys.onDownPressed: root.host.nextSource(1)
        Column {
            id: list
            width: parent.width
            Repeater {
                model: root.host.sources
                delegate: Column {
                    id: entry
                    required property var modelData
                    required property int index
                    readonly property bool on: entry.modelData.value === root.host.provider
                    readonly property bool first: entry.index === 0 || root.host.sources[entry.index - 1].live !== entry.modelData.live
                    width: list.width
                    LText {
                        visible: entry.first
                        x: Lattice.space4
                        height: Lattice.s(entry.index === 0 ? 26 : 40)
                        verticalAlignment: Text.AlignBottom
                        bottomPadding: Lattice.space2
                        width: parent.width - 2 * x
                        text: entry.modelData.live ? Translation.tr("Live wallpapers") : Translation.tr("Pictures")
                        kind: "caption"
                        color: Lattice.textSecondary
                    }
                    MouseArea {
                        id: row
                        width: parent.width
                        height: Lattice.s(34)
                        hoverEnabled: true
                        enabled: !root.host.waiting
                        cursorShape: Qt.PointingHandCursor
                        Accessible.role: Accessible.RadioButton
                        Accessible.name: entry.modelData.label
                        Accessible.checked: entry.on
                        onClicked: root.host.chooseSource(entry.modelData.value)
                        LWash {
                            anchors.fill: parent
                            anchors.margins: 1
                            tone: entry.on ? Lattice.selected : row.containsMouse ? Lattice.subtleHover : Lattice.veil(Lattice.subtleHover, 0)
                        }
                        Rectangle {
                            width: Lattice.s(3)
                            height: entry.on ? Lattice.s(16) : 0
                            radius: width / 2
                            anchors.verticalCenter: parent.verticalCenter
                            color: Lattice.accent
                            Behavior on height { NumberAnimation { duration: Lattice.brisk; easing.type: Easing.OutCubic } }
                        }
                        LFocusRing { target: nav; shown: nav.activeFocus && entry.on }
                        LGlyph {
                            id: mark
                            x: Lattice.space4
                            anchors.verticalCenter: parent.verticalCenter
                            text: entry.modelData.live ? "videocam" : "image"
                            filled: entry.on
                            color: entry.on ? Lattice.accentText : Lattice.textSecondary
                        }
                        LText {
                            anchors { left: mark.right; leftMargin: Lattice.space4; right: parent.right; rightMargin: Lattice.s(20); verticalCenter: parent.verticalCenter }
                            text: entry.modelData.label
                        }
                        // The ones the quick picker lists too.
                        Rectangle {
                            visible: entry.modelData.picked
                            anchors { right: parent.right; rightMargin: Lattice.space4; verticalCenter: parent.verticalCenter }
                            width: Lattice.space2
                            height: width
                            radius: width / 2
                            color: Lattice.textTertiary
                        }
                    }
                }
            }
        }
    }

    Item {
        id: page
        anchors { left: nav.right; leftMargin: Lattice.space5; right: parent.right; rightMargin: root.pad; top: heading.bottom; bottom: parent.bottom }

        Rectangle {
            id: spotlight
            width: parent.width
            height: Math.round(Math.max(Lattice.s(188), Math.min(Lattice.s(300), root.height * 0.33)))
            radius: Lattice.radiusCard
            color: Lattice.layer
            border.width: 1
            border.color: Lattice.strokeCard

            Item {
                id: scene
                anchors { right: parent.right; top: parent.top; bottom: parent.bottom; margins: 1 }
                width: Math.round(parent.width * 0.7)
                CatalogPicture {
                    id: picture
                    anchors.fill: parent
                    entry: root.host.selected
                    playing: !root.host.enlarged
                }
            }
            GlyphDissolve {
                anchors.fill: scene
                source: scene
                visible: picture.ready
                moving: true
                way: 180
                start: 0.42
                end: 0.98
                radius: Lattice.radiusCard - 1
                points: 0
                ragged: 0.06
            }
            MouseArea {
                anchors.fill: scene
                enabled: root.host.selected !== null
                cursorShape: Qt.PointingHandCursor
                onClicked: root.host.togglePreview()
            }
            Column {
                anchors { left: parent.left; leftMargin: root.pad; verticalCenter: parent.verticalCenter }
                width: Math.round(parent.width * 0.42)
                spacing: Lattice.space2
                LText {
                    width: parent.width
                    text: root.host.warning || (root.host.selected ? root.host.title : root.host.sourceName)
                    kind: "title"
                    color: root.host.warning ? Lattice.critical : Lattice.text
                    wrapMode: Text.Wrap
                    maximumLineCount: 2
                }
                LText {
                    width: parent.width
                    visible: text.length > 0
                    text: root.host.facts.join(" · ")
                    color: Lattice.textSecondary
                }
                LText {
                    width: parent.width
                    visible: text.length > 0
                    text: root.host.tags.slice(root.host.selected?.title ? 0 : 1, 5).join(", ")
                    kind: "caption"
                    color: Lattice.textTertiary
                }
                Item { width: 1; height: Lattice.space3 }
                Row {
                    spacing: Lattice.space3
                    LButton {
                        kind: "accent"
                        text: root.host.applyText
                        enabled: root.host.canApply
                        // Its place holds while it counts.
                        width: Math.ceil(applyMeasure.advanceWidth) + Lattice.space4 * 2
                        onClicked: root.host.download()
                        TextMetrics { id: applyMeasure; text: Translation.tr("Download and apply"); font.family: Lattice.font; font.pixelSize: Lattice.body }
                    }
                    LButton {
                        visible: !!root.host.selected?.file_url_4k
                        text: root.host.sharp ? "4K" : "HD"
                        width: Lattice.s(48)
                        tip: Translation.tr("Resolution")
                        onClicked: root.host.sharp = !root.host.sharp
                    }
                    LButton {
                        icon: "arrow-maximize"
                        tip: Translation.tr("Preview")
                        enabled: root.host.selected !== null
                        onClicked: root.host.togglePreview()
                    }
                    LButton {
                        visible: root.host.pageUrl.length > 0
                        icon: "open"
                        tip: Translation.tr("Source")
                        onClicked: root.host.openPage()
                    }
                }
            }
        }

        ListView {
            id: ideas
            anchors { left: parent.left; right: fit.left; rightMargin: Lattice.space4; top: spotlight.bottom; topMargin: Lattice.space4 }
            height: Lattice.controlHeight
            orientation: ListView.Horizontal
            spacing: Lattice.space2
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            model: root.host.ideas
            delegate: LButton {
                required property var modelData
                text: modelData.label
                implicitWidth: Math.max(Lattice.s(56), measure.advanceWidth + Lattice.space4 * 2)
                checkable: true
                checked: modelData.value === root.host.query
                showTip: false
                enabled: !root.host.waiting
                onClicked: root.host.look(checked ? "" : modelData.value)
                TextMetrics { id: measure; text: modelData.label; font.family: Lattice.font; font.pixelSize: Lattice.body }
            }
        }
        LSegmented {
            id: fit
            anchors { right: parent.right; top: spotlight.bottom; topMargin: Lattice.space4 }
            width: Math.min(Lattice.s(300), page.width * 0.45)
            height: Lattice.controlHeight
            accessibleName: Translation.tr("Resolution")
            options: root.host.fits
            current: root.host.fit
            onPicked: value => root.host.setFit(value)
        }

        CatalogMosaic {
            id: mosaic
            anchors { left: parent.left; right: parent.right; top: ideas.bottom; topMargin: Lattice.space4; bottom: parent.bottom; bottomMargin: Lattice.space3 }
            enabled: !root.host.waiting
            images: root.host.images
            current: root.host.index
            loading: root.host.busy
            rowHeight: Lattice.s(Math.max(132, Math.min(200, root.height * 0.21)))
            gap: Lattice.space3
            radius: Lattice.radiusCard
            ground: Lattice.layer
            onPicked: index => root.host.index = index
            onOpened: root.host.togglePreview()
            onEnded: root.host.more()
            // Fluent's chosen picture: the accent round it and its check in the corner.
            mark: Item {
                id: chosen
                readonly property var tile: parent?.tile ?? null
                opacity: tile?.drawn ?? 0
                visible: opacity > 0
                Rectangle {
                    anchors.fill: parent
                    radius: Lattice.radiusCard
                    color: "transparent"
                    border.width: Lattice.s(2)
                    border.color: Lattice.accent
                }
                Rectangle {
                    anchors { right: parent.right; top: parent.top; margins: Lattice.space3 }
                    width: Lattice.s(20)
                    height: width
                    radius: Lattice.radiusControl
                    color: Lattice.accent
                    LGlyph { anchors.centerIn: parent; text: "checkmark"; size: Lattice.s(14); color: Lattice.accentInk; filled: true }
                }
            }
            foot: Item {
                implicitHeight: more.visible ? Lattice.s(48) : 0
                LButton {
                    id: more
                    anchors.centerIn: parent
                    kind: "subtle"
                    visible: root.host.busy || root.host.failed || root.host.hasMore
                    enabled: !root.host.busy
                    text: root.host.busy ? Translation.tr("Loading…") : root.host.failed ? Translation.tr("Retry") : Translation.tr("More")
                    onClicked: root.host.failed ? root.host.retry() : root.host.more()
                }
            }
        }
        Column {
            anchors.centerIn: mosaic
            visible: root.host.images.length === 0 && !root.host.busy
            spacing: Lattice.space4
            LEmpty {
                icon: root.host.failed ? "cloud-off" : "globe-search"
                title: root.host.emptyText
                art: Math.min(Lattice.s(108), mosaic.height * 0.4)
            }
            LButton {
                anchors.horizontalCenter: parent.horizontalCenter
                visible: root.host.failed
                text: Translation.tr("Retry")
                onClicked: root.host.retry()
            }
        }
    }
}
