import QtQuick
import inir.modules.iris.style
import inir.modules.iris.components
import inir.modules.iris.album.kit

// An app on Home, as a phone shows it: its icon and its name, with a dot under it while it runs. The icon comes to the hand.
Item {
    id: root

    property var entry: null
    property bool current: false
    readonly property real d: IrisStyle.density
    readonly property bool hot: hand.containsMouse || root.current
    signal taken()

    Accessible.role: Accessible.Button
    Accessible.name: root.entry?.name ?? ""
    Accessible.onPressAction: root.taken()

    Rectangle {
        anchors.fill: parent
        radius: IrisStyle.radiusTile
        color: IrisTone.veil
        opacity: root.current ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: IrisStyle.duration(140); easing.type: IrisStyle.feedbackEasing } }
    }
    AlbumAppIcon {
        id: icon
        anchors.horizontalCenter: parent.horizontalCenter
        y: Math.round(10 * root.d)
        icon: root.entry?.icon ?? ""
        name: root.entry?.name ?? ""
        size: Math.round(52 * root.d)
        scale: hand.pressed ? 0.92 : root.hot ? 1.06 : 1
        Behavior on scale { enabled: IrisStyle.motionEnabled; NumberAnimation { duration: IrisStyle.duration(240); easing.type: Easing.OutCubic } }
    }
    IrisText {
        x: Math.round(6 * root.d)
        width: parent.width - 2 * x
        y: icon.y + icon.height + Math.round(6 * root.d)
        horizontalAlignment: Text.AlignHCenter
        text: root.entry?.name ?? ""
        elide: Text.ElideRight
        color: root.hot ? IrisTone.ink : IrisTone.ink2
        font.pixelSize: IrisStyle.typeMeta
        font.weight: IrisStyle.weight(Font.Medium)
    }
    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: Math.round(4 * root.d)
        visible: root.entry?.on ?? false
        width: Math.round(4 * root.d)
        height: width
        radius: width / 2
        color: IrisTone.spark
    }
    MouseArea {
        id: hand
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.taken()
    }
}
