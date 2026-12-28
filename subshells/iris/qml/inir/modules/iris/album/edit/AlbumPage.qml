pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.modules.iris.style
import inir.modules.iris.components

// A page of controls laid out as an album's, from the top of the screen down: its picture from edge to edge, melting
// into the page; the name, who it is by and a line of facts, centred; a row of keys; then what it holds, as rows. It
// scrolls whole under two round keys that stay. The host gives the parts.
Item {
    id: root

    property Component hero: null
    property real heroHeight: Math.round(300 * root.d)
    property string title: ""
    property string subtitle: ""
    property string meta: ""
    property Component actions: null
    property Component body: null
    // The key opposite the way out: a glyph and its name, or nothing.
    property string toolGlyph: ""
    property string toolName: ""
    signal closed()
    signal tool()

    readonly property Item bodyItem: bodyLoader.item
    // What the page goes on for under its picture: the hero paints it, so both open on the desktop's side as one.
    readonly property real tail: Math.max(view.height, column.height) - root.heroHeight
    readonly property Item actionsItem: actionsLoader.item
    readonly property real d: IrisStyle.density
    readonly property real pad: Math.round(28 * root.d)
    clip: true
    function rewind(): void { view.contentY = 0 }

    Flickable {
        id: view
        anchors.fill: parent
        contentWidth: width
        contentHeight: column.height
        boundsBehavior: Flickable.StopAtBounds
        interactive: contentHeight > height + 1

        Loader {
            id: art
            width: view.width
            height: root.heroHeight
            sourceComponent: root.hero
        }

        Column {
            id: column
            width: view.width
            topPadding: Math.round(root.heroHeight * 0.88)
            bottomPadding: root.pad

            component Line: IrisText {
                x: root.pad
                width: column.width - 2 * root.pad
                visible: text.length > 0
                horizontalAlignment: Text.AlignHCenter
                elide: Text.ElideRight
                color: IrisTone.ink
            }
            Line {
                text: root.title
                font.family: IrisStyle.fontTitle
                font.pixelSize: IrisStyle.typeTitle + 4
                font.weight: IrisStyle.weight(Font.Bold)
            }
            Line {
                text: root.subtitle
                font.pixelSize: IrisStyle.typeHeadline + 1
            }
            Line {
                topPadding: Math.round(4 * root.d)
                text: root.meta
                color: IrisTone.ink2
                font.pixelSize: IrisStyle.typeFootnote
                font.weight: IrisStyle.weight(Font.DemiBold)
            }
            Item { width: 1; height: Math.round(18 * root.d) }
            Loader {
                id: actionsLoader
                x: root.pad
                width: parent.width - 2 * root.pad
                sourceComponent: root.actions
            }
            Item { width: 1; height: Math.round(20 * root.d) }
            Loader {
                id: bodyLoader
                x: root.pad
                width: parent.width - 2 * root.pad
                sourceComponent: root.body
            }
        }
    }
    // The page closes over what goes on past its foot.
    AlbumShore { flick: view; horizontal: false; head: false; side: 0.22 }

    component Corner: AlbumKey {
        y: Math.round(18 * root.d)
        implicitHeight: Math.round(38 * root.d)
        glyphSize: Math.round(20 * root.d)
        tipPosition: "bottom"
        colBackground: IrisTone.glass
        colBackgroundHover: IrisTone.hover
    }
    Corner {
        x: root.pad - Math.round(4 * root.d)
        glyph: "close"
        Accessible.name: Translation.tr("Close")
        onClicked: root.closed()
    }
    Corner {
        x: root.width - width - root.pad + Math.round(4 * root.d)
        visible: root.toolGlyph.length > 0
        glyph: root.toolGlyph
        Accessible.name: root.toolName
        onClicked: root.tool()
    }
}
