import QtQuick
import Quickshell
import "../common"
import "../services"

// Where one thing of the desktop stands, and how large it is. What shows it is
// WidgetHold, one on every sheet of the desktop; both read `where`, a place
// over all the screens, so what lies across two of them is seen on both.
Scope {
    id: root

    property bool on: false
    // "output across down", in shares of the room left; "" is `first`.
    property string at: ""
    property point first: Qt.point(0.5, 0.2)
    required property Component face
    signal moved(string at)

    // What it holds, unscaled, without its drawer.
    property size natural: Qt.size(0, 0)
    // No larger than the screen has room for.
    readonly property real k: {
        const most = Theme.zoom * Math.max(0.7, Math.min(1.6, root.per / 100));
        if (!(root.natural.width > 0) || !root.screen)
            return most;
        const room = root.room(root.screen);
        return Math.min(most, room.width / root.natural.width, room.height / root.natural.height);
    }
    readonly property real wide: Math.ceil(root.natural.width * root.k)
    readonly property real head: Math.ceil(root.natural.height * root.k)
    // The size asked for, once the slider rests.
    property real per: 100
    Component.onCompleted: root.per = Settings.o.wgSize
    Connections {
        target: Settings.o
        function onWgSizeChanged() {
            if (root.on)
                rested.restart();
            else
                root.per = Settings.o.wgSize;
        }
    }
    Timer {
        id: rested
        interval: 220
        onTriggered: root.per = Settings.o.wgSize
    }
    // Where on a screen it may stand: clear of the bar, of a dock that stays
    // and of the very edge.
    function room(screen) {
        const pad = Math.round(14 * Theme.zoom), dock = Docked.on && !Docked.hides ? Math.round((Docked.size + 26 + Docked.gap) * Theme.zoom) : 0;
        const l = pad + (Docked.edge === "left" ? dock : 0), r = pad + (Docked.edge === "right" ? dock : 0);
        const t = pad + Math.round(Theme.barHeight * Theme.zoom) + (Docked.edge === "top" ? dock : 0), b = pad + (Docked.edge === "bottom" ? dock : 0);
        return Qt.rect(l, t, Math.max(100, screen.width - l - r), Math.max(100, screen.height - t - b));
    }
    readonly property var parts: root.at.split(" ")
    readonly property var place: {
        const x = Number(root.parts[1]), y = Number(root.parts[2]);
        return root.parts.length === 3 && isFinite(x) && isFinite(y) ? Qt.point(Math.max(0, Math.min(1, x)), Math.max(0, Math.min(1, y))) : root.first;
    }
    readonly property var screen: {
        const all = Array.from(Quickshell.screens);
        return all.find(s => s.name === root.parts[0]) ?? all[0] ?? null;
    }
    readonly property point rest: {
        if (!root.screen)
            return Qt.point(0, 0);
        const room = root.room(root.screen);
        return Qt.point(root.screen.x + Math.round(room.x + root.place.x * Math.max(0, room.width - root.wide)), root.screen.y + Math.round(room.y + root.place.y * Math.max(0, room.height - root.head)));
    }

    // Let go from a timer, never from inside what it draws.
    property bool kept: root.on
    onOnChanged: if (root.on) {
        root.per = Settings.o.wgSize;
        off.stop();
        root.kept = true;
    } else {
        off.restart();
    }
    Timer {
        id: off
        // Time to draw back; another shell taking over does not wait.
        interval: Theme.k > 0 && !ShellState.retired ? Math.round(700 * Theme.k) + 60 : 60
        onTriggered: root.kept = root.on
    }
    // It has come once; on another screen it is not a new one.
    property bool come: false
    onKeptChanged: if (!root.kept)
        root.come = false

    // ── Moved with the mouse: it goes where the pointer goes, no more.
    property bool held: false
    property point from: Qt.point(0, 0)
    property point went: Qt.point(0, 0)
    readonly property point where: root.held ? Qt.point(Math.round(root.from.x + root.went.x), Math.round(root.from.y + root.went.y)) : Qt.point(root.rest.x + Math.round(root.slip.x * root.slid), root.rest.y + Math.round(root.slip.y * root.slid))
    // Let go over the bar or past an edge, it slides to where it fits.
    property point slip: Qt.point(0, 0)
    property real slid: 0
    NumberAnimation {
        id: slide
        target: root
        property: "slid"
        from: 1
        to: 0
        duration: Theme.t200
        easing.type: Easing.OutCubic
    }
    // The pointer is on it: the other screens get ready to take it over.
    property bool near: false
    readonly property bool ready: root.kept && (root.held || root.near || lately.running)
    onNearChanged: if (!root.near)
        lately.restart()
    onHeldChanged: if (!root.held)
        lately.restart()
    Timer {
        id: lately
        interval: 1500
    }
    function grab() {
        const at = root.where;
        slide.stop();
        root.slid = 0;
        root.went = Qt.point(0, 0);
        root.from = at;
        root.held = true;
    }
    // `keep` false puts it back.
    function drop(keep) {
        if (!root.held)
            return;
        const was = root.where, cx = was.x + root.wide / 2, cy = was.y + root.head / 2;
        const all = Array.from(Quickshell.screens), away = s => Math.hypot(Math.max(s.x - cx, 0, cx - s.x - s.width), Math.max(s.y - cy, 0, cy - s.y - s.height));
        const on = all.sort((a, b) => away(a) - away(b))[0];
        if (keep && on) {
            const room = root.room(on), part = (v, most) => Math.max(0, Math.min(1, v / Math.max(1, most)));
            root.moved(on.name + " " + part(was.x - on.x - room.x, room.width - root.wide).toFixed(5) + " " + part(was.y - on.y - room.y, room.height - root.head).toFixed(5));
        }
        root.slip = Qt.point(was.x - root.rest.x, was.y - root.rest.y);
        const far = Math.abs(root.slip.x) > 1 || Math.abs(root.slip.y) > 1;
        root.slid = far && Theme.k > 0 ? 1 : 0;
        root.held = false;
        if (root.slid > 0)
            slide.restart();
    }
}
