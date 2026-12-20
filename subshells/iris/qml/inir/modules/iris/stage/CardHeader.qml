pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import inir.modules.common.widgets
import inir.modules.iris.style
import inir.modules.iris.components
import Ryoku.Ui.Singletons

RowLayout {
    id: header
    property string glyph: ""
    property string title: ""
    property string detail: ""
    property color tint: IrisStyle.accent
    default property alias actions: actionRow.data
    Layout.fillWidth: true
    spacing: Math.round(10 * IrisStyle.density)
    // The active Design may draw the head its own way (AIRISU: a line glyph, the name wide in capitals with the body
    // stripe, the detail in mono); the actions stay here.
    Item {
        visible: headSkin.active
        Layout.fillWidth: true
        implicitHeight: headSkin.item?.implicitHeight ?? 0
        IrisSkin { id: headSkin; part: "cardHeader"; host: header }
    }
    IrisPlate {
        visible: !headSkin.active && header.glyph.length > 0
        implicitWidth: Math.round(30 * IrisStyle.density)
        implicitHeight: implicitWidth
        radius: IrisStyle.iconRadius(width)
        color: IrisStyle.tintFill(header.tint)
        MaterialSymbol { anchors.centerIn: parent; text: header.glyph; fill: 1; iconSize: Math.round(18 * IrisStyle.density); color: header.tint }
    }
    ColumnLayout {
        visible: !headSkin.active
        Layout.fillWidth: true
        Layout.minimumWidth: 0
        spacing: Math.round(2 * IrisStyle.density)
        IrisText {
            Layout.fillWidth: true
            text: header.title
            font.weight: IrisStyle.weight(Font.DemiBold)
            font.pixelSize: IrisStyle.typeHeadline
            elide: Text.ElideRight
        }
        IrisText {
            Layout.fillWidth: true
            visible: text.length > 0
            text: I18n.tr(header.detail)
            role: IrisText.Meta
            elide: Text.ElideRight
        }
    }
    // Sized by its actions: a nested layout fills by default and took half the head from a skinned title.
    RowLayout { id: actionRow; Layout.fillWidth: false; spacing: Math.round(4 * IrisStyle.density) }
}
