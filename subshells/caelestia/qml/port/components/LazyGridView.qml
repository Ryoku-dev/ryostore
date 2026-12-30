pragma ComponentBehavior: Bound

import QtQuick

// Upstream's LazyGridView over Qt's GridView, which already creates only what shows. It stands in an outer
// Flickable: it is as tall as all its rows and keeps its own view on the part the viewport says is seen.
// QML has no attached properties, so the fade upstream draws with them is the two transitions here.
Item {
    id: root

    property alias model: grid.model
    property alias delegate: grid.delegate
    readonly property alias count: grid.count

    property real cellWidth
    property real columnSpacing
    property real rowSpacing
    property int removeDuration
    property bool useCustomViewport
    property rect viewport

    readonly property int resolvedColumns: Math.max(1, Math.floor((width + columnSpacing) / (cellWidth + columnSpacing)))
    readonly property real contentHeight: Math.ceil(count / resolvedColumns) * grid.cellHeight
    // Nothing here is stepped by hand.
    readonly property bool animating: false

    function step(frameTime: real): void {}

    // The maker sizes each row by its tallest entry and Qt's grid has one height, so every row takes the tallest
    // made so far: a long name is never cut, and nothing shifts again when it scrolls away.
    property real tallest
    readonly property real shown: Array.from(grid.contentItem.children).reduce((most, item) => Math.max(most, item.implicitHeight), 0)
    onShownChanged: tallest = Math.max(tallest, shown)
    property int previous
    onCountChanged: {
        if (!previous && count)
            fadeIn.restart();
        previous = count;
        settle.restart();
    }

    // One fade for a folder's entries: Qt's GridView keeps entries it added with a transition in
    // the columns they had then, outside the view once the dialog settles narrower.
    NumberAnimation {
        id: fadeIn

        target: grid
        property: "opacity"
        from: 0
        to: 1
        duration: root.removeDuration
    }

    // Another folder: its entries set the height anew, once the last one's have faded out.
    Timer {
        id: settle

        interval: root.removeDuration + 50
        onTriggered: root.tallest = root.shown
    }

    GridView {
        id: grid

        y: Math.max(0, root.viewport.y)
        width: root.resolvedColumns * cellWidth
        height: Math.min(root.viewport.height, root.contentHeight - y)
        // Qt moves originY when the rows' height changes, so the part shown is counted from there.
        function place(): void {
            contentY = originY + y;
        }
        onYChanged: place()
        onOriginYChanged: place()
        interactive: false
        cellWidth: root.cellWidth + root.columnSpacing
        // The floor keeps the grid from making far too many entries before the first one has a height.
        cellHeight: Math.max(root.tallest, root.cellWidth * 0.75) + root.rowSpacing
        x: (root.width - width) / 2

        remove: Transition {
            NumberAnimation {
                property: "opacity"
                to: 0
                duration: root.removeDuration
            }
        }
    }
}
