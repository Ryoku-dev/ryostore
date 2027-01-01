import QtQuick
import "../common"

// One thing of the desktop as one sheet shows it (WidgetSpot says where).
// What it holds says how tall it is shut (head) and what its drawer takes
// (drawerMost), and opens it upward when told (`flipped`).
Item {
    id: root

    required property WidgetSpot spot
    required property var screen
    property real dense: 1

    readonly property bool home: root.spot.screen === root.screen
    readonly property bool touches: root.x < root.screen.width && root.x + root.width > 0 && root.y < root.screen.height && root.y + root.height > 0
    readonly property bool here: root.spot.kept && (root.home || root.spot.held && root.touches)
    readonly property Item it: holder.item
    readonly property real drawer: Math.ceil((root.it?.drawerMost ?? 0) * root.spot.k)
    // Which way its drawer goes: down, unless that has no room.
    readonly property bool flipped: {
        const y = root.spot.rest.y - (root.spot.screen?.y ?? 0), tall = root.spot.screen?.height ?? 1080;
        return y + root.spot.head + root.drawer > tall - 6 && y > tall - y - root.spot.head;
    }
    readonly property bool pulled: root.it?.out ?? false
    readonly property bool types: root.pulled && (root.it?.types ?? false)
    // What of the sheet takes the pointer.
    readonly property rect touch: !root.home || !root.spot.on || !root.it ? Qt.rect(0, 0, 0, 0) : Qt.rect(root.x, root.y - (root.pulled && root.flipped ? root.drawer : 0), root.width, root.height + (root.pulled ? root.drawer : 0))

    x: root.spot.where.x - root.screen.x
    y: root.spot.where.y - root.screen.y
    z: root.spot.held ? 1 : 0
    width: root.spot.wide
    height: root.spot.head
    visible: root.spot.kept

    Binding {
        when: root.home && root.it !== null
        target: root.spot
        property: "natural"
        value: Qt.size(root.it?.implicitWidth ?? 0, root.it?.head ?? root.it?.implicitHeight ?? 0)
        restoreMode: Binding.RestoreNone
    }
    Item {
        y: root.flipped ? -root.drawer : 0
        width: root.it?.implicitWidth ?? 1
        height: (root.it?.head ?? root.it?.implicitHeight ?? 1) + (root.it?.drawerMost ?? 0)
        scale: root.spot.k
        transformOrigin: Item.TopLeft

        Loader {
            id: holder
            anchors.fill: parent
            active: root.here
            sourceComponent: root.spot.face
            onLoaded: {
                const face = holder.item;
                if (face.flipped !== undefined)
                    face.flipped = Qt.binding(() => root.flipped);
                if (face.fine !== undefined)
                    face.fine = Qt.binding(() => root.spot.k * root.dense);
                if (face.leaving !== undefined)
                    face.leaving = Qt.binding(() => !root.spot.on);
                if (face.laid !== undefined && root.spot.come)
                    face.laid = true;
                root.spot.come = true;
            }
        }
    }
    // Its screen was taken away with it in hand: nothing else says so.
    Component.onDestruction: {
        if (drag.active)
            root.spot?.drop(false);
        if (hover.hovered && root.spot)
            root.spot.near = false;
    }
    HoverHandler {
        id: hover
        enabled: root.home
        onHoveredChanged: root.spot.near = hovered
    }
    DragHandler {
        id: drag
        enabled: drag.active || !(root.it?.still ?? false)
        target: null
        dragThreshold: 4
        cursorShape: drag.active ? Qt.ClosedHandCursor : undefined
        // The sheet never moves, so where the pointer is on it is exact.
        readonly property point went: Qt.point(drag.centroid.scenePosition.x - drag.centroid.scenePressPosition.x, drag.centroid.scenePosition.y - drag.centroid.scenePressPosition.y)
        onWentChanged: if (drag.active && root.spot.held)
            root.spot.went = drag.went
        onActiveChanged: if (drag.active) {
            root.spot.grab();
            root.spot.went = drag.went;
        } else {
            // Called off, it hears so right after this.
            Qt.callLater(root.spot.drop, true);
        }
        onCanceled: root.spot.drop(false)
    }
}
