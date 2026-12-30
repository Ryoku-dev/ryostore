import QtQuick

// Whether `what` is in sight on its settings page, or just out of it. A long
// page (the tag workshop has a hundred sliders and pictures) draws and moves
// only what is in sight: hide the insides of the rest, never the row itself,
// or it would lose its place.
Item {
    id: root

    property Item what: root.parent
    // How far out of sight still counts, px: the next rows stay reachable
    // with Tab and are ready before they come in.
    property real near: 260
    // Nothing before the page has its height, or its first picture would draw
    // every tag and slider on it.
    property bool seen: false
    property Item page: null

    visible: false
    function look() {
        const p = root.page;
        if (p && p.height < 1)
            return;
        if (!p || !root.what || p.finding) {
            root.seen = true;
            return;
        }
        const y = root.what.mapToItem(p, 0, 0).y;
        root.seen = y < p.height + root.near && y + root.what.height > -root.near;
    }
    Component.onCompleted: {
        let p = root.parent;
        while (p && p.settingsPage !== true)
            p = p.parent;
        root.page = p;
        Qt.callLater(root.look);
    }
    Connections {
        target: root.page
        function onContentYChanged() {
            Qt.callLater(root.look);
        }
        function onContentHeightChanged() {
            Qt.callLater(root.look);
        }
        function onHeightChanged() {
            Qt.callLater(root.look);
        }
        function onFindingChanged() {
            Qt.callLater(root.look);
        }
    }
}
