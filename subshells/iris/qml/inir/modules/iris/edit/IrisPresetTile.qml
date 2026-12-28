pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.modules.common
import inir.modules.iris.style
import inir.modules.iris.components

// One Character preset as a miniature of what it makes a surface: corners, fill and figure contrast.
MouseArea {
    id: tile
    readonly property real d: IrisStyle.density
    required property string name
    readonly property var values: IrisStyle.presets[tile.name] ?? IrisStyle.presets.iris
    readonly property bool selected: IrisStyle.presetName === tile.name
    implicitHeight: Math.round(62 * tile.d)
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    Accessible.role: Accessible.RadioButton
    Accessible.name: tile.name
    Accessible.checked: tile.selected
    onClicked: Config.setNestedValue("iris.appearance.preset", tile.name)
    // The chosen preset stands on the selection fill, miniature and name together; never a ring (his 10-30).
    Rectangle {
        anchors.fill: parent
        anchors.margins: -Math.round(4 * tile.d)
        radius: miniature.radius + Math.round(4 * tile.d)
        color: tile.selected ? IrisStyle.selectionFill : tile.containsMouse ? IrisStyle.fillHover : "transparent"
        Behavior on color { enabled: !Recolour.moving; ColorAnimation { duration: IrisStyle.duration(110); easing.type: IrisStyle.feedbackEasing } }
    }
    Rectangle {
        id: miniature
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        height: Math.round(40 * tile.d)
        radius: Math.round(12 * tile.values.shape * tile.d)
        color: IrisStyle.surfaceOpaque
        Column {
            anchors.fill: parent
            anchors.margins: Math.round(8 * tile.d)
            spacing: Math.round(4 * tile.d)
            Rectangle {
                width: parent.width
                height: Math.round(13 * tile.d)
                radius: Math.round(6 * tile.values.shape * tile.d)
                color: Qt.alpha(IrisStyle.text, Math.min(0.5, 0.12 * tile.values.fill))
            }
            Row {
                spacing: Math.round(4 * tile.d)
                Rectangle { width: Math.round(16 * tile.d); height: Math.round(8 * tile.d); radius: height / 2; color: IrisStyle.accent }
                Rectangle { width: Math.round(22 * tile.d); height: Math.round(8 * tile.d); radius: height / 2; color: Qt.alpha(IrisStyle.text, tile.values.textTertiary) }
            }
        }
    }
    IrisText {
        anchors.top: miniature.bottom
        anchors.topMargin: Math.round(4 * tile.d)
        anchors.horizontalCenter: parent.horizontalCenter
        text: Translation.tr(tile.name.charAt(0).toUpperCase() + tile.name.slice(1))
        color: tile.selected ? IrisStyle.text : IrisStyle.subtext
        font.pixelSize: IrisStyle.typeFootnote
        font.weight: tile.selected ? IrisStyle.weight(Font.DemiBold) : IrisStyle.weight(Font.Normal)
    }
}
