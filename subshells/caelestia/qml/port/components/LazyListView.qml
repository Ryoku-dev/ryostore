import QtQuick

// The plugin's list: it lays delegates out by their final height while they animate, keeps a
// removed one until its animation ends, and reports resizes above the viewport.
// ponytail: every row gets a delegate, upstream only the visible ones. Cull by `viewport`
// if a list here ever holds hundreds.
Item {
    id: root

    property var model: null
    property Component delegate: null

    property real spacing: 0
    readonly property alias contentHeight: priv.contentHeight
    readonly property alias layoutHeight: priv.layoutHeight
    property real contentY: 0

    property rect viewport
    property bool useCustomViewport: false
    property real cacheBuffer: 0
    property bool cullDelegates: true
    property real estimatedHeight: -1
    property bool asynchronous: false

    property int removeDuration: 300
    property int readyDelay: 0

    readonly property alias count: priv.count
    // Changes whenever the index to item mapping does, for bindings on itemAtIndex().
    readonly property alias itemsDirty: priv.itemsDirty

    signal viewportAdjustNeeded(delta: real)

    function itemAtIndex(index: int): Item {
        return priv.items[index] ?? null;
    }

    function itemAt(x: real, y: real): Item {
        if (x < 0 || x >= width)
            return null;
        return priv.items.find(i => i.visible && y >= i.y + contentY && y < i.y + contentY + priv.visibleHeight(i)) ?? null;
    }

    onModelChanged: priv.reset()
    onDelegateChanged: priv.reset()
    onSpacingChanged: priv.relayout()
    onContentYChanged: priv.relayout()
    onWidthChanged: priv.items.forEach(i => i.width = width)
    Component.onCompleted: {
        priv.complete = true;
        priv.reset();
    }

    QtObject {
        id: priv

        property bool complete: false
        property real contentHeight: 0
        property real layoutHeight: 0
        property int count: 0
        property int itemsDirty: 0
        property var items: []
        property var dying: []

        function layoutHeightOf(item: Item): real {
            return item.lazy.preferredHeight >= 0 ? item.lazy.preferredHeight : item.implicitHeight;
        }

        function visibleHeight(item: Item): real {
            return item.lazy.visibleHeight >= 0 ? item.lazy.visibleHeight : layoutHeightOf(item);
        }

        function create(index: int, adding: bool): Item {
            const item = root.delegate.createObject(root, {
                index,
                modelData: root.model.values[index],
                width: root.width,
                visible: false,
                "lazy.adding": adding
            });
            if (!item)
                return console.error("LazyListView:", root.delegate.errorString());
            let known = layoutHeightOf(item);
            const resized = () => {
                const height = layoutHeightOf(item);
                const top = root.useCustomViewport ? root.viewport.y : root.contentY;
                if (item.lazy.ready && !item.lazy.removing && item.lazy.trackViewport && height !== known && item.lazy.layoutY + root.contentY < top)
                    root.viewportAdjustNeeded(height - known);
                known = height;
                Qt.callLater(relayout);
            };
            item.implicitHeightChanged.connect(resized);
            item.lazy.preferredHeightChanged.connect(resized);
            item.lazy.visibleHeightChanged.connect(() => Qt.callLater(relayout));
            return item;
        }

        function insert(first: int, last: int, adding: bool): void {
            if (!root.delegate)
                return;
            for (let i = first; i <= last; i++) {
                const item = create(i, adding);
                if (item)
                    items.splice(i, 0, item);
            }
            mapped();
            relayout();
            reveal.restart();
        }

        function remove(first: int, last: int): void {
            for (const item of items.splice(first, last - first + 1)) {
                if (!item.lazy.ready || root.removeDuration <= 0) {
                    drop(item);
                    continue;
                }
                dying.push(item);
                item.lazy.removing = true;
                expiry.createObject(item, {
                    item
                });
            }
            mapped();
            Qt.callLater(relayout);
        }

        function drop(item: Item): void {
            dying = dying.filter(i => i !== item);
            item.visible = false;
            item.destroy();
            Qt.callLater(relayout);
        }

        function mapped(): void {
            // A delegate may leave `index` out, as upstream's popup rows do.
            items.forEach((item, i) => item.index !== undefined && (item.index = i));
            count = items.length;
            itemsDirty++;
        }

        function refresh(): void {
            items.forEach((item, i) => item.modelData = root.model.values[i]);
        }

        function reset(): void {
            if (!complete)
                return;
            for (const item of items.concat(dying))
                drop(item);
            items = [];
            const rows = root.model?.values.length ?? 0;
            if (rows > 0)
                insert(0, rows - 1, false);
            else
                mapped();
        }

        // Only rows with a height take spacing, so a collapsed one leaves no gap.
        function relayout(): void {
            let y = 0;
            let visible = 0;
            for (const item of items) {
                if (!item)
                    continue;
                const height = layoutHeightOf(item);
                const shown = visibleHeight(item);
                const target = y > 0 && height > 0 ? y + root.spacing : y;
                const seen = visible > 0 && shown > 0 ? visible + root.spacing : visible;
                if (!item.lazy.ready)
                    item.y = seen - root.contentY;
                else if (height > 0)
                    item.y = target - root.contentY;
                item.lazy.layoutY = target - root.contentY;
                if (height > 0)
                    y = target + height;
                if (shown > 0)
                    visible = seen + shown;
            }
            for (const item of dying) {
                const shown = visibleHeight(item);
                if (shown > 0)
                    visible = Math.max(visible, item.y + shown);
            }
            layoutHeight = y;
            contentHeight = visible;
        }
    }

    // New rows get a moment to lay out unseen before they animate in.
    Timer {
        id: reveal

        interval: root.readyDelay
        onTriggered: {
            for (const item of priv.items) {
                if (item.lazy.ready)
                    continue;
                item.visible = true;
                item.lazy.adding = false;
                item.lazy.ready = true;
            }
            priv.relayout();
        }
    }

    Component {
        id: expiry

        Timer {
            property Item item

            interval: root.removeDuration
            running: true
            onTriggered: priv.drop(item)
        }
    }

    Connections {
        function onRowsInserted(parent: var, first: int, last: int): void {
            priv.insert(first, last, true);
        }

        function onRowsAboutToBeRemoved(parent: var, first: int, last: int): void {
            priv.remove(first, last);
        }

        function onRowsMoved(parent: var, start: int, end: int, destination: var, row: int): void {
            const moved = priv.items.splice(start, end - start + 1);
            priv.items.splice(row > start ? row - moved.length : row, 0, ...moved);
            priv.mapped();
            priv.relayout();
        }

        function onDataChanged(): void {
            priv.refresh();
        }

        function onModelReset(): void {
            priv.reset();
        }

        target: priv.complete ? root.model : null
        ignoreUnknownSignals: true
    }
}
