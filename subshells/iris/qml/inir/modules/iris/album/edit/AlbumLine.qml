pragma ComponentBehavior: Bound

import QtQuick
import inir
import inir.services
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.shared.background.widgets
import inir.modules.iris.style
import inir.modules.iris.components

// What is at hand under the desktop, on the page itself, with no bar of its own. At the left the way back and the thing in
// hand: the desktop and what the page takes its colour from, or the chosen widget as the song that plays, its cover, its
// name and its keys. In the middle the tools, a song's timeline (AlbumTrack). At the right Undo, Done and Redo, Done
// the one solid key.
Item {
    id: root

    property string outputName: ""
    property var pages: []
    property string page: ""
    property var notes: ({})
    property var pictureOf: null
    property real edge: 0
    property bool animate: true
    readonly property real d: IrisStyle.density
    readonly property real gap: Math.round(10 * root.d)
    readonly property real keySide: Math.round(38 * root.d)
    signal toggled(string page)

    // ── Where each part stands, in this item ──
    readonly property rect endBody: Qt.rect(root.width - root.edge - acts.width, 0, acts.width, root.height)
    readonly property rect backBody: Qt.rect(root.edge - Math.round(8 * root.d), 0, root.keySide, root.height)
    readonly property real handX: root.backBody.x + root.keySide + Math.round(8 * root.d)
    // In the middle of the screen while there is room there, else in the middle of what is left between its neighbours.
    // The room at hand is the same whatever is in it, so the tools never move when a widget is chosen.
    readonly property real handLeast: Math.round(Math.min(410 * root.d, root.width * 0.27))
    readonly property real trackFrom: root.handX + root.handLeast + 2 * root.gap
    readonly property real trackTo: root.endBody.x - 2 * root.gap
    readonly property rect trackBody: Qt.rect(Math.round(Math.max(root.trackFrom, Math.min(root.trackTo - track.implicitWidth, (root.width - track.implicitWidth) / 2))),
        0, track.implicitWidth, root.height)
    readonly property real handRoom: root.trackBody.x - 2 * root.gap - root.handX
    readonly property rect handBody: Qt.rect(root.handX, 0, Math.min(root.handRoom, root.mode === "ask" ? ask.width : root.mode === "widget" ? hand.width : rest.width), root.height)
    readonly property var bodies: [root.backBody, root.handBody, root.trackBody, root.endBody]

    // ── What is at hand ──
    readonly property var widget: DesktopEditStage.chosen?.output === root.outputName ? DesktopEditStage.chosen.widget : null
    readonly property string mode: DesktopEditHistory.exitPending ? "ask" : root.widget ? "widget" : "rest"

    component Face: Row {
        property bool shown: false
        x: root.handX
        height: root.height
        opacity: shown ? 1 : 0
        visible: opacity > 0.01
        enabled: shown
        Behavior on opacity { NumberAnimation { duration: IrisStyle.duration(140); easing.type: IrisStyle.feedbackEasing } }
    }
    // A cover, a name and a line under it, all one key.
    component Record: MouseArea {
        id: record
        property alias cover: sleeve
        property string title: ""
        property string line: ""
        property real room: 200 * root.d
        anchors.verticalCenter: parent?.verticalCenter
        width: words.x + words.width
        height: sleeve.height
        hoverEnabled: true
        activeFocusOnTab: visible
        cursorShape: Qt.PointingHandCursor
        Accessible.role: Accessible.Button
        Accessible.onPressAction: record.clicked(null)
        Keys.onReturnPressed: record.clicked(null)
        Keys.onSpacePressed: record.clicked(null)
        IrisBodyShadow {
            anchors.fill: sleeve
            anchors.topMargin: Math.round(4 * root.d)
            radius: sleeve.radius
            blur: Math.round(14 * root.d)
            spread: -Math.round(3 * root.d)
            color: IrisTone.shadow
        }
        AlbumCover {
            id: sleeve
            width: Math.round(40 * root.d)
            height: width
            radius: Math.round(8 * root.d) // iris-literal: a small record's sleeve
            scale: record.pressed ? IrisStyle.pressScale(0.94) : 1
            Behavior on scale { NumberAnimation { duration: IrisStyle.duration(140); easing.type: IrisStyle.feedbackEasing } }
        }
        Rectangle {
            anchors.fill: sleeve
            anchors.margins: -3
            visible: record.activeFocus
            radius: sleeve.radius + 3
            color: "transparent"
            border.width: 2
            border.color: IrisTone.ink
        }
        Column {
            id: words
            anchors.verticalCenter: sleeve.verticalCenter
            x: sleeve.width + Math.round(12 * root.d)
            width: Math.min(Math.max(name.implicitWidth, note.implicitWidth), Math.max(0, record.room - x))
            IrisText {
                id: name
                width: parent.width
                text: record.title
                elide: Text.ElideRight
                color: IrisTone.ink
                font.pixelSize: IrisStyle.typeBody
                font.weight: IrisStyle.weight(Font.Bold)
            }
            IrisText {
                id: note
                width: parent.width
                visible: text.length > 0
                text: record.line
                elide: Text.ElideRight
                color: IrisTone.ink2
                font.pixelSize: IrisStyle.typeMeta
            }
        }
    }

    AlbumKey {
        x: root.backBody.x
        anchors.verticalCenter: parent.verticalCenter
        implicitHeight: root.keySide
        plain: true
        glyph: DesktopEditHistory.exitPending ? "close" : "arrow_back_ios_new"
        Accessible.name: DesktopEditHistory.exitPending ? Translation.tr("Keep editing") : Translation.tr("Back")
        onClicked: DesktopEditHistory.requestClose()
    }

    component Small: AlbumKey {
        implicitHeight: root.keySide
        glyphSize: Math.round(20 * root.d)
        plain: !lit
        anchors.verticalCenter: parent?.verticalCenter
    }
    Face {
        id: rest
        shown: root.mode === "rest"
        Column {
            anchors.verticalCenter: parent.verticalCenter
            width: Math.min(Math.max(place.implicitWidth, origins.implicitWidth), root.handRoom - discs.width - 2 * root.keySide - Math.round(26 * root.d))
            IrisText {
                id: place
                width: parent.width
                elide: Text.ElideRight
                text: Translation.tr("Desktop")
                color: IrisTone.ink
                font.family: IrisStyle.fontTitle
                font.pixelSize: IrisStyle.typeTitle
                font.weight: IrisStyle.weight(Font.Bold)
            }
            // As wide as the longest of what it may say: the discs beside it never move under the hand.
            Column {
                id: origins
                visible: false
                Repeater {
                    model: IrisTone.sources
                    delegate: IrisText { required property string modelData; text: discs.names[modelData]; font.pixelSize: IrisStyle.typeMeta }
                }
            }
            IrisText {
                width: parent.width
                elide: Text.ElideRight
                text: discs.names[IrisTone.source]
                color: IrisTone.ink2
                font.pixelSize: IrisStyle.typeMeta
            }
        }
        Item { width: Math.round(18 * root.d); height: 1 }
        AlbumDiscs { id: discs; anchors.verticalCenter: parent.verticalCenter }
        Item { width: Math.round(8 * root.d); height: 1 }
        Small {
            readonly property bool snaps: Config.options?.background?.widgets?.editGrid?.snap ?? true
            glyph: "grid_4x4"
            lit: snaps
            Accessible.name: Translation.tr("Snap to grid")
            Accessible.checkable: true
            Accessible.checked: snaps
            onClicked: Config.setNestedValue("background.widgets.editGrid.snap", !snaps)
        }
        Small {
            glyph: "settings"
            Accessible.name: Translation.tr("Settings")
            onClicked: {
                DesktopEditHistory.finish()
                GlobalStates.settingsOverlayRequestedKey = "desktop"
                GlobalStates.settingsOverlayOpen = true
            }
        }
    }
    Face {
        id: ask
        shown: root.mode === "ask"
        spacing: Math.round(14 * root.d)
        AlbumKey {
            anchors.verticalCenter: parent.verticalCenter
            words: Translation.tr("Discard changes")
            danger: true
            onClicked: DesktopEditHistory.cancel()
        }
        IrisText {
            anchors.verticalCenter: parent.verticalCenter
            text: Translation.tr("Unsaved · Done saves")
            color: IrisTone.ink2
            font.pixelSize: IrisStyle.typeMeta
        }
    }
    // The chosen widget.
    Face {
        id: hand
        // What it shows stays while it leaves.
        property var widget: null
        readonly property bool roomy: root.handRoom >= 400 * root.d
        Connections {
            target: root
            function onWidgetChanged(): void { if (root.widget) hand.widget = root.widget }
        }
        Component.onCompleted: hand.widget = root.widget
        shown: root.mode === "widget"
        spacing: Math.round(4 * root.d)

        Record {
            id: chosen
            room: root.handRoom - handKeys.width - Math.round(16 * root.d)
            title: hand.widget?.displayName ?? ""
            line: {
                const widget = hand.widget
                if (!widget) return ""
                const size = widget.sizeChoices.length > 1 ? widget.sizeLabels[widget.sizeClass] ?? "" : ""
                const design = widget.stacked ? "" : widget.designChoices.find(entry => entry.value === widget.widgetDesign)?.label ?? ""
                return [size, design].filter(part => part.length > 0).join(" · ")
            }
            cover.source: root.pictureOf ? root.pictureOf(hand.widget?.configEntryName ?? "") : ""
            cover.glyph: hand.widget?.identityGlyph ?? "widgets"
            Accessible.name: Translation.tr("Edit") + " " + chosen.title
            onClicked: hand.widget?.openQuickControls("widget")
        }
        Item { width: Math.round(8 * root.d); height: 1 }
        Row {
            id: handKeys
            anchors.verticalCenter: parent.verticalCenter
            spacing: Math.round(4 * root.d)
            AlbumSizes { anchors.verticalCenter: parent.verticalCenter; widget: hand.widget }
            Small {
                readonly property bool plated: hand.widget?.showBackground ?? false
                visible: hand.roomy && !(hand.widget?.locked ?? false) && (hand.widget?.plateOffered ?? false)
                glyph: plated ? "layers" : "layers_clear"
                Accessible.name: plated ? Translation.tr("Hide background") : Translation.tr("Show background")
                onClicked: hand.widget.setPlate(!plated)
            }
            Small {
                readonly property bool locked: hand.widget?.locked ?? false
                visible: hand.roomy || locked
                lit: locked
                glyph: locked ? "lock" : "lock_open"
                Accessible.name: locked ? Translation.tr("Unlock") : Translation.tr("Lock")
                onClicked: hand.widget._setOutputValue("locked", !locked)
            }
            Small {
                readonly property bool open: hand.widget?.quickControlsOpen ?? false
                lit: open
                glyph: "more_horiz"
                Accessible.name: Translation.tr("Edit")
                onClicked: open ? hand.widget.closeQuickControls() : hand.widget?.openQuickControls("widget")
            }
        }
    }

    AlbumTrack {
        id: track
        x: root.trackBody.x
        height: parent.height
        room: root.trackTo - root.trackFrom
        pages: root.pages
        page: root.page
        notes: root.notes
        animate: root.animate
        onToggled: page => root.toggled(page)
    }

    Row {
        id: acts
        anchors.right: parent.right
        anchors.rightMargin: root.edge
        height: parent.height
        spacing: root.gap
        AlbumKey {
            anchors.verticalCenter: parent.verticalCenter
            glyph: "undo"
            enabled: DesktopEditHistory.canUndo
            Accessible.name: Translation.tr("Undo")
            onClicked: DesktopEditHistory.undo()
        }
        AlbumKey {
            anchors.verticalCenter: parent.verticalCenter
            implicitHeight: root.keySide
            least: Math.round(108 * root.d)
            glyph: "check"
            words: Translation.tr("Done")
            solid: true
            onClicked: DesktopEditHistory.finish()
        }
        AlbumKey {
            anchors.verticalCenter: parent.verticalCenter
            glyph: "redo"
            enabled: DesktopEditHistory.canRedo
            Accessible.name: Translation.tr("Redo")
            onClicked: DesktopEditHistory.redo()
        }
    }
    // Said on the page itself, beside the keys it is about.
    IrisText {
        readonly property string said: DesktopEditHistory.exitPending ? "" : DesktopEditHistory.notice
        anchors.right: acts.left
        anchors.rightMargin: Math.round(16 * root.d)
        anchors.verticalCenter: parent.verticalCenter
        width: Math.min(implicitWidth, Math.max(0, acts.x - root.trackBody.x - root.trackBody.width - Math.round(32 * root.d)))
        visible: said.length > 0 && width > 60 * root.d
        text: said
        elide: Text.ElideRight
        color: IrisTone.ink2
        font.pixelSize: IrisStyle.typeMeta
    }
}
