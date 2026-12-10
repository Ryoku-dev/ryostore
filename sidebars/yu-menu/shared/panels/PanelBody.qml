import QtQuick
import "../parts"

// The base of a hover panel. The frame draws the header from these properties;
// `topics` are the polling claims held while the panel is open.
Column {
    id: root

    property var look
    property var backend
    property var desk
    property string title: ""
    property string meta: ""
    property bool bare: false
    property bool hasSwitch: false
    property bool switchOn: false
    property var topics: []
    property var held: []
    signal switched(bool on)

    // keys of a pinned panel; return true when used
    function handleKey(event) { return false; }
    function handleRelease(event) { return false; }
    // Escape first undoes an armed action; true when there was one
    function cancel() { return false; }
    // the panel closed, though it may still be drawn for a moment: nothing it
    // was about to do may happen, and its sampling stops
    function halt() {}
    function retire() {
        root.halt();
        const held = root.held;
        root.held = [];
        held.forEach(t => root.backend.watch(t, false));
    }

    width: 366
    spacing: 10

    Component.onCompleted: {
        root.held = root.topics.slice();
        root.held.forEach(t => root.backend.watch(t, true));
    }
    Component.onDestruction: root.held.forEach(t => root.backend.watch(t, false))
}
