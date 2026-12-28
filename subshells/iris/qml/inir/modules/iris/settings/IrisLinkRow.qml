pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.modules.common.widgets
import inir.modules.iris.components
import inir.modules.iris.style

MouseArea {
    id: root

    property var entry: ({})
    property bool tinted: true
    property bool last: true
    // Straight on a page: the mark and the arrow stand on its edges, and the hover runs past them.
    property bool flush: false

    width: parent ? parent.width : 0
    height: Math.round(46 * IrisStyle.settingsDensity)
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    Accessible.role: Accessible.Button
    Accessible.name: root.entry.label ?? ""
    onClicked: root.entry.action()

    // Concentric with the card it lies in; cut like it under a chamfer.
    Rectangle {
        id: plate
        anchors.fill: parent
        anchors.margins: 3 * IrisStyle.settingsDensity
        anchors.leftMargin: (root.flush ? -10 : 3) * IrisStyle.settingsDensity
        anchors.rightMargin: anchors.leftMargin
        radius: root.flush ? IrisStyle.radiusRow : IrisStyle.concentric(IrisStyle.radiusTile, plate.anchors.margins, IrisStyle.radiusRow)
        color: root.containsMouse ? IrisStyle.quietHover : "transparent"
        Behavior on color {
            enabled: !Recolour.moving && (IrisStyle.motionEnabled)
            ColorAnimation { duration: IrisStyle.duration(110) }
        }
    }
    // The link's glyph in its area's colour, without a tile under it, as the sidebar marks its areas: a column of
    // coloured squares is every settings app, and the colour alone already tells the links apart.
    MaterialSymbol {
        id: mark
        visible: !plateMark.visible
        anchors.left: parent.left
        anchors.leftMargin: (root.flush ? -3 : 14) * IrisStyle.settingsDensity
        anchors.verticalCenter: parent.verticalCenter
        width: Math.round(26 * IrisStyle.settingsDensity)
        horizontalAlignment: Text.AlignHCenter
        text: root.entry.icon ?? "chevron_right"
        iconSize: Math.round(19 * IrisStyle.settingsDensity)
        color: !root.tinted || IrisStyle.iconColour === "mono" ? IrisStyle.textSecondary : (root.entry.tint ?? IrisStyle.identity.gray)
    }
    // Original (v2.33): the link opens on its plated mark, as that Settings drew every row.
    IrisSquircle {
        id: plateMark
        visible: IrisStyle.settingsOriginal && root.tinted
        plain: IrisStyle.settingsPlainMarks
        anchors.centerIn: mark
        width: Math.round(26 * IrisStyle.settingsDensity)
        height: width
        tint: root.entry.tint ?? IrisStyle.identity.gray
        glyph: root.entry.icon ?? "chevron_right"
    }
    IrisText {
        id: label
        anchors.left: mark.right
        anchors.leftMargin: 12 * IrisStyle.settingsDensity
        anchors.right: value.visible ? value.left : chevron.left
        anchors.rightMargin: value.visible ? 8 * IrisStyle.settingsDensity : 0
        anchors.verticalCenter: parent.verticalCenter
        text: root.entry.label ?? ""
        font.pixelSize: IrisStyle.typeLabel
        elide: Text.ElideRight
    }
    IrisText {
        id: value
        visible: (root.entry.value ?? "").length > 0
        anchors.right: chevron.left
        anchors.rightMargin: 8 * IrisStyle.settingsDensity
        anchors.verticalCenter: parent.verticalCenter
        horizontalAlignment: Text.AlignRight
        text: root.entry.value ?? ""
        color: IrisStyle.muted
        font.pixelSize: IrisStyle.typeLabel
        elide: Text.ElideRight
    }
    MaterialSymbol {
        id: chevron
        anchors.right: parent.right
        anchors.rightMargin: (root.flush ? -5 : 12) * IrisStyle.settingsDensity
        anchors.verticalCenter: parent.verticalCenter
        text: "chevron_right"
        iconSize: Math.round(18 * IrisStyle.settingsDensity)
        color: IrisStyle.textTertiary
    }
    IrisHairline {
        anchors.left: label.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        visible: !root.last
    }
}
