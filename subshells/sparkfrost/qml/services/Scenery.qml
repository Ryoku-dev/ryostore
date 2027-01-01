pragma Singleton
import QtQuick
import Quickshell
import "../common"

// What the bar shows between its groups (Settings → Bar, `barScene`): the
// "land"scape, the "sound", "both", or "auto", the sound while something
// plays and the landscape in the quiet. One value for every bar, so two
// screens turn together.
Singleton {
    id: root

    readonly property string mode: ["land", "sound", "both"].includes(Settings.o.barScene) ? Settings.o.barScene : "auto"
    // The four things the bar can do with a song (Settings → Bar → Middle):
    // "stars", "waves", "ice", or leave it to the "land"scape.
    readonly property string choice: {
        const r = Settings.o.reaction;
        if (root.mode === "land" || r === "off")
            return "land";
        if (r === "wave")
            return "waves";
        if (r === "scene")
            return Settings.o.waveTheme === "ice" ? "ice" : "waves";
        return "stars";
    }
    // With ice chosen, in either edition, that is an aurora over the landscape's own sea
    // (BarEnds.qml): nothing has to go for it.
    readonly property bool overSea: Settings.o.barIce && Settings.o.barEnds > 0 && Settings.o.barIceSheet
    readonly property bool aurora: root.choice === "ice" && root.overSea
    readonly property string look: Settings.o.reaction === "wave" ? "tacet" : Settings.o.waveTheme
    function choose(what) {
        if (what === "land") {
            Settings.o.barScene = "land";
            return;
        }
        // What was picked is there at once, music or not; the landscape for
        // the quiet hours is one row down.
        if (what === "ice" && root.overSea) {
            if (root.mode === "land")
                Settings.o.barScene = "auto";
        } else if (root.mode === "land" || root.mode === "auto")
            Settings.o.barScene = "sound";
        if (what === root.choice)
            return;
        if (what === "ice")
            root.take("scene", "ice");
        else if (what === "waves")
            root.take("wave", Settings.o.waveTheme);
        else
            root.take(Settings.o.starMode, Settings.o.waveTheme);
    }
    function chooseWave(kind) {
        root.take(kind === "tacet" ? "wave" : "scene", kind === "tacet" ? Settings.o.waveTheme : kind);
    }
    function chooseStars(mode) {
        Settings.o.starMode = mode;
        root.take(mode, Settings.o.waveTheme);
    }
    function take(reaction, theme) {
        Settings.o.waveTheme = theme;
        Settings.o.reaction = reaction;
        if (root.mode === "land")
            Settings.o.barScene = reaction === "scene" && theme === "ice" && root.overSea ? "auto" : "sound";
        root.tried = true;
        trial.restart();
    }
    // Just picked: shown for a while even in the quiet.
    property bool tried: false
    Timer {
        id: trial
        interval: 8000
        onTriggered: root.tried = false
    }

    // How hard it freezes outside, 0..1: from 6 degrees down to -8.
    readonly property real feels: Settings.o.units === "f" ? (Weather.feels - 32) / 1.8 : Weather.feels
    property real cold: Settings.o.iceCold && Weather.ready ? Math.max(0, Math.min(1, (6 - root.feels) / 14)) : 0
    Behavior on cold {
        enabled: Theme.live
        NumberAnimation {
            duration: 3000
            easing.type: Easing.InOutSine
        }
    }

    // Stays through the gap between two songs.
    property bool held: Media.playing
    readonly property bool playing: Media.playing
    onPlayingChanged: {
        if (root.playing) {
            rest.stop();
            root.held = true;
        } else {
            rest.restart();
        }
    }
    Timer {
        id: rest
        interval: 4000
        onTriggered: root.held = false
    }
    readonly property bool turned: root.mode === "sound" || (root.mode === "auto" && !root.aurora && (root.held || root.tried) && Settings.o.reaction !== "off")

    // How much of the landscape is there, 0..1, and of the sound.
    property real land: root.turned ? 0 : 1
    Behavior on land {
        enabled: Theme.live
        NumberAnimation {
            duration: 1600
            easing.type: Easing.InOutSine
        }
    }
    readonly property real wave: root.aurora ? 0 : root.mode === "both" ? 1 : 1 - root.land
}
