import QtQuick
import inir.services
import inir.modules.common.widgets
import inir.modules.iris.style
import inir.modules.iris.components

// One widget in the gallery, as a track in a list: its glyph, its name and what it shows, in the same place and the same
// voice for all of them. One that is out on the desktop has its glyph filled in and the bars of what plays at the end;
// under the hand the end says what a click does.
AlbumPull {
    id: root

    required modelData
    // The one Enter takes from the search field.
    property bool marked: false
    // A hairline over it, but for the first of a column.
    property bool ruled: false
    // The hand or the keys are on it; `now`: at once.
    signal looked(bool now)
    readonly property bool hot: (root.containsMouse || root.activeFocus || root.marked) && !root.lifted

    picture: art
    activeFocusOnTab: true
    opacity: root.lifted ? 0.4 : 1
    onEntered: root.looked(false)
    onActiveFocusChanged: if (root.activeFocus) root.looked(true)
    Accessible.role: Accessible.Button
    Accessible.name: root.on ? Translation.tr("%1, on the desktop").arg(root.modelData.name) : Translation.tr("Add %1").arg(root.modelData.name)
    Accessible.description: root.modelData.about ?? ""
    Accessible.onPressAction: root.taken(true)
    Keys.onReturnPressed: root.taken(true)
    Keys.onSpacePressed: root.taken(true)
    Keys.onDeletePressed: root.putBack()

    Rectangle {
        anchors.fill: parent
        anchors.margins: Math.round(2 * root.d)
        radius: IrisStyle.radiusChip
        color: root.pressed ? IrisTone.key : IrisTone.card
        opacity: root.hot ? 1 : 0
        border.width: root.activeFocus || root.marked ? 2 : 0
        border.color: IrisTone.ink
        Behavior on opacity { NumberAnimation { duration: IrisStyle.duration(root.hot ? 60 : 200); easing.type: IrisStyle.feedbackEasing } }
    }
    Rectangle {
        x: words.x
        width: root.width - x - Math.round(8 * root.d)
        height: 1
        visible: root.ruled
        color: IrisTone.ink
        opacity: root.hot ? 0 : 0.1
    }

    Rectangle {
        id: art
        x: Math.round(8 * root.d)
        anchors.verticalCenter: parent.verticalCenter
        width: Math.round(Math.min(40 * root.d, root.height - 10 * root.d))
        height: width
        radius: Math.round(width * 0.22)
        color: root.on ? IrisTone.solid : IrisTone.key
        Behavior on color { enabled: !Recolour.moving; ColorAnimation { duration: IrisStyle.duration(220); easing.type: IrisStyle.feedbackEasing } }
        MaterialSymbol {
            anchors.centerIn: parent
            text: root.modelData.glyph || "widgets"
            fill: 1
            iconSize: Math.round(art.width * 0.56)
            color: root.on ? IrisTone.solidInk : IrisTone.ink
        }
    }
    Column {
        id: words
        x: art.x + art.width + Math.round(12 * root.d)
        width: root.width - x - Math.round(44 * root.d)
        anchors.verticalCenter: parent.verticalCenter
        spacing: Math.round(2 * root.d)
        IrisText {
            width: parent.width
            text: root.modelData.name
            elide: Text.ElideRight
            color: IrisTone.ink
            font.pixelSize: IrisStyle.typeBody
            font.weight: IrisStyle.weight(Font.DemiBold)
        }
        IrisText {
            width: parent.width
            text: root.modelData.about || root.modelData.categoryName
            elide: Text.ElideRight
            color: IrisTone.ink2
            font.pixelSize: IrisStyle.typeMeta
        }
    }

    Item {
        id: end
        anchors.right: parent.right
        anchors.rightMargin: Math.round(6 * root.d)
        anchors.verticalCenter: parent.verticalCenter
        width: Math.round(32 * root.d)
        height: width
        AlbumBars {
            anchors.centerIn: parent
            opacity: root.on && !root.hot ? 1 : 0
            visible: opacity > 0.01
            Behavior on opacity { NumberAnimation { duration: IrisStyle.duration(120); easing.type: IrisStyle.feedbackEasing } }
        }
        Rectangle {
            anchors.fill: parent
            radius: width / 2
            color: takeOff.containsMouse ? IrisStyle.danger : "transparent"
            Behavior on color { enabled: !Recolour.moving; ColorAnimation { duration: IrisStyle.duration(110); easing.type: IrisStyle.feedbackEasing } }
        }
        MaterialSymbol {
            anchors.centerIn: parent
            text: root.on ? "remove" : "add"
            iconSize: Math.round(21 * root.d)
            font.weight: IrisStyle.weight(Font.DemiBold)
            color: takeOff.containsMouse ? IrisStyle.inkOnDanger : IrisTone.ink
            opacity: root.hot ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: IrisStyle.duration(120); easing.type: IrisStyle.feedbackEasing } }
        }
        MouseArea {
            id: takeOff
            anchors.fill: parent
            enabled: root.on
            hoverEnabled: enabled
            cursorShape: Qt.PointingHandCursor
            Accessible.role: Accessible.Button
            Accessible.name: Translation.tr("Remove %1").arg(root.modelData.name)
            onClicked: root.putBack()
        }
    }
}
