pragma ComponentBehavior: Bound

import QtQuick

// Rows with one cursor. The keys and the pointer share it; a pointer that only rests where the list opens moves nothing.
ListView {
    id: root

    property bool active: true
    property bool wraps: false
    // Rows the cursor passes over: heads and notes.
    property var passes: index => false
    // How many rows there are. They stay as it changes and only say something else: a list being searched would build all
    // of them again with each letter.
    property int total: 0
    onTotalChanged: root.stockUp()
    function stockUp(): void {
        const more = root.total - stock.count, kept = root.currentIndex
        if (more > 0) stock.append(Array.from({ length: more }, () => ({ row: 0 })))
        else if (more < 0) stock.remove(root.total, -more)
        // Rows added at a cursor set before they came push it down.
        if (more > 0 && kept >= 0 && kept < root.total) root.currentIndex = kept
        if (root.currentIndex < 0 && root.total > 0) root.currentIndex = 0
    }
    // A row to the middle, with the others still on the grid.
    function centre(at: int): void { root.positionViewAtIndex(at, ListView.Center); root.contentY = root.originY + Math.round((root.contentY - root.originY) / Tui.ch) * Tui.ch }
    // Another search, another list: back to its first row.
    function begin(): void { root.currentIndex = 0; root.positionViewAtBeginning() }
    signal used(int index)
    signal middle(int index)

    model: ListModel { id: stock }
    cacheBuffer: Tui.ch * 4
    clip: true
    boundsBehavior: Flickable.StopAtBounds
    highlightFollowsCurrentItem: false
    keyNavigationEnabled: false
    pixelAligned: true
    currentIndex: 0
    onCurrentIndexChanged: root.positionViewAtIndex(root.currentIndex, ListView.Contain)
    onHeightChanged: { root.positionViewAtBeginning(); root.positionViewAtIndex(root.currentIndex, ListView.Contain) }
    onCountChanged: if (root.currentIndex >= root.count) root.currentIndex = Math.max(0, root.count - 1)
    function step(by: int): void {
        if (root.count === 0) return
        const way = by < 0 ? -1 : 1
        let next = root.currentIndex + by
        next = root.wraps ? (next + root.count) % root.count : Math.max(0, Math.min(root.count - 1, next))
        while (next >= 0 && next < root.count && root.passes(next)) next += way
        if (next < 0 || next >= root.count) { root.positionViewAtIndex(way < 0 ? 0 : root.count - 1, ListView.Contain); return }
        root.currentIndex = next
    }
    // True when it took the key.
    function key(event: var): bool {
        const page = Math.max(1, Tui.rows(root.height) - 1)
        switch (event.key) {
        case Qt.Key_Down: case Qt.Key_J: root.step(1); return true
        case Qt.Key_Up: case Qt.Key_K: root.step(-1); return true
        case Qt.Key_PageDown: root.step(page); return true
        case Qt.Key_PageUp: root.step(-page); return true
        case Qt.Key_Home: root.currentIndex = 0; return true
        case Qt.Key_End: root.currentIndex = Math.max(0, root.count - 1); return true
        case Qt.Key_Return: case Qt.Key_Enter: if (root.count > 0) root.used(root.currentIndex); return root.count > 0
        }
        return false
    }

    // Where the rest of it is.
    Rectangle {
        parent: root
        z: 2
        visible: root.contentHeight > root.height + 1
        x: root.width - 2
        width: 2
        height: Math.max(Tui.ch, root.height * root.visibleArea.heightRatio)
        y: root.visibleArea.yPosition * root.height
        color: root.active ? Tui.accent : Tui.line
    }
}
