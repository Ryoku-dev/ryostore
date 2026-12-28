import QtQuick
import inir.modules.common.widgets
import inir.modules.iris.style
import inir.modules.iris.components
import inir.modules.iris.album.kit

// One thing on a shelf of rows: what it is, its name, and a word about it, all alike.
Item {
    id: root

    property var entry: null
    property bool current: false
    property bool ruled: false
    readonly property real d: IrisStyle.density
    readonly property bool hot: hand.containsMouse || root.current
    signal taken()

    Accessible.role: Accessible.Button
    Accessible.name: root.entry?.name ?? ""
    Accessible.description: root.entry?.detail ?? ""
    Accessible.onPressAction: root.taken()

    Rectangle {
        anchors.fill: parent
        anchors.margins: Math.round(2 * root.d)
        radius: IrisStyle.radiusChip
        color: hand.pressed ? IrisTone.veilHover : IrisTone.veil
        border.width: root.current ? 2 : 0
        border.color: IrisTone.ink
        opacity: root.hot ? 1 : 0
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
    Item {
        id: art
        x: Math.round(8 * root.d)
        anchors.verticalCenter: parent.verticalCenter
        width: Math.round(40 * root.d)
        height: width
        Rectangle {
            anchors.fill: parent
            visible: !root.entry?.icon
            radius: Math.round(width * 0.22)
            color: root.entry?.on ? IrisTone.solid : root.hot ? IrisTone.veilHover : IrisTone.veil
            MaterialSymbol {
                anchors.centerIn: parent
                text: root.entry?.glyph ?? ""
                fill: 1
                iconSize: Math.round(22 * root.d)
                color: root.entry?.on ? IrisTone.solidInk : IrisTone.ink
            }
        }
        SmartAppIcon {
            anchors.centerIn: parent
            visible: !!root.entry?.icon
            icon: root.entry?.icon ?? ""
            iconSize: Math.round(38 * root.d)
        }
    }
    Column {
        id: words
        x: art.x + art.width + Math.round(12 * root.d)
        width: root.width - x - Math.round(16 * root.d) - (bars.visible ? bars.width + Math.round(8 * root.d) : 0)
        anchors.verticalCenter: parent.verticalCenter
        spacing: Math.round(2 * root.d)
        IrisText {
            width: parent.width
            text: root.entry?.name ?? ""
            elide: Text.ElideRight
            color: IrisTone.ink
            font.pixelSize: IrisStyle.typeBody
            font.weight: IrisStyle.weight(Font.DemiBold)
        }
        IrisText {
            width: parent.width
            visible: text.length > 0
            text: root.entry?.detail ?? ""
            elide: Text.ElideRight
            color: IrisTone.ink2
            font.pixelSize: IrisStyle.typeMeta
        }
    }
    AlbumMusic {
        id: bars
        visible: (root.entry?.on ?? false) && !!root.entry?.icon
        anchors.right: parent.right
        anchors.rightMargin: Math.round(16 * root.d)
        anchors.verticalCenter: parent.verticalCenter
        ink: IrisTone.spark
        playing: visible
    }
    MouseArea {
        id: hand
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.taken()
    }
}
