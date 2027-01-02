import QtQuick
import "leader.js" as Leader
import "layout.js" as Layout

// One drawer's state and settings, as its window and views see them. Main.qml
// owns one per drawer.
QtObject {
    id: ctl

    required property var svc
    required property string drawerId
    required property string name
    // on the edge strip
    readonly property string label: ctl.cfg.stripText.slice(0, Layout.TEXT_MAX) || ctl.name
    // its content (see Drawer.qml): a file and what it is given. By file name, so
    // that one that is broken takes no other drawer along.
    required property string file
    required property var given          // () => its properties
    function fill(loader) { loader.setSource(ctl.file, ctl.given()); }
    property bool failed: false          // it could not be loaded
    onFailedChanged: if (ctl.failed) ctl.svc.tell("The " + ctl.title + " drawer could not be loaded", "The other drawers still work.")
    readonly property string title: ctl.name.charAt(0) + ctl.name.slice(1).toLowerCase()
    property Component face: null        // what its strip shows instead of the name (see Strip.qml)

    readonly property var cfg: ctl.svc.cfg[ctl.drawerId]
    // where it sits: its edge, "" = off
    readonly property string edge: ctl.svc.edgeOf(ctl.drawerId)
    readonly property bool isOn: ctl.edge !== ""
    function arrange() { ctl.svc.arrange(); }
    // closed first: opened by a key it holds the keyboard, which the pane needs
    function openPane() { ctl.close(); ctl.svc.openPane(); }
    function set(key, value) { ctl.svc.set(ctl.drawerId + "/" + key, value); }
    // for every drawer (shared.js)
    function setShared(key, value) { ctl.svc.set(key, value); }
    function resetShared() { ctl.svc.resetShared(); }
    // how it looks and works, not where the user keeps things
    function resetSettings() {
        const d = ctl.svc.defaults.drawers[ctl.drawerId];
        for (const k in d) if (k !== "folder") ctl.set(k, d[k]);
    }
    function commit() { ctl.svc.commit(); }

    // the length of its strip, which is its place on the edge; the shortest one
    // that shows what is on it is reported by its window
    property real stripLeast: Layout.STRIP_MIN
    property real zoneDepth: 0           // px in from the edge that open it, from there too
    readonly property real stripLength: Math.max(ctl.stripLeast, ctl.cfg.stripLength)

    // opened by a key or clicked in: it stays until a click elsewhere
    readonly property bool inUse: ctl.mode === "key" || ctl.mode === "used"

    // ── over and under other drawers ──
    // Drawers are often larger than their strips, so two open ones can overlap.
    // The one opened or clicked last lies on top (Drawer.qml); one under it is
    // greyed out, or closes if it was only being peeked at.
    property var place: null             // the box it takes on its screen, from its window
    property int turn: 0                 // a later one lies on top
    readonly property var overlapping: !ctl.isOpen ? [] : ctl.svc.drawers.filter(o => o !== ctl && o.isOpen
        && o.openScreen === ctl.openScreen && Layout.overlap(o.place, ctl.place))
    readonly property bool covered: ctl.overlapping.some(o => o.turn > ctl.turn)
    readonly property bool covers: ctl.overlapping.some(o => o.turn < ctl.turn)
    onCoveredChanged: if (ctl.covered && ctl.mode === "hover") Qt.callLater(ctl.close)
    function toFront() { ctl.turn = ++Leader.state.turns; }

    // "" closed | hover: until the pointer leaves | used: clicked in, until a
    // click elsewhere | key: the same, with the keyboard | pinned: until told
    property string mode: Leader.drawer(ctl.drawerId).mode
    property string page: Leader.drawer(ctl.drawerId).page   // main | settings | help
    property string openScreen: Leader.drawer(ctl.drawerId).openScreen
    // save on closing and on leaving settings, never while being built: the
    // bindings above settle during construction
    property string lastMode: ""
    property string lastPage: ""
    onModeChanged: {
        const was = ctl.lastMode; ctl.lastMode = ctl.mode;
        Leader.drawer(ctl.drawerId).mode = ctl.mode;
        if (ctl.mode === "") ctl.place = null;
        if (was !== "" && ctl.mode === "") ctl.commit();
    }
    onPageChanged: {
        const was = ctl.lastPage; ctl.lastPage = ctl.page;
        Leader.drawer(ctl.drawerId).page = ctl.page;
        if (was === "settings" && ctl.page !== "settings") ctl.commit();
    }
    onOpenScreenChanged: Leader.drawer(ctl.drawerId).openScreen = ctl.openScreen
    readonly property bool isOpen: ctl.mode !== ""
    // the screen it slides out on when it is turned on (Main.qml): it takes
    // no pointer and no keys, and counts as closed
    property string peek: ""

    function open(screenName, how) {
        // one drawer at a time takes the keyboard
        if (how === "key") ctl.svc.closeKeyed(ctl.drawerId);
        if (ctl.mode === "" || how !== "hover") ctl.toFront();
        ctl.openScreen = screenName;
        if (ctl.mode === "" || how !== "hover") ctl.mode = how;
    }
    function close() {
        ctl.mode = "";
        ctl.page = "main";
    }
    function toggle() {
        if (ctl.isOpen) ctl.close();
        else ctl.open(ctl.svc.focusedScreenName(), "key");
    }
}
