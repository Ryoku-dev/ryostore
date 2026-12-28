import QtQuick
import QtQuick.Effects
import "../common"
import "../services"

// A stretch of bar between groups, where the sound lives: the themed wave,
// the Tacet wave or the ambient stardust, optionally over a dotted hairline.
Item {
    id: gap

    property real lineY: gap.height / 2
    property bool line: true
    // How much of the sound shows, 0..1; the hairline always stays.
    property real show: 1
    // Which end the clock is at: the bass, and every beat, start there.
    property string from: "left"

    readonly property bool roomy: gap.width > 72
    readonly property string mode: Settings.o.reaction

    // While a panel is open the bar steps back, like the game muting the
    // world under a menu.
    property real back: ShellState.openPanel !== "" ? 0.4 : 1
    opacity: gap.back

    Behavior on back {
        NumberAnimation {
            duration: Theme.t300
            easing.type: Easing.OutCubic
        }
    }

    Rule {
        visible: gap.line && gap.width > 12
        x: 0
        width: gap.width
        y: gap.lineY - 2
    }

    Item {
        anchors.fill: parent
        opacity: gap.show
        visible: gap.show > 0

        SoundWave {
            anchors.fill: parent
            visible: gap.roomy && gap.mode === "scene"
            sound: Sound
            from: gap.from
            cold: Scenery.cold
            tall: Settings.o.waveSize / 100
            // Off the middle: crystals and flames want room to grow, the threads
            // and the stars swing both ways.
            lineY: stands ? Math.min(gap.height - 8, gap.lineY + 9) : gap.lineY + 0.5
        }
        TacetWave {
            id: tacet
            anchors.fill: parent
            anchors.leftMargin: Theme.s4
            anchors.rightMargin: Theme.s4
            anchors.topMargin: 2
            anchors.bottomMargin: 2
            visible: gap.roomy && gap.mode === "wave"
            // On the bar's hairline.
            cy: gap.lineY + 0.5 - anchors.topMargin
            levels: tacet.visible ? Cava.levels : []
            playing: Media.playing
            sensitivity: Settings.o.sensitivity / 100
            debug: SunetCava.debug
            transform: Scale {
                origin.y: tacet.cy
                yScale: Settings.o.waveSize / 100
            }
            // Its glyphs are near white: a colour of your own is laid over.
            layer.enabled: Settings.o.waveColor !== "" && tacet.visible
            layer.effect: MultiEffect {
                colorization: 0.85
                colorizationColor: Qt.lighter(Settings.o.waveColor, 1.35)
            }
        }
        Ambience {
            anchors.fill: parent
            anchors.leftMargin: Theme.s2
            anchors.rightMargin: Theme.s2
            visible: gap.roomy && gap.mode !== "wave" && gap.mode !== "scene" && gap.mode !== "off"
            mode: gap.mode
            levels: visible ? Cava.levels : []
        }
    }
}
