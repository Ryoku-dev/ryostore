import QtQuick
import Quickshell
import Quickshell.Io

// Plays a sound file once, or again and again for a while: PipeWire's own
// player for what it knows, ffplay or mpv for all the rest (songs, and the
// sound of a video). `rise`: seconds from nothing to full, the first time.
Scope {
    id: root

    property bool loop: false
    property real most: 120
    property int volume: 70
    property int rise: 0
    property bool playing: false
    // What plays when the file turns out to be no sound.
    property string spare: ""
    property string file: ""
    property int fails: 0
    property bool first: true
    // The one before has not ended yet; its end says nothing of this one.
    property bool stale: false

    function play(path) {
        root.stop();
        if (path === "")
            return;
        root.fails = 0;
        root.first = true;
        root.file = path;
        root.playing = true;
        limit.restart();
        root.stale = player.running;
        player.running = true;
    }
    function stop() {
        root.playing = false;
        again.stop();
        limit.stop();
        player.running = false;
    }
    Timer {
        id: limit
        interval: Math.max(1, root.most) * 1000
        onTriggered: root.stop()
    }
    Process {
        id: player
        property real since: 0
        command: ["sh", "-c", 'v=$2; r=$4; if [ "$r" = 0 ]; then case "$1" in *.[wW][aA][vV]|*.og[ga]|*.OGG|*.[fF][lL][aA][cC]|*.[mM][pP]3) command -v pw-play >/dev/null 2>&1 && [ "$3" = 0 ] && exec pw-play --media-role Alarm --volume "$(awk "BEGIN{print $v/100}")" "$1";; esac; fi; ' + 'if command -v ffplay >/dev/null 2>&1; then [ "$r" = 0 ] && exec ffplay -v quiet -nodisp -vn -autoexit -volume "$v" -i "$1"; exec ffplay -v quiet -nodisp -vn -autoexit -volume "$v" -af "afade=t=in:d=$r" -i "$1"; fi; ' + 'if command -v mpv >/dev/null 2>&1; then [ "$r" = 0 ] && exec mpv --no-config --no-video --really-quiet --volume="$v" -- "$1"; exec mpv --no-config --no-video --really-quiet --volume="$v" --af="lavfi=[afade=t=in:d=$r]" -- "$1"; fi; ' + 'command -v pw-play >/dev/null 2>&1 && [ "$3" = 0 ] && exec pw-play --media-role Alarm --volume "$(awk "BEGIN{print $v/100}")" "$1"; exec paplay "$1"', "sh", root.file, String(Math.max(5, Math.min(100, root.volume))), String(root.fails === 2 && root.file === root.spare ? 0 : root.fails), String(root.first ? root.rise : 0)]
        onStarted: player.since = Date.now()
        onExited: code => {
            if (root.stale) {
                root.stale = false;
                return;
            }
            if (!root.playing)
                return;
            // A file that cannot be played: another player, then our own sound.
            if (code !== 0 || Date.now() - player.since < 150) {
                root.fails++;
                if (root.fails === 2 && root.spare !== "")
                    root.file = root.spare;
                if (root.fails > 3)
                    return root.stop();
            } else if (!root.loop) {
                return root.stop();
            } else {
                root.first = false;
            }
            again.restart();
        }
    }
    Timer {
        id: again
        interval: 500
        onTriggered: if (root.playing)
            player.running = true
    }
}
