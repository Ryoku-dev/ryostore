import QtQuick
import Quickshell.Widgets
import inir.modules.iris.style
import inir.modules.iris.components

// The picture a small page opens on, cut to the page's own corners and gone where its words begin.
ClippingRectangle {
    id: root
    property real tall: Math.round(150 * IrisStyle.density)
    property real corner: IrisStyle.radiusPlate
    anchors { left: parent?.left; right: parent?.right; top: parent?.top }
    height: Math.min(root.tall, parent?.height ?? root.tall)
    color: "transparent"
    topLeftRadius: root.corner
    topRightRadius: root.corner
    IrisMelt {
        anchors.fill: parent
        art: IrisTone.wallpaper
        ground: IrisStyle.surface
        from: 0
        to: 0.96
        least: Math.round(10 * IrisStyle.density)
        wash: IrisTone.light ? 0.4 : 0.3 // iris-literal: the page over its picture
    }
}
