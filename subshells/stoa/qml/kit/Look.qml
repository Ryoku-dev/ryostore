pragma Singleton
import QtQuick
import shell.services as Ryoku

// Black, paper and one red. Surfaces follow the Settings palette; type, rules and marks are Stoa's own.
QtObject {
    id: root

    readonly property real s: Prefs.size
    // A chosen colour scheme is read directly: right after a preset is applied the resolved roles still carry the old tint.
    readonly property var own: Ryoku.Theme.namedScheme ?? null
    readonly property color base: own?.surface ?? Ryoku.Theme.surface
    readonly property bool dark: base.hslLightness < 0.5
    function px(n) { return Math.round(n * root.s) }

    readonly property color ground: dark && !own ? Qt.darker(base, 1.6) : base
    readonly property color paper: own?.onSurface ?? Ryoku.Theme.onSurface
    readonly property color ash: blend(ground, paper, 0.68)
    readonly property color dim: blend(ground, paper, dark ? 0.46 : 0.52)
    readonly property color line: blend(ground, paper, 0.30)
    readonly property color panel: blend(ground, paper, 0.075)
    // the two inks a photograph is printed in: stone stays light on either ground
    readonly property color stone: "#ECECE9"
    readonly property color shade: dark ? ground : "#161616"
    // and an app picture: white stays white on ink, and turns to pale grey on paper so it does not vanish
    readonly property color iconLight: dark ? paper : line
    readonly property color iconDark: dark ? line : paper
    // red is for what must not be missed: a warning, a recording, an unread message. The red poster borrows it.
    readonly property color red: "#C8102E"

    function blend(a, b, t) { return Qt.rgba(a.r + (b.r - a.r) * t, a.g + (b.g - a.g) * t, a.b + (b.b - a.b) * t, 1) }
    function alpha(c, a) { return Qt.rgba(c.r, c.g, c.b, a) }
    function art(name) { return Qt.resolvedUrl("../../data/art/" + name + ".webp") }

    readonly property FontLoader f0: FontLoader { source: "../../data/fonts/LeagueGothic.ttf" }
    readonly property FontLoader f1: FontLoader { source: "../../data/fonts/Archivo.ttf" }
    readonly property FontLoader f2: FontLoader { source: "../../data/fonts/Imbue-Display.ttf" }
    readonly property FontLoader f3: FontLoader { source: "../../data/fonts/ZenKakuGothicNew-Black-Stoa.ttf" }

    readonly property bool still: Prefs.motion === "still" || Ryoku.Perf.reduceMotion
    readonly property bool calm: still || Prefs.motion === "calm"
    function ms(n) { return root.still ? 0 : n }
    readonly property int snap: ms(110)
    readonly property int quick: ms(190)
    readonly property int swift: ms(320)
    readonly property var enter: [0.16, 1, 0.3, 1, 1, 1]
    readonly property var leave: [0.7, 0, 0.84, 0, 1, 1]

    // the hand-drawn marks and torn slices all step on the same slow beat, like frames drawn on paper
    property int beat: 0
    property var beating: []
    function boil(who, on) {
        const rest = root.beating.filter(w => w !== who);
        root.beating = on ? rest.concat([who]) : rest;
    }
    readonly property Timer drum: Timer { interval: 125; repeat: true; running: root.beating.length > 0 && !root.calm; onTriggered: root.beat++ }
}
