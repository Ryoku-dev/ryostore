import QtQuick
import Quickshell
import Quickshell.Widgets
import inir.services
import inir.modules.iris.style

// Album's picture in Settings, made of the person's own wallpaper: the cover melting down into the page it gives, a name
// on it, the line that plays and one solid key.
Rectangle {
    id: root
    readonly property real u: height / 100
    readonly property string art: Wallpapers.stillUrlFor(String(Wallpapers.effectiveWallpaperPath ?? ""))
    ColorQuantizer { id: swatches; source: root.art; depth: 3; rescaleSize: 64 }
    readonly property var read: IrisTone.pageOf(swatches.colors, "")
    // Until the wallpaper is read: a dusk of its own.
    readonly property var page: root.read ?? [0.32, 0.07, -0.01, 0, 0, 1] // iris-literal: a drawn page
    readonly property var tone: IrisTone.ladder(root.page[0], root.page[1], root.page[2], root.page[0] >= 0.6 ? 1 : 0, root.page[3], root.page[4], root.page[5])
    color: root.tone.ground
    clip: true
    Image {
        width: parent.width
        height: 72 * root.u
        source: root.art
        sourceSize.width: 480
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
    }
    Rectangle {
        y: 22 * root.u
        width: parent.width
        height: 51 * root.u
        gradient: Gradient {
            GradientStop { position: 0; color: Qt.alpha(root.tone.ground, 0) }
            GradientStop { position: 0.55; color: Qt.alpha(root.tone.ground, 0.62) }
            GradientStop { position: 1; color: root.tone.ground }
        }
    }
    Text {
        x: 9 * root.u; y: 53 * root.u
        text: "Album"; color: root.tone.ink; font.family: IrisStyle.fontTitle; font.weight: Font.Bold; font.pixelSize: Math.round(13 * root.u)
    }
    Rectangle {
        x: 9 * root.u; y: 80 * root.u
        width: root.width - 64 * root.u; height: 2.4 * root.u; radius: height / 2
        color: root.tone.key
        Rectangle { width: parent.width * 0.4; height: parent.height; radius: height / 2; color: root.tone.ink }
    }
    Rectangle {
        anchors.right: parent.right; anchors.rightMargin: 9 * root.u
        y: 73 * root.u; width: 36 * root.u; height: 16 * root.u; radius: 4.5 * root.u
        color: root.tone.solid
        Rectangle { anchors.centerIn: parent; width: 14 * root.u; height: 2.6 * root.u; radius: height / 2; color: root.tone.solidInk }
    }
}
