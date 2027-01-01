pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import "../common"

// The sounds an alarm or an alert can have: the shell's own, and yours. A
// song or a video you choose is copied into $XDG_DATA_HOME/sparkfrost/sounds,
// so it still rings when the file it came from has moved. A choice is written
// as "ice", "bell", "soft", "auto" (the edition's), "none" or "own:<file>".
Singleton {
    id: root

    readonly property string dir: (Quickshell.env("XDG_DATA_HOME") || (Quickshell.env("HOME") + "/.local/share")) + "/sparkfrost/sounds"
    property var own: []
    Component.onCompleted: root.look()
    function look() {
        lister.run(["sh", "-c", 'cd "$1" 2>/dev/null && ls -1 2>/dev/null', "sh", root.dir], out => root.own = String(out ?? "").split("\n").filter(n => n !== ""));
    }
    // Each by its full name: Ryoku's store check follows the files a shell uses.
    readonly property var ours: ({
            ice: Qt.resolvedUrl("../assets/sounds/ice.oga"),
            bell: Qt.resolvedUrl("../assets/sounds/bell.oga"),
            soft: Qt.resolvedUrl("../assets/sounds/soft.oga")
        })
    function fallback(name) {
        return String(root.ours[["ice", "bell", "soft"].includes(name) ? name : Theme.ryoku ? "bell" : "ice"]).replace("file://", "");
    }
    // "" is silence.
    function path(choice) {
        const s = String(choice ?? "auto");
        if (s === "none")
            return "";
        if (s.startsWith("own:"))
            return root.dir + "/" + s.slice(4).replace(/\//g, "");
        // From before there was a place for them.
        if (s === "custom" && Settings.o.alarmFile !== "")
            return Settings.o.alarmFile.replace(/^file:\/\//, "").replace(/^~/, Quickshell.env("HOME"));
        return root.fallback(s);
    }
    function nameOf(choice) {
        const s = String(choice ?? "auto");
        if (s.startsWith("own:"))
            return Privacy.on ? I18n.t("snd_custom") : s.slice(4).replace(/\.[^.]{1,5}$/, "");
        return s === "custom" && Settings.o.alarmFile !== "" && !Privacy.on ? Settings.o.alarmFile.split("/").pop() : I18n.t("snd_" + s);
    }
    readonly property var choices: ["auto", "ice", "bell", "soft"].concat(Settings.o.alarmFile !== "" ? ["custom"] : []).concat(root.own.map(n => "own:" + n)).concat(["none"])

    // Any song or video of the computer's, in the system's own file window.
    property string told: ""
    function add(then) {
        ShellState.settingsAside = true;
        picker.run(["sh", "-c", 'dir=$(xdg-user-dir MUSIC 2>/dev/null); [ -d "$dir" ] || dir="$HOME"; ' + 'if command -v zenity >/dev/null; then f=$(zenity --file-selection --title="$1" --filename="$dir/" --file-filter="Audio, video | *.mp3 *.ogg *.oga *.opus *.wav *.flac *.m4a *.aac *.wma *.mka *.mp4 *.mkv *.webm *.mov *.MP3 *.WAV *.FLAC *.M4A *.MP4 *.OGG"); ' + 'elif command -v kdialog >/dev/null; then f=$(kdialog --title "$1" --getopenfilename "$dir" "audio/* video/*"); else echo "!none"; exit; fi; ' + '[ -f "$f" ] || exit; [ "$(stat -Lc %s -- "$f")" -le 314572800 ] || { echo "!big"; exit; }; mkdir -p "$2" && cd "$2" || { echo "!fail"; exit; }; n=$(basename -- "$f" | tr -d "\\n" | sed "s/^[-.]*//"); [ -n "$n" ] || n=sound; b=${n%.*}; e=${n##*.}; [ "$e" = "$n" ] && e=; i=2; ' + 'while [ -e "./$n" ] && ! cmp -s -- "$f" "./$n"; do n="$b $i${e:+.$e}"; i=$((i+1)); done; [ -e "./$n" ] || { cp -- "$f" "./.$n.part" && mv -- "./.$n.part" "./$n"; } || { rm -f "./.$n.part"; echo "!fail"; exit; }; printf "%s" "$n"', "sh", I18n.t("alPick"), root.dir], out => {
            ShellState.settingsAside = false;
            const name = String(out ?? "").trim();
            root.told = name.startsWith("!") ? name.slice(1) : "";
            if (name === "" || name.startsWith("!"))
                return;
            if (!root.own.includes(name))
                root.own = root.own.concat([name]).sort((a, b) => a.localeCompare(b));
            then("own:" + name);
        });
    }
    // Only a copy of ours goes, never the file it was made from.
    function drop(choice) {
        const name = String(choice).slice(4).replace(/\//g, "");
        if (!String(choice).startsWith("own:") || !root.own.includes(name))
            return;
        if (root.trying === choice)
            root.attempt("");
        root.own = root.own.filter(n => n !== name);
        Quickshell.execDetached(["rm", "-f", "--", root.dir + "/" + name]);
    }

    // To hear one: once, and again to stop.
    property string trying: ""
    function attempt(choice, volume, rise) {
        const same = root.trying === choice && ear.playing;
        ear.stop();
        root.trying = "";
        if (same || root.path(choice) === "")
            return;
        root.trying = choice;
        ear.volume = volume ?? 70;
        ear.rise = rise ?? 0;
        ear.play(root.path(choice));
    }
    SoundPlayer {
        id: ear
        most: 30
        onPlayingChanged: if (!ear.playing)
            root.trying = ""
    }
    // One short sign (Alerts).
    function sign(choice, volume) {
        bell.volume = volume;
        bell.play(root.path(choice));
    }
    SoundPlayer {
        id: bell
        most: 12
        spare: root.fallback("")
    }
    Cmd {
        id: lister
    }
    Cmd {
        id: picker
    }
}
