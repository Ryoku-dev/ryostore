import QtQuick
import inir.services
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.iris.style
import inir.modules.iris.components
import inir.modules.iris.album.kit

// What every page of the Island is made of: Now Playing, its cover's own colours moving into each other; any other page
// opens with the wallpaper melting into Album's ground, whole on the desktop's page and blurred on the rest. One turns into
// the other in place.
Item {
    id: root
    property var island: null
    readonly property bool sung: root.island?.effectivePage === "media" && MediaArtwork.displaySource.length > 0
        && (Config.options?.iris?.player?.artworkBackground ?? true)
    Rectangle { anchors.fill: parent; visible: !IrisTone.glassy; color: IrisTone.ground }
    // Glass is one pane through the bar and its page, so what is on the page comes in past the bar and nothing is painted over it.
    readonly property real bar: root.island?.barAcross ?? -1
    readonly property bool leads: IrisTone.glassy && root.bar >= 0
    readonly property bool upright: root.island?.vertical ?? false
    readonly property int hem: root.upright ? (String(root.island?.edge ?? "left") === "right" ? 3 : 2) : String(root.island?.edge ?? "top") === "bottom" ? 1 : 0
    function past(px: real, across: real): real { return (root.bar + px * IrisStyle.density) / Math.max(1, across) }
    component Cover: IrisMelt {
        property bool on: false
        width: parent.width
        open: IrisTone.glassy
        hem: root.hem
        // A picture that hangs from the top never reaches a bar at the foot.
        bar: root.leads && root.hem !== 1 ? root.past(0, root.upright ? width : height) : 0
        lead: root.leads && root.hem !== 1 ? root.past(44, root.upright ? width : height) : 0
        art: opacity > 0 ? IrisTone.wallpaper : ""
        opacity: on ? 1 : 0
        Behavior on opacity { enabled: root.island?.visualExpanded ?? false; NumberAnimation { duration: IrisStyle.duration(360); easing.type: Easing.InOutQuad } }
    }
    readonly property bool desk: root.island?.effectivePage === "desktop" && String(root.island?.options?.desktopBanner ?? "wallpaper") === "wallpaper"
    readonly property real over: Math.max(0, root.island?.barAcross ?? 0)
    Cover {
        on: root.desk
        height: Math.min(parent.height, root.over + Math.round(230 * IrisStyle.density))
        from: 0.24
        to: 1
        wash: IrisTone.light ? 0.58 : IrisTone.glassy ? 0.52 : 0.24 // iris-literal: the page over its picture
    }
    Cover {
        on: !root.desk && !root.sung
        height: Math.min(parent.height, root.over + Math.round(190 * IrisStyle.density))
        from: 0
        to: 1
        least: 48 * IrisStyle.density
        wash: IrisTone.light ? 0.76 : IrisTone.glassy ? 0.66 : 0.46 // iris-literal: the page over its picture
        grain: 0.25
    }
    // Over the pictures: they end in the plain page, and light under them would stop at their edge.
    AlbumGlow { anchors.fill: parent; strength: IrisTone.light ? 0.24 : 0.5 }
    AlbumMesh {
        id: song
        anchors.fill: parent
        open: IrisTone.glassy
        hem: root.hem
        bar: root.leads ? root.past(0, root.upright ? width : height) : 0
        lead: root.leads ? root.past(128, root.upright ? width : height) : 0
        opacity: root.sung ? 1 : 0
        Behavior on opacity { enabled: root.island?.visualExpanded ?? false; NumberAnimation { duration: IrisStyle.duration(360); easing.type: Easing.InOutQuad } }
        source: MediaArtwork.displaySource
        moving: (root.island?.playing ?? false) && (root.island?.visualExpanded ?? false)
    }
    // Out of a bar, the page starts in the bar's own colour and its light comes slowly below: no seam where one body
    // leaves the other. `barAcross` is how much of the page the bar lies over; -1, and the page is a body of its own.
    Rectangle {
        id: seam
        readonly property real bar: root.island?.barAcross ?? -1
        readonly property string edge: String(root.island?.edge ?? "top")
        readonly property bool upright: root.island?.vertical ?? false
        readonly property real depth: Math.round(seam.bar + (root.sung ? 128 : 44) * IrisStyle.density)
        function past(share: real): real { return (seam.bar + (seam.depth - seam.bar) * share) / seam.depth }
        visible: bar >= 0 && !IrisTone.glassy
        width: upright ? seam.depth : parent.width
        height: upright ? parent.height : seam.depth
        x: edge === "right" ? parent.width - width : 0
        y: edge === "bottom" ? parent.height - height : 0
        rotation: edge === "right" || edge === "bottom" ? 180 : 0
        gradient: Gradient {
            orientation: seam.upright ? Gradient.Horizontal : Gradient.Vertical
            GradientStop { position: 0; color: IrisTone.ground }
            GradientStop { position: seam.past(0); color: IrisTone.ground }
            GradientStop { position: seam.past(0.25); color: Qt.alpha(IrisTone.ground, 0.84) } // iris-literal: a smooth step, sampled
            GradientStop { position: seam.past(0.5); color: Qt.alpha(IrisTone.ground, 0.5) } // iris-literal: a smooth step, sampled
            GradientStop { position: seam.past(0.75); color: Qt.alpha(IrisTone.ground, 0.16) } // iris-literal: a smooth step, sampled
            GradientStop { position: 1; color: Qt.alpha(IrisTone.ground, 0) }
        }
    }
}
