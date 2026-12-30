pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Ryoku.Ui.Singletons
import shell.services as Ryoku
import shell.modules.desktop.Singletons as Desk

// What the parts share while they run together.
QtObject {
    id: root
    property bool selecting: false            // the agent screen is open
    property string selectOn: ""              // on which output
    property bool newcomer: false             // the agent screen opened by itself, on the first visit
    property string popout: ""                // the bar's open popout
    property string popoutOn: ""
    property var stages: ({})                 // output -> width the stage keeps free, for parts that centre on the windows
    property var bars: ({})                   // output -> Eridu's own bar is there
    signal cue(string clip)                   // ask the agent on stage to do something

    function openSelect(mon, first) { root.newcomer = !!first; root.selectOn = mon || Wm.focusedOutput; root.selecting = true }
    function stageWidth(name) { return root.stages[name] || 0 }
    function setStage(name, w) { const n = Object.assign({}, root.stages); n[name] = w; root.stages = n }
    function barOn(name) { return !!root.bars[name] }
    function setBar(name, on) { const n = Object.assign({}, root.bars); n[name] = on; root.bars = n }
    function screenFor(mon) {
        const want = mon || Wm.focusedOutput;
        return Quickshell.screens.find(s => s.name === want) || Quickshell.screens[0] || null;
    }
    function spacesOn(name) {
        const all = Wm.workspaces.filter(w => !w.special);
        const mine = all.filter(w => w.output === name);
        return (mine.length ? mine : all).slice().sort((a, b) => (a.index ?? 0) - (b.index ?? 0));
    }

    // Eridu's own wallpaper and colours. Setting a wallpaper makes Ryoku follow its colours, so the scheme goes last.
    function wear() { root.dress.running = true }
    readonly property Process dress: Process {
        command: ["sh", "-c", 'd="${XDG_DATA_HOME:-$HOME/.local/share}/ryoku/eridu"; mkdir -p "$d" && cp -f "$1" "$d/new-eridu.webp" && ryogami wallpaper set --screen "*" "$d/new-eridu.webp"', "sh",
            decodeURIComponent(Qt.resolvedUrl("../../data/wallpapers/new-eridu.webp").toString().replace("file://", ""))]
        onExited: late.restart()
    }
    readonly property Timer late: Timer { interval: 900; onTriggered: ShellSettings.patch("theme.theme", "eridu-volt") }

    // Eridu's desktop widgets in two columns at the right edge, scaled to the screen. Ryoku's step aside and come back.
    readonly property var plates: [["eriduClock", 0, 0], ["eriduDisc", 0, 252], ["eriduWeather", 0, 462], ["eriduAgent", 504, 0], ["eriduSchedule", 504, 490]]
    readonly property bool furnished: root.plates.some(p => Desk.Config.get(p[0] + "Enabled", ""))
    function furnish(on, screen) {
        const v = {};
        if (on) {
            const own = ["clock", "calendar", "music", "aio", "stats", "weather", "dayprogress"].filter(w => Desk.Config.get(w + "Enabled", ""));
            Prefs.set("aside", own);
            own.forEach(w => v[w + "Enabled"] = false);
            const k = Math.min(1, (screen.width - root.stageWidth(screen.name) - 72) / (864 * Look.s), (screen.height - 170) / (840 * Look.s)), u = k * Look.s;
            root.plates.forEach(p => {
                v[p[0] + "Enabled"] = true; v[p[0] + "Anchor"] = "free"; v[p[0] + "Scale"] = Math.round(k * 100) / 100;
                v[p[0] + "X"] = Math.round(screen.width - 36 - (864 - p[1]) * u); v[p[0] + "Y"] = Math.round(Look.px(54) + 32 + p[2] * u);
            });
        } else {
            root.plates.forEach(p => v[p[0] + "Enabled"] = false);
            Array.from(Prefs.aside).forEach(w => v[w + "Enabled"] = true);
        }
        Desk.Config.setManyFor("", v);
    }
}
