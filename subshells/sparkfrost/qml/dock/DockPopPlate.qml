pragma ComponentBehavior: Bound

import QtQuick
import "../common"
import "../services"

// The plate of the shelf or the menu, by the dock's edge, over the icon it
// belongs to.
Crystal {
    id: root

    property var what: null
    property bool open: false
    property string edge: "bottom"
    property real clear: 80
    property real areaWidth: 1920
    property real areaHeight: 1080
    signal done

    readonly property bool games: root.what?.kind === "games"
    readonly property bool upright: root.edge === "left" || root.edge === "right"
    // The menu stands over its icon; the shelf over the middle of the dock.
    readonly property real along: {
        const all = root.upright ? root.areaHeight : root.areaWidth, own = root.upright ? root.height : root.width;
        const mid = all / 2 + (root.upright ? root.shift : 0), at = root.games ? mid : mid + (root.what?.at ?? 0) - root.dockLength / 2;
        return Math.max(12, Math.min(all - own - 12, at - own / 2));
    }
    property real dockLength: 0
    // How much lower than the screen's middle the dock's own is.
    property real shift: 0
    readonly property real slide: (1 - root.shown) * 10
    property real shown: 0

    width: body.width + 44
    height: body.height + 40
    x: root.edge === "left" ? root.clear - root.slide : root.edge === "right" ? root.areaWidth - width - root.clear + root.slide : root.along
    y: root.edge === "top" ? root.clear - root.slide : root.edge === "bottom" ? root.areaHeight - height - root.clear + root.slide : root.along
    opacity: root.shown
    cut: 12
    tint: Theme.panel
    tintTop: Theme.panelTop
    scene: root.games
    sceneSeed: 0.71
    sceneCentred: true
    constellation: false
    sceneRunning: root.open

    Component.onCompleted: {
        root.shown = Qt.binding(() => root.open ? 1 : 0);
        body.forceActiveFocus();
        if (root.games)
            root.bloom();
    }
    Behavior on shown {
        enabled: Theme.k > 0
        NumberAnimation {
            duration: root.open ? Theme.t200 : Theme.quick
            easing.type: root.open ? Easing.OutCubic : Easing.InCubic
        }
    }
    // A click on the plate itself is not one beside it.
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
    }
    Keys.onEscapePressed: root.done()

    Loader {
        id: body
        x: 22
        y: 20
        focus: true
        sourceComponent: root.games ? shelf : menu
    }
    Component {
        id: shelf
        DockShelf {
            most: root.areaWidth - 2 * (root.upright ? root.clear : 12) - 44
            onDone: root.done()
        }
    }
    Component {
        id: menu
        DockMenu {
            key: root.what?.key ?? ""
            onDone: root.done()
        }
    }
}
