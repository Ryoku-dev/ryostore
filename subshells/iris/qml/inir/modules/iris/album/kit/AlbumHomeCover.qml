import QtQuick
import inir.services
import QtQuick.Effects
import Quickshell.Widgets
import inir.modules.iris.style

// The way Home, wherever one stands (the Dock, the bar): the desktop's own colours out of focus, taken down by night and
// up by day, and the glyph on them in `ink`. What is on the picture is never read behind the glyph.
Item {
    id: root
    property bool lit: false
    readonly property color ink: IrisTone.light ? IrisTone.ink : "white" // iris-literal: over a picture taken down
    readonly property real corner: Math.round(root.width * 0.27) // iris-literal: an app icon's corner
    ClippingRectangle {
        anchors.fill: parent
        radius: root.corner
        color: IrisTone.voice
        Image {
            id: desk
            anchors.fill: parent
            // Past the edge, so the blur never thins toward it.
            anchors.margins: -Math.round(root.width * 0.2)
            visible: false
            source: root.width > 1 ? IrisTone.wallpaper : ""
            sourceSize.height: 64
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            retainWhileLoading: true
        }
        MultiEffect {
            anchors.fill: desk
            visible: desk.status === Image.Ready
            source: desk
            blurEnabled: true
            blur: 1
            blurMax: 24
            saturation: 0.25
        }
        Rectangle {
            anchors.fill: parent
            color: IrisTone.light ? Qt.alpha("white", root.lit ? 0.42 : 0.54) : Qt.alpha("black", root.lit ? 0.26 : 0.42) // iris-literal: a veil the glyph reads on
            Behavior on color { enabled: !Recolour.moving; ColorAnimation { duration: IrisStyle.duration(140); easing.type: IrisStyle.feedbackEasing } }
        }
    }
}
