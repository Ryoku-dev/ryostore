pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.modules.common
import inir.modules.shared.rest
import inir.modules.ansi.style

// The screen at rest: the time as tall as it goes, over the wallpaper in cells or a scene.
RestWindow {
    id: rest
    fadeIn: Tui.ms(400)
    fadeOut: Tui.ms(180)
    readonly property var player: (Config.options?.idle?.restMedia ?? true) ? MprisController.activePlayer : null
    readonly property string song: [MprisController.titleOf(rest.player), MprisController.artistOf(rest.player)].filter(part => part).join(" - ")
    readonly property string scene: String(Config.options?.ansi?.lock?.rest ?? "none")
    backdrop: Component {
        Rectangle {
            id: back
            property var screen: null
            color: "#000000"
            Loader {
                anchors.fill: parent
                opacity: Tui.scenes.includes(rest.scene) ? 0.5 : 0.3
                sourceComponent: Tui.scenes.includes(rest.scene) ? moving : still
            }
            Component { id: still; TPicture { source: back.screen ? rest.wallpaperOf(back.screen) : ""; kind: "letters"; answers: false } }
            Component { id: moving; TScene { scene: rest.scene; running: rest.shown; ground: "#000000" } }
        }
    }
    face: Component {
        Item {
            id: face
            TBig {
                id: figure
                anchors.centerIn: parent
                text: DateTime.timeDisplay
                size: figure.fit(face.width * 0.7, face.height * 0.4)
                tone: Tui.dark ? Tui.accent : Tui.inkOn("#000000")
            }
            // Written over whole cells of the picture, which leaves them black.
            component Under: Rectangle {
                id: under
                property alias words: text.say
                property alias label: text.label
                property alias ink: text.color
                property int row: 0
                x: Tui.snapW((face.width - width) / 2)
                y: Tui.snapH(figure.y + figure.height) + Tui.ch * under.row
                width: text.width + Tui.cw * 2
                height: Tui.ch
                color: "#000000"
                TText { id: text; x: Tui.cw; width: Math.min(implicitWidth, Tui.snapW(face.width * 0.7)) }
            }
            Under { row: 2; label: true; words: Translation.locale.toString(DateTime.clock.date, "dddd d MMMM"); ink: "#C8C8C8" }
            Under { row: 4; visible: rest.song.length > 0; words: "|> " + rest.song; ink: "#9A9A9A" }
        }
    }
}
