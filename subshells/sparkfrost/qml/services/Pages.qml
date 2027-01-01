pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import "../common"
import "MediaMatch.js" as Match

// A feed of short clips in a browser (YouTube Shorts and the like) has no
// "next" for other programs: only its page knows it, by the arrow key. So the
// window that shows the very clip is brought in front, gets that one key, and
// what was in front comes back. Nothing is sent when that window cannot be
// told, or when a full screen game would have to go for it.
Singleton {
    id: root

    // The player over everything lets go of the keyboard, or takes it for a
    // moment to feel whether keys are still held: Super with an arrow is a
    // shortcut of the compositor's, not the page's.
    property bool free: false
    property bool feeling: false
    // The player is up and has the keyboard: a key sent now comes to it.
    property bool seat: false
    // Without wtype there is no key to send (null: not looked yet).
    property var able: null
    readonly property bool busy: root.free || root.feeling
    property int due: 0
    property int ticks: 0
    property Toplevel page: null
    property Toplevel before: null
    // The window last in front: a compositor may name none while a panel or
    // the player itself has the keyboard.
    readonly property Toplevel front: ToplevelManager.activeToplevel
    property Toplevel last: null
    onFrontChanged: if (root.front)
        root.last = root.front
    // The page was brought in front, so what was there is to come back.
    property bool went: false
    Component.onCompleted: probe.run(["sh", "-c", "command -v wtype"], out => root.able = String(out ?? "").trim() !== "")
    Cmd {
        id: probe
    }

    function keyFor(w, by) {
        const p = Media.player;
        return Match.pageKey(w?.title, p?.length ?? 0, by, Media.pageOf(p));
    }
    function pageOf(p) {
        if (!root.able)
            return null;
        const all = Array.from(ToplevelManager.toplevels?.values ?? []).filter(t => t && Match.shows(t.title, p?.trackTitle));
        return all.find(t => t.activated) ?? all[0] ?? null;
    }
    // Whether going there would take a full screen window off its screen.
    function covered(w) {
        const front = root.last;
        return !!front && front !== w && front.fullscreen && (w.screens.length === 0 || front.screens.some(s => w.screens.includes(s)));
    }
    // by: 1 the next clip, -1 the one before. byKey: called by a shortcut.
    function can(p, by) {
        const w = root.busy ? root.page : root.pageOf(p);
        return !!w && !root.covered(w) && root.keyFor(w, by) !== null;
    }
    function turn(p, by, byKey) {
        if (!root.can(p, by))
            return false;
        const w = root.busy ? root.page : root.pageOf(p);
        root.due = Math.max(-5, Math.min(5, root.due + by));
        if (root.busy)
            return true;
        root.page = w;
        root.before = root.last;
        root.went = false;
        root.ticks = 0;
        if (byKey) {
            root.feeling = true;
            feel.restart();
        } else
            root.reach();
        return true;
    }
    // The answer to F35, which no keyboard has: are other keys down?
    function felt(modifiers) {
        if (root.feeling && !(modifiers & (Qt.ShiftModifier | Qt.ControlModifier | Qt.AltModifier | Qt.MetaModifier)))
            root.reach();
    }
    Timer {
        id: feel
        interval: 120
        repeat: true
        onTriggered: {
            if (++root.ticks > 34 || !MiniPlayer.out)
                root.end();
            else if (root.seat)
                hand.run(["wtype", "-s", "20", "-k", "F35"]);
        }
    }
    function reach() {
        feel.stop();
        root.ticks = 0;
        root.free = true;
        root.feeling = false;
        aim.restart();
    }
    Timer {
        id: aim
        interval: 40
        repeat: true
        onTriggered: {
            root.ticks++;
            // Taken back meanwhile: nothing to go there for.
            if (!root.page || root.due === 0 || root.ticks > 20)
                root.end();
            else if (root.ticks >= 2 && root.page.activated)
                root.press();
            else if (root.ticks === 2) {
                root.went = true;
                root.page.activate();
            }
        }
    }
    function press() {
        aim.stop();
        const by = Math.sign(root.due);
        // Only to that page: you may have gone elsewhere between two clips.
        const key = by === 0 || !root.page?.activated ? null : root.keyFor(root.page, by);
        if (!key) {
            root.end();
            return;
        }
        root.due -= by;
        // The compositor may lose a key that comes before the keyboard it is on.
        hand.run(["wtype", "-s", "40"].concat(key, ["-s", "20"]), () => rest.restart());
    }
    // A page needs a moment for each clip.
    Timer {
        id: rest
        interval: root.due !== 0 ? 320 : 60
        onTriggered: root.due !== 0 && root.page ? root.press() : root.end()
    }
    function end() {
        hand.pending = null;
        feel.stop();
        aim.stop();
        root.due = 0;
        // Not if you went to a third window yourself.
        if (root.went && root.before && root.before !== root.page && (root.last === root.page || root.last === root.before))
            root.before.activate();
        root.went = false;
        root.before = null;
        root.page = null;
        root.free = false;
        root.feeling = false;
    }
    Cmd {
        id: hand
    }
}
