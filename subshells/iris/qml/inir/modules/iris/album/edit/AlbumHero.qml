import QtQuick
import inir.modules.iris.style
import inir.modules.iris.components

// The picture that opens a page of controls: the art the page takes its colour from, clear at the top and melting down
// into it, and a widget as it looks now standing on it, whole.
Item {
    id: root

    property var widget: null
    property string picture: ""
    // The page under it, painted on by the same melt (AlbumPage.tail).
    property real tail: 0
    readonly property real d: IrisStyle.density

    // The scale that seats the widget between the page's two corner keys, never larger than it is.
    readonly property real ww: Math.max(1, root.widget?.width ?? 1)
    readonly property real wh: Math.max(1, root.widget?.height ?? 1)
    readonly property real k: Math.min(1, (root.width - 120 * root.d) / root.ww, root.height * 0.6 / root.wh)

    IrisMelt {
        anchors.fill: parent
        art: IrisTone.art
        grain: 1
        // Under a widget it is that widget's air, not a second picture.
        least: root.widget ? 30 * root.d : 0
        most: 60 * root.d
        from: root.widget ? 0.12 : 0.34
        to: 0.9
        mute: IrisTone.light ? 0.2 : 0.28 // iris-literal: closer to its own colours than the page's wide melt
        wash: root.widget ? (IrisTone.light ? 0.34 : 0.16) : 0 // iris-literal: a widget's air is mostly the page
        side: 0.22
        tail: root.tail
    }
    IrisBodyShadow {
        visible: shot.visible
        anchors.fill: shot
        anchors.topMargin: Math.round(12 * root.d)
        radius: IrisStyle.radiusTile
        blur: Math.round(34 * root.d)
        spread: -Math.round(6 * root.d)
        color: IrisTone.shadow
    }
    IrisImage {
        id: shot
        visible: root.widget !== null && root.picture.length > 0 && shot.painted
        width: Math.round(root.ww * root.k)
        height: Math.round(root.wh * root.k)
        x: Math.round((root.width - width) / 2)
        y: Math.round(root.height * 0.47 - height / 2)
        source: root.picture
        fillMode: Image.PreserveAspectFit
        decodeWidth: root.ww
        decodeHeight: root.wh
    }
}
