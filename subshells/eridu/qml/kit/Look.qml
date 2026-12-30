pragma Singleton
import QtQuick
import shell.services as Ryoku

// Colours follow the Settings palette (the Eridu scheme paints it black and volt); type and shapes are Eridu's own.
QtObject {
    id: root

    readonly property real s: Prefs.size
    readonly property bool dark: Ryoku.Theme.dark
    function px(n) { return Math.round(n * root.s) }

    // ---- surfaces, back to front
    readonly property color void_: dark ? Qt.darker(Ryoku.Theme.surface, 2.2) : Ryoku.Theme.surface
    readonly property color ink: Ryoku.Theme.surface
    readonly property color panel: blend(ink, paper, dark ? 0.045 : 0.05)
    readonly property color shell: blend(ink, paper, dark ? 0.10 : 0.10)
    readonly property color rim: blend(ink, paper, dark ? 0.155 : 0.20)
    readonly property color rimHi: blend(ink, paper, dark ? 0.32 : 0.38)
    readonly property color hair: dark ? "#000000" : blend(ink, paper, 0.55)

    // ---- words
    readonly property color paper: Ryoku.Theme.onSurface
    readonly property color steel: blend(ink, paper, 0.66)
    readonly property color mute: blend(ink, paper, 0.40)

    // ---- the one accent: "you are here" or "do this". It breathes while something asks for it with beat().
    // The Settings primary, pushed to full strength; a grey palette has none to push, so it gets the game's own volt.
    readonly property color voltA: Ryoku.Theme.primary.hsvSaturation < 0.25 ? "#F0E608" : Qt.hsva(Ryoku.Theme.primary.hsvHue, Math.max(0.93, Ryoku.Theme.primary.hsvSaturation), Math.max(0.94, Ryoku.Theme.primary.hsvValue), 1)
    readonly property color voltB: Qt.hsva((voltA.hsvHue + 0.055) % 1, voltA.hsvSaturation, voltA.hsvValue * 0.87, 1)
    readonly property color volt: pulse <= 0 ? voltA : blend(voltA, voltB, pulse)
    readonly property color onVolt: readable(voltA)
    readonly property color danger: "#C4200F"
    readonly property color ok: "#2BBF22"
    readonly property color amber: "#F5B306"
    readonly property color orange: "#F2872B"
    readonly property var elements: ({ fire: "#F85812", electric: "#11A4FD", ice: "#19D3DC", physical: "#F8CD01", ether: "#A44EBE" })

    function blend(a, b, t) { return Qt.rgba(a.r + (b.r - a.r) * t, a.g + (b.g - a.g) * t, a.b + (b.b - a.b) * t, 1) }
    function alpha(c, a) { return Qt.rgba(c.r, c.g, c.b, a) }
    function readable(c) { return c.r * 0.299 + c.g * 0.587 + c.b * 0.114 > 0.58 ? "#0A0A0A" : "#FFFFFF" }

    // ---- type
    readonly property FontLoader f0: FontLoader { source: "../../data/fonts/Poppins-Medium.ttf" }
    readonly property FontLoader f1: FontLoader { source: "../../data/fonts/Poppins-SemiBold.ttf" }
    readonly property FontLoader f2: FontLoader { source: "../../data/fonts/Poppins-Bold.ttf" }
    readonly property FontLoader f3: FontLoader { source: "../../data/fonts/Poppins-ExtraBold.ttf" }
    readonly property FontLoader f4: FontLoader { source: "../../data/fonts/Poppins-ExtraBoldItalic.ttf" }
    readonly property FontLoader f5: FontLoader { source: "../../data/fonts/BarlowCondensed-ExtraBold.ttf" }
    readonly property FontLoader f6: FontLoader { source: "../../data/fonts/BarlowCondensed-BlackItalic.ttf" }
    readonly property FontLoader f7: FontLoader { source: "../../data/fonts/Anton-Regular.ttf" }
    readonly property FontLoader f8: FontLoader { source: "../../data/fonts/ShareTechMono-Regular.ttf" }

    // ---- motion: chrome snaps, the agent performs
    readonly property bool still: Prefs.motion === "still" || Ryoku.Perf.reduceMotion
    readonly property bool calm: still || Prefs.motion === "calm"
    function ms(n) { return root.still ? 0 : n }
    readonly property int snap: ms(110)
    readonly property int quick: ms(170)
    readonly property int swift: ms(240)
    readonly property var enter: [0.16, 1, 0.3, 1, 1, 1]
    readonly property var leave: [0.7, 0, 0.84, 0, 1, 1]

    property real pulse: 0
    property var beating: []
    function beat(who, on) {
        const rest = root.beating.filter(w => w !== who);
        root.beating = on ? rest.concat([who]) : rest;
    }
    readonly property SequentialAnimation heart: SequentialAnimation {
        running: root.beating.length > 0 && !root.calm
        loops: Animation.Infinite
        onRunningChanged: if (!running) root.pulse = 0
        NumberAnimation { target: root; property: "pulse"; from: 0; to: 1; duration: 520; easing.type: Easing.InOutSine }
        NumberAnimation { target: root; property: "pulse"; from: 1; to: 0; duration: 520; easing.type: Easing.InOutSine }
    }
}
