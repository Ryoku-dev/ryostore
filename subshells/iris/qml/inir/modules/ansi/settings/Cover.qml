import QtQuick
import inir.services
import inir.modules.ansi.style

// The wallpaper in the look's cells, dissolving into the page on the side of the words.
Item {
    id: root

    TPicture {
        anchors.fill: parent
        source: root.visible ? Wallpapers.effectiveWallpaperUrl : ""
        kind: Tui.pictures === "picture" ? "halves" : Tui.pictures
        grain: Tui.wallpaperGrain
        answers: false
    }
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0; color: Tui.bg }
            GradientStop { position: 0.3; color: Qt.alpha(Tui.bg, 0.94) }
            GradientStop { position: 0.75; color: Qt.alpha(Tui.bg, 0.25) }
            GradientStop { position: 1; color: Qt.alpha(Tui.bg, 0) }
        }
    }
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.12; color: Tui.bg }
            GradientStop { position: 0.4; color: Qt.alpha(Tui.bg, 0) }
            GradientStop { position: 0.6; color: Qt.alpha(Tui.bg, 0) }
            GradientStop { position: 1; color: Tui.bg }
        }
    }
}
