import QtQuick
import "lib/hover.js" as Hover

// Which panel is open, with the open and close delays around lib/hover.js.
Item {
    id: root

    property var state: Hover.initial()
    readonly property string open: root.state.open
    readonly property bool pinned: root.state.pinned
    // the bar item each panel hangs under
    property var targets: ({})
    property Item target: null
    // a second click on its item closed a pinned panel
    signal dismissed()

    function apply(next) {
        const before = root.state.open;
        if (next.state.open && (next.state.open !== before || next.state.pinned))
            root.target = root.targets[next.state.open] || root.target;
        root.state = next.state;
        if (!next.state.open)
            root.target = null;
        if (next.openTimer === "start") {
            opening.interval = Hover.openDelay(next.state);
            opening.restart();
        } else if (next.openTimer === "stop") {
            opening.stop();
        }
        if (next.closeTimer === "start")
            closing.restart();
        else if (next.closeTimer === "stop")
            closing.stop();
    }

    function remember(id, item) {
        const next = Object.assign({}, root.targets);
        next[id] = item;
        root.targets = next;
    }

    // the item under the pointer: with several items on one panel, the one left
    // behind may report after the next one was entered
    property Item over: null
    function enter(id, item) {
        if (!id)
            return;
        root.over = item;
        root.remember(id, item);
        root.apply(Hover.enterItem(root.state, id));
        // the same panel from another item (a second workspace): follow it
        if (root.open === id && !root.pinned)
            root.target = item;
    }
    function leave(id, item) {
        if (id && (!item || !root.over || item === root.over))
            root.apply(Hover.leaveItem(root.state, id));
    }
    function click(id, item) {
        if (!id)
            return;
        root.remember(id, item);
        const toggled = root.pinned && root.open === id;
        root.apply(Hover.click(root.state, id));
        if (toggled)
            root.dismissed();
    }
    // pinned on this item, or moved to it: a second call never closes
    function show(id, item) {
        root.remember(id, item);
        if (root.pinned && root.open === id)
            root.target = item;
        else
            root.apply(Hover.click(root.state, id));
    }
    function enterPanel() {
        root.onPanel = true;
        root.apply(Hover.enterPanel(root.state));
    }
    function leavePanel() {
        root.onPanel = false;
        root.apply(Hover.leavePanel(root.state));
    }
    // shown at once and gone by itself, for what the wheel changes; a pinned
    // panel stays as it is
    property bool onPanel: false
    property string flashed: ""
    function flash(id, item) {
        if (root.pinned)
            return;
        root.remember(id, item);
        root.flashed = id;
        root.apply({ state: { open: id, pinned: false, pending: "" }, openTimer: "stop", closeTimer: "stop" });
        fading.restart();
    }
    Timer {
        id: fading
        interval: 1600
        onTriggered: if (!root.pinned && !root.onPanel && root.open === root.flashed)
            root.close()
    }
    function pin() { root.apply(Hover.pin(root.state)); }
    function close() { root.apply(Hover.close()); }
    function remove(id) { root.apply(Hover.remove(root.state, id)); }

    Timer {
        id: opening
        onTriggered: root.apply(Hover.openElapsed(root.state))
    }
    Timer {
        id: closing
        interval: Hover.CLOSE_DELAY
        onTriggered: root.apply(Hover.closeElapsed(root.state))
    }
}
