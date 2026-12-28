pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.modules.common.widgets
import inir.modules.iris.components
import inir.modules.iris.style

// The cards still to be had, under the ones already out: a card each, its mark in the accent and its name. A press adds it.
//   items   [{ id, label, glyph }]
Grid {
    id: root

    property var items: []
    property real d: IrisStyle.density
    property real radius: IrisStyle.radiusTile
    property color ink: IrisStyle.text
    property color inkQuiet: IrisStyle.subtext
    property real textSize: IrisStyle.typeMeta
    property int across: 2
    signal picked(string id)

    columns: root.across
    spacing: Math.round(8 * root.d)
    readonly property real cell: Math.floor((root.width - (root.columns - 1) * root.spacing) / Math.max(1, root.columns))
    // Every tile as tall as the longest name asks for, so the lines stay level in any language.
    readonly property real tall: {
        let most = 0
        for (const child of root.children) if (child.needs !== undefined) most = Math.max(most, child.needs)
        return most
    }

    Repeater {
        model: root.items
        delegate: FolioSlab {
            id: tile
            required property var modelData
            readonly property real needs: Math.max(mark.height, name.implicitHeight) + Math.round(26 * root.d)
            width: root.cell
            height: Math.max(tile.needs, root.tall)
            radius: root.radius
            pointed: area.containsMouse
            pressed: area.pressed
            keyed: tile.activeFocus

            activeFocusOnTab: true
            Accessible.role: Accessible.Button
            Accessible.name: Translation.tr("Add %1").arg(name.text)
            Accessible.onPressAction: root.picked(String(tile.modelData.id))
            Keys.onReturnPressed: root.picked(String(tile.modelData.id))
            Keys.onSpacePressed: root.picked(String(tile.modelData.id))

            MaterialSymbol {
                id: mark
                x: Math.round(12 * root.d)
                anchors.verticalCenter: parent.verticalCenter
                text: String(tile.modelData.glyph ?? "add")
                fill: 1
                iconSize: Math.round(18 * root.d)
                color: IrisStyle.accent
            }
            IrisText {
                id: name
                anchors.left: mark.right
                anchors.leftMargin: Math.round(8 * root.d)
                anchors.right: parent.right
                anchors.rightMargin: Math.round(10 * root.d)
                anchors.verticalCenter: parent.verticalCenter
                text: Translation.tr(String(tile.modelData.label ?? ""))
                color: area.containsMouse || tile.activeFocus ? root.ink : root.inkQuiet
                font.pixelSize: root.textSize
                font.weight: IrisStyle.weight(Font.Medium)
                wrapMode: Text.Wrap
                maximumLineCount: 2
                elide: Text.ElideRight
            }
            MouseArea {
                id: area
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.picked(String(tile.modelData.id))
            }
        }
    }
}
