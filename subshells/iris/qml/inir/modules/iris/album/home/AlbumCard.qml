import QtQuick
import Quickshell.Widgets
import inir.modules.common.widgets
import inir.modules.iris.style
import inir.modules.iris.components
import inir.modules.iris.album.kit

// One thing on a shelf: its picture, its name, and a word about it. Under the hand the picture comes a little closer and
// shows the one other thing that can be done with it.
Item {
    id: root

    property var entry: null
    property real pictureHeight: Math.round(150 * IrisStyle.density)
    property bool current: false
    readonly property real d: IrisStyle.density
    readonly property bool hot: hand.containsMouse || extra.containsMouse || root.current
    signal taken()

    height: root.pictureHeight + Math.round(48 * root.d)
    Accessible.role: Accessible.Button
    Accessible.name: root.entry?.name ?? ""
    Accessible.description: root.entry?.detail ?? ""
    Accessible.onPressAction: root.taken()

    ClippingRectangle {
        id: plate
        width: root.width
        height: root.pictureHeight
        radius: IrisStyle.radiusTile
        color: IrisTone.veil
        transform: Scale {
            id: near
            property real to: hand.pressed ? 0.98 : root.hot ? 1.025 : 1
            origin.x: plate.width / 2
            origin.y: plate.height / 2
            xScale: to
            yScale: to
            Behavior on to { enabled: IrisStyle.motionEnabled; NumberAnimation { duration: IrisStyle.duration(260); easing.type: Easing.OutCubic } }
        }
        MaterialSymbol {
            anchors.centerIn: parent
            visible: !(root.entry?.icon) && !shot.painted && !(thumb.item?.status === Image.Ready)
            text: root.entry?.glyph ?? "image"
            fill: 1
            iconSize: Math.round(44 * root.d)
            color: IrisTone.ink3
        }
        SmartAppIcon {
            anchors.centerIn: parent
            visible: !!root.entry?.icon && !shot.painted
            icon: root.entry?.icon ?? ""
            iconSize: Math.round(56 * root.d)
        }
        IrisImage {
            id: shot
            anchors.fill: parent
            source: root.entry?.picture ?? ""
        }
        Loader {
            id: thumb
            anchors.fill: parent
            active: !!root.entry?.file
            sourceComponent: ThumbnailImage {
                sourcePath: root.entry?.file ?? ""
                thumbnailSizeName: "x-large"
                cleanVideoStill: true
                fillMode: Image.PreserveAspectCrop
                sourceSize.width: 512
                sourceSize.height: 512
                mipmap: true
            }
        }
    }
    Rectangle {
        anchors.fill: plate
        anchors.margins: -Math.round(4 * root.d)
        visible: root.current
        radius: plate.radius + Math.round(4 * root.d)
        color: "transparent"
        border.width: 2
        border.color: IrisTone.ink
    }
    MouseArea {
        id: hand
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton
        cursorShape: Qt.PointingHandCursor
        onClicked: mouse => { if (mouse.button === Qt.MiddleButton) root.entry?.drop?.(); else root.taken() }
    }
    Rectangle {
        x: plate.width - width - Math.round(8 * root.d)
        y: Math.round(8 * root.d)
        width: Math.round(28 * root.d)
        height: width
        radius: width / 2
        color: extra.containsMouse ? IrisTone.solid : IrisTone.glass
        opacity: root.hot && root.entry?.drop ? 1 : 0
        visible: opacity > 0.01
        Behavior on opacity { NumberAnimation { duration: IrisStyle.duration(140); easing.type: IrisStyle.feedbackEasing } }
        MaterialSymbol {
            anchors.centerIn: parent
            text: root.entry?.dropGlyph ?? "close"
            iconSize: Math.round(17 * root.d)
            color: extra.containsMouse ? IrisTone.solidInk : IrisTone.ink
        }
        MouseArea {
            id: extra
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            Accessible.role: Accessible.Button
            Accessible.name: root.entry?.dropName ?? ""
            onClicked: root.entry?.drop?.()
        }
    }
    Column {
        y: root.pictureHeight + Math.round(10 * root.d)
        width: root.width
        spacing: Math.round(2 * root.d)
        Row {
            width: parent.width
            spacing: Math.round(8 * root.d)
            SmartAppIcon {
                id: mark
                anchors.verticalCenter: parent.verticalCenter
                visible: !!root.entry?.icon && shot.painted
                icon: root.entry?.icon ?? ""
                iconSize: Math.round(18 * root.d)
            }
            IrisText {
                width: parent.width - (mark.visible ? mark.width + parent.spacing : 0) - (bars.visible ? bars.width + parent.spacing : 0)
                text: root.entry?.name ?? ""
                elide: Text.ElideRight
                color: IrisTone.ink
                font.pixelSize: IrisStyle.typeBody
                font.weight: IrisStyle.weight(Font.DemiBold)
            }
            AlbumMusic {
                id: bars
                visible: root.entry?.on ?? false
                anchors.verticalCenter: parent.verticalCenter
                ink: IrisTone.spark
                playing: visible
            }
        }
        IrisText {
            width: parent.width
            text: root.entry?.detail ?? ""
            elide: Text.ElideRight
            color: IrisTone.ink2
            font.pixelSize: IrisStyle.typeMeta
        }
    }
}
