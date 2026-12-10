import QtQuick
import "lib"

// One monitor's bar and its panel, in screen coordinates from the top edge.
// Scene.qml puts it in a layer surface and masks input to the items named here.
FocusScope {
    id: desk

    property var backend
    property var look
    property var options
    readonly property alias controller: hover
    readonly property alias view: barView
    readonly property alias panelFrame: frame
    property string hoveredWorkspace: ""
    // the tray app the tip or the menu is about
    property string trayService: ""
    function openTrayMenu(service, item) {
        desk.trayService = service;
        const app = desk.backend.trayEntry(service);
        // an app without a menu of its own is asked to show one itself
        if (app && !app.menu) {
            hover.close();
            desk.backend.trayContextMenu(service);
        } else {
            hover.show("traymenu", item);
        }
    }

    readonly property bool shown: desk.backend.revealed
    readonly property bool islands: desk.options.format === "islands"
    readonly property bool panelOpen: hover.open !== ""
    // a pinned panel takes the keyboard, so Escape reaches it
    readonly property bool wantsKeyboard: hover.pinned && desk.panelOpen
    // the chosen height; text and icons follow it at a gentler rate above 40 px,
    // so a tall bar still fits across the screen, and faster below it, so they
    // fit inside a short one
    readonly property int tall: desk.options.height || 48
    readonly property real unit: desk.tall >= 40 ? 1 + (desk.tall / 48 - 1) * 0.6
        : 0.9 - (40 - desk.tall) / 60
    readonly property int barReserve: barView.reserve
    readonly property int reserve: desk.shown ? desk.barReserve : 0

    Binding { target: desk.look; property: "unit"; value: desk.unit }
    Binding { target: desk.backend; property: "workspaceCount"; value: desk.options.workspaceCount }
    Binding { target: desk.backend; property: "batteryScope"; value: desk.options.batteryScope }

    // the parts of the surface that take input
    readonly property Item stripMask: desk.shown && !desk.islands ? strip : nothing
    readonly property Item leftMask: desk.shown && desk.islands ? barView.leftCluster : nothing
    readonly property Item beforeMask: desk.shown && desk.islands ? barView.beforeCluster : nothing
    readonly property Item centerMask: desk.shown && desk.islands ? barView.centerCluster : nothing
    readonly property Item mediaMask: desk.shown && desk.islands ? barView.mediaCluster : nothing
    readonly property Item statusMask: desk.shown && desk.islands ? barView.statusCluster : nothing
    readonly property Item panelMask: desk.panelOpen ? frame : nothing
    readonly property Item outsideMask: desk.wantsKeyboard ? outside : nothing

    focus: true
    onWantsKeyboardChanged: {
        if (!desk.wantsKeyboard)
            return;
        Pinned.screen = desk.backend.screenName;
        desk.forceActiveFocus();
    }

    // closed by the user without choosing anything: the window underneath gets
    // the keyboard back
    function dismiss() {
        const held = desk.wantsKeyboard;
        hover.close();
        if (held)
            desk.backend.restoreFocus();
    }

    // a panel pinned on another monitor takes over
    Connections {
        target: Pinned
        function onScreenChanged() {
            if (desk.wantsKeyboard && Pinned.screen !== desk.backend.screenName)
                hover.close();
        }
    }

    Connections {
        target: desk.backend
        function onLiveChanged() { if (!desk.backend.live) hover.close(); }
    }

    Controller {
        id: hover
        onDismissed: desk.backend.restoreFocus()
    }
    Item { id: nothing }

    // a click anywhere else closes a pinned panel
    MouseArea {
        id: outside
        objectName: "outside"
        y: desk.barReserve
        width: parent.width
        height: Math.max(0, parent.height - y)
        enabled: desk.wantsKeyboard
        visible: enabled
        onPressed: desk.dismiss()
    }

    Item {
        id: strip
        width: parent.width
        height: barView.band
    }
    BarView {
        id: barView
        width: parent.width
        height: implicitHeight
        barHeight: desk.tall
        visible: desk.shown
        look: desk.look
        backend: desk.backend
        desk: desk
        options: desk.options
    }

    PanelFrame {
        id: frame
        objectName: "panelFrame"
        look: desk.look
        backend: desk.backend
        desk: desk
        panel: desk.shown ? hover.open : ""
        // under the item that opened it, kept on the screen
        property real anchorX: desk.width / 2
        x: Math.round(Math.max(12, Math.min(anchorX - width / 2, desk.width - width - 14)))
        y: desk.barReserve + (desk.islands ? 10 : 14)
        // an open panel glides to the next item; Brutalismo cuts to it
        Behavior on x {
            enabled: frame.visible && !desk.look.brutal && desk.look.lively
            NumberAnimation { duration: desk.look.moveMs; easing.type: desk.look.ease }
        }

        function place() {
            const item = hover.target;
            if (item)
                frame.anchorX = item.mapToItem(desk, item.width / 2, 0).x;
        }
    }
    Connections {
        target: hover
        function onTargetChanged() { frame.place(); }
    }
    Connections {
        target: barView.statusCluster
        function onWidthChanged() { Qt.callLater(frame.place); }
    }
    onWidthChanged: Qt.callLater(frame.place)
    onIslandsChanged: Qt.callLater(frame.place)
    onUnitChanged: Qt.callLater(frame.place)

    // holding Enter is how the power menu confirms
    Keys.onReleased: event => {
        const body = frame.body;
        if (desk.panelOpen && body && body.handleRelease(event))
            event.accepted = true;
    }
    Keys.onPressed: event => {
        if (!desk.panelOpen)
            return;
        const body = frame.body;
        if (event.key === Qt.Key_Escape) {
            if (!(body && body.cancel()))
                desk.dismiss();
            event.accepted = true;
        } else if (body && body.handleKey(event)) {
            event.accepted = true;
        }
    }
}
