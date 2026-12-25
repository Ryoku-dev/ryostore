pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Widgets
import inir.services
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.common.glyph
import inir.modules.iris.style

MouseArea {
    id: card

    property string title: ""
    property bool chosen: false
    property bool stirBackdrop: true
    property bool naming: false
    property bool tooled: false
    property real calm: 0
    property string restGlyph: ""
    property real titleRoom: keys.visible ? keys.width : rest.visible ? rest.width + Math.round(4 * card.d) : 0
    default property alias art: pieces.data
    property alias tools: keys.data
    signal named(string name)
    signal namingLeft()

    readonly property real d: IrisStyle.density
    readonly property url backdrop: Wallpapers.stillUrlFor(String((card.calm === 0 ? Wallpapers.internalPreviewPath : "") || Wallpapers.effectiveWallpaperPath || ""))
    readonly property bool hot: card.containsMouse || card.activeFocus
    readonly property real pad: Math.round(10 * card.d)
    readonly property real head: Math.round(34 * card.d)
    readonly property real artWidth: card.width
    readonly property real artHeight: card.height - card.head

    hoverEnabled: true
    activeFocusOnTab: true
    cursorShape: Qt.PointingHandCursor
    Accessible.role: Accessible.Button
    Keys.onReturnPressed: card.clicked(null)
    Keys.onSpacePressed: card.clicked(null)

    ClippingRectangle {
        id: plate
        anchors.fill: parent
        radius: IrisStyle.radiusTile
        color: IrisStyle.posterGround

        Image {
            id: back
            anchors.fill: parent
            source: card.backdrop
            sourceSize: Qt.size(Math.ceil(card.width / 64) * 128, 0)
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            smooth: true
            retainWhileLoading: true
        }
        GlyphField {
            anchors.fill: parent
            source: back
            active: card.stirBackdrop && IrisStyle.motionEnabled && back.status === Image.Ready
            tracker: card
            tint: IrisStyle.accent
            warmth: IrisStyle.secondaryAccent
        }
        Rectangle { anchors.fill: parent; visible: card.calm > 0; color: Qt.alpha(IrisStyle.posterGround, card.calm) }
        PosterShade { id: shade; anchors.fill: parent }

        Item {
            id: stage
            y: card.head
            width: card.artWidth
            height: card.artHeight
            clip: true
            Item { id: pieces; anchors.fill: parent }
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: plate.radius
        color: "transparent"
        border.width: 2
        border.color: IrisStyle.accent
        visible: card.activeFocus
    }

    IrisText {
        id: title
        x: card.pad
        width: card.width - card.pad - Math.max(card.pad, card.titleRoom)
        height: card.head
        verticalAlignment: Text.AlignVCenter
        visible: !card.naming
        text: card.title
        color: shade.words
        font.pixelSize: IrisStyle.typeLabel
        font.weight: IrisStyle.weight(Font.DemiBold)
        elide: Text.ElideRight
    }
    MaterialSymbol {
        id: rest
        anchors.right: parent.right
        anchors.rightMargin: Math.round(8 * card.d)
        y: Math.round((card.head - height) / 2)
        visible: card.restGlyph.length > 0 && !keys.visible && !card.naming
        text: card.restGlyph
        iconSize: Math.round(17 * card.d)
        color: card.chosen ? IrisStyle.accentOnMedia : shade.words
    }
    Row {
        id: keys
        anchors.right: parent.right
        anchors.rightMargin: Math.round(4 * card.d)
        y: Math.round((card.head - height) / 2)
        visible: card.tooled && card.hot && !card.naming
    }

    Loader {
        x: card.pad
        width: card.width - 2 * card.pad
        height: card.head
        active: card.naming
        sourceComponent: TextInput {
            id: field
            property bool hadFocus: false
            verticalAlignment: TextInput.AlignVCenter
            text: card.title
            color: shade.words
            selectionColor: IrisStyle.accent
            selectedTextColor: IrisStyle.inkOnAccent
            font.family: IrisStyle.fontMain
            font.pixelSize: IrisStyle.typeLabel
            font.weight: IrisStyle.weight(Font.DemiBold)
            clip: true
            Accessible.name: Translation.tr("Rename")
            Component.onCompleted: Qt.callLater(() => { field.forceActiveFocus(); field.selectAll() })
            onAccepted: card.named(field.text)
            onActiveFocusChanged: {
                if (field.activeFocus) field.hadFocus = true
                else if (field.hadFocus) card.named(field.text)
            }
            Keys.onEscapePressed: event => { field.hadFocus = false; card.namingLeft(); event.accepted = true }
            Rectangle {
                width: parent.width
                height: 1
                y: parent.height - Math.round(6 * card.d)
                color: IrisStyle.accent
            }
        }
    }
}
