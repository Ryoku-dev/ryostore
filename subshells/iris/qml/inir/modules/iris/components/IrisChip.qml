pragma ComponentBehavior: Bound

import QtQuick
import inir.modules.common.widgets
import inir.modules.iris.style

IrisButton {
    id: chip
    bare: IrisDesign.albumAt(chip) && !chip.emphasized && !chip.skinned
    quiet: chip.bare
    property string glyph: ""
    property string label: ""
    property int order: -1
    property string artwork: ""
    readonly property real d: IrisStyle.density
    readonly property real inset: Math.round((chip.bare ? 6 : 12) * chip.d)
    property real labelCap: Math.round(200 * chip.d)
    property string labelFamily: ""

    implicitHeight: Math.max(Math.round(30 * chip.d), Math.round(chipLabel.implicitHeight + 10 * chip.d))
    // a glyph with no label is a round chip of its glyph alone
    implicitWidth: chip.label.length === 0 && chip.glyph.length > 0 && chip.order < 0 && chip.artwork.length === 0 ? implicitHeight
        : chipLabel.lead + Math.min(chipLabel.implicitWidth, chip.labelCap) + chip.inset * 2
    buttonRadius: chip.skinned ? 0 : IrisStyle.controlPlated ? IrisStyle.pieceRadius(height) : height / 2
    buttonRadiusPressed: buttonRadius
    Accessible.name: chip.label

    // A bare word chosen stands over a line of its own ink.
    Rectangle {
        visible: chip.bare && chip.selected
        x: chip.inset
        y: chipRow.y + chipRow.height + Math.round(2 * chip.d)
        width: parent.width - 2 * x
        height: Math.max(1, Math.round(2 * chip.d))
        color: chip.foreground
    }

    Row {
        id: chipRow
        anchors.centerIn: parent
        spacing: Math.round(5 * chip.d)
        IrisText {
            id: chipOrder
            visible: chip.order >= 0
            anchors.verticalCenter: parent.verticalCenter
            text: chip.order + 1
            color: chip.foreground
            font.family: IrisStyle.fontNumbers
            font.pixelSize: IrisStyle.typeLabel
            font.weight: IrisStyle.weight(Font.Bold)
            font.features: { "tnum": 1 }
        }
        IrisArtwork {
            id: chipArt
            visible: chip.artwork.length > 0
            anchors.verticalCenter: parent.verticalCenter
            width: Math.round(20 * chip.d)
            height: width
            radius: IrisStyle.iconRadius(width)
            source: chip.artwork
            decodeSize: width * 2
        }
        MaterialSymbol {
            id: chipGlyph
            visible: chip.glyph.length > 0
            anchors.verticalCenter: parent.verticalCenter
            text: chip.glyph
            fill: 1
            iconSize: 16 * chip.d
            color: chip.foreground
        }
        IrisText {
            id: chipLabel
            visible: chip.label.length > 0
            anchors.verticalCenter: parent.verticalCenter
            readonly property real lead: (chipOrder.visible ? chipOrder.implicitWidth + chipRow.spacing : 0)
                + (chipArt.visible ? chipArt.width + chipRow.spacing : 0)
                + (chipGlyph.visible ? chipGlyph.implicitWidth + chipRow.spacing : 0)
            width: Math.max(0, Math.min(implicitWidth, chip.labelCap, chip.width - chip.inset * 2 - lead))
            elide: Text.ElideRight
            text: chip.label
            color: chip.foreground
            // Under a Design's skin a chip is a tab of its form, in the Design's own face and in sentence case: mono
            // capitals read as the costume every "tech" design wears, never as a label.
            font.family: chip.labelFamily.length > 0 ? chip.labelFamily : IrisStyle.fontMain
            font.pixelSize: chip.skinned ? IrisStyle.typeMeta : IrisStyle.typeLabel
            font.weight: chip.selected || chip.emphasized ? IrisStyle.weight(Font.DemiBold) : IrisStyle.weight(Font.Medium)
        }
    }
}
