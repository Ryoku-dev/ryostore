pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Wayland
import "kit"
import "layout.js" as Layout
import "look.js" as Look

// One drawer on one screen, on any of the four edges. The edge layout
// (layout.js) says where its strip is; the drawer slides in from the edge at
// the middle of that, as large as it is. Input reaches it only through its hot
// zone and, while open, its own rectangle (plus the gap to the edge), so the
// rest of the screen stays clickable. The window keeps out of space Ryoku's bar and dock reserve,
// but reaches over a thin rim to the edge of the screen (`rim`).
//
// The content is the drawer's own file, a DrawerBody.
PanelWindow {
    id: win

    required property var modelData
    required property var ctl
    required property var svc

    readonly property var cfg: win.ctl.cfg
    screen: modelData
    readonly property string screenName: win.modelData ? win.modelData.name : ""
    readonly property bool shown: win.ctl.isOpen && win.ctl.openScreen === win.screenName
    readonly property bool out: win.shown || (win.ctl.peek !== "" && win.ctl.peek === win.screenName)
    onOutChanged: win.reveal = win.out ? 1 : 0
    readonly property real pad: Look.PAD

    // Set, not bound: a monitor that wakes gets new windows, and a drawer that is still
    // open appears in place there instead of sliding out again
    property real reveal: 0
    property bool animate: false
    Behavior on reveal { enabled: win.animate; NumberAnimation { duration: 240; easing.type: Easing.OutCubic } }
    Component.onCompleted: {
        win.reveal = win.out ? 1 : 0;
        win.animate = true;
        if (win.shown) { rebuiltTimer.start(); opening.restart(); }
    }

    // ── which edge ──
    readonly property string edge: win.ctl.edge
    readonly property bool vertical: Layout.vertical(win.edge)

    anchors { top: win.edge !== "bottom"; bottom: win.edge !== "top"; left: win.edge !== "right"; right: win.edge !== "left" }
    // reach over the frame's thin rim, to the very edge of the screen
    readonly property real rim: win.svc.rimOn(win.modelData, win.edge)
    margins {
        top: win.edge === "top" ? -win.rim : 0
        bottom: win.edge === "bottom" ? -win.rim : 0
        left: win.edge === "left" ? -win.rim : 0
        right: win.edge === "right" ? -win.rim : 0
    }
    implicitWidth: win.vertical ? win.room : 1
    implicitHeight: win.vertical ? 1 : win.room
    exclusionMode: ExclusionMode.Normal
    exclusiveZone: 0
    color: "transparent"
    // Open, it lies above the strips and any drawer opened before: what changes
    // layer goes on top of the new one. Pinned it goes back to the lower one,
    // below a fullscreen window, unless it lies over another drawer; and so
    // does one that is covered.
    readonly property bool forward: (win.shown || win.reveal > 0.001) && !win.ctl.covered && (win.ctl.mode !== "pinned" || win.ctl.covers)
    WlrLayershell.layer: win.forward ? WlrLayer.Overlay : WlrLayer.Top
    WlrLayershell.namespace: "edge-drawers-" + win.ctl.drawerId
    WlrLayershell.keyboardFocus: !win.shown || win.letGo ? WlrKeyboardFocus.None
        : (win.ctl.mode === "key" ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.OnDemand)

    mask: Region {
        item: trigger
        Region { item: hold }
        // the strips it lies over can be reached in the gap at the screen edge
        Region { regions: others.instances; intersection: Intersection.Subtract }
    }
    Variants {
        id: others
        model: !win.shown ? [] : Object.keys(win.places).filter(id => id !== win.ctl.drawerId).map(id => win.places[id])
        Region {
            required property var modelData
            readonly property var r: win.box(modelData.pos, modelData.len, 0, win.rim + win.cfg.gap)
            x: r.x; y: r.y; width: r.w; height: r.h
        }
    }

    // The frame's window can open after this one, on a new monitor say. It then
    // lies above and takes the rim's pixels, so this one is opened again.
    readonly property int frameOpened: win.svc.frameOpened
    property bool below: false
    onFrameOpenedChanged: { win.below = true; win.raise(); }
    onRimChanged: win.raise()
    onRevealChanged: win.raise()
    function raise() {
        if (!win.below || win.rim === 0 || win.shown || win.reveal > 0) return;
        win.below = false;
        win.visible = false;
        Qt.callLater(() => win.visible = true);
    }

    // ── geometry ──
    readonly property real liveH: body.item ? body.item.implicitHeight + 2 * win.pad : 120
    readonly property real restH: body.item ? body.item.restHeight + 2 * win.pad : 120
    readonly property real maxH: body.item ? body.item.maxHeight + 2 * win.pad : 120
    // reported after the change settles: the layout reads it back
    function report() { win.ctl.stripLeast = stripView.least; win.ctl.zoneDepth = win.zoneDepth; }
    // the panel's size across the edge, and the window's
    readonly property real depth: win.vertical ? win.cfg.width : win.liveH
    readonly property real room: (win.vertical ? win.cfg.width : Math.max(win.liveH, win.maxH)) + win.cfg.gap + win.rim + 24
    readonly property real length: win.vertical ? win.height : win.width
    onLengthChanged: win.svc.askReserved()
    readonly property var places: win.svc.segmentsOn(win.edge, win.length)
    readonly property var zone: win.places[win.ctl.drawerId] || { pos: 0, len: 0 }   // its strip's
    readonly property real along: win.vertical ? win.restH : win.cfg.width
    property real opened: 0              // how long it was when it opened
    readonly property var panelSpan: Layout.panel(win.zone, win.vertical ? win.liveH : win.cfg.width, win.opened || win.along, win.length)
    // the box it takes on its screen: along its edge, windows keep out of reserved
    // space, and across it only the rim is theirs
    readonly property var place: {
        if (!win.shown) return null;
        const [left, top, right, bottom] = win.svc.reservedOn(win.modelData) || [0, 0, 0, 0], r = hold.r;
        return {
            x: r.x + (win.edge === "right" ? win.modelData.width - right + win.rim - win.width : left - (win.edge === "left" ? win.rim : 0)),
            y: r.y + (win.edge === "bottom" ? win.modelData.height - bottom + win.rim - win.height : top - (win.edge === "top" ? win.rim : 0)),
            w: r.w, h: r.h
        };
    }
    onPlaceChanged: if (win.place) win.ctl.place = win.place
    function box(pos, len, from, size) { return Layout.box(win.edge, pos, len, from, size, win.width, win.height); }

    // ── edge strip ──
    // the visible handle (Strip.qml); while it is on, it is also the whole trigger zone
    readonly property bool strip: win.cfg.strip
    readonly property real zoneDepth: win.strip ? stripView.depth : Math.max(1, win.cfg.hoverThickness)
    onZoneDepthChanged: Qt.callLater(win.report)
    readonly property bool clickOnly: win.strip && win.cfg.stripClick

    // ── open / close ──
    // every part of the input mask counts as inside: a spot that takes the
    // pointer but doesn't count would close the drawer and reopen it in a loop
    readonly property bool pointerIn: panelHover.hovered || trigHover.hovered || holdHover.hovered
    onPointerInChanged: {
        if (win.pointerIn) closeTimer.stop();
        else if (win.shown && win.ctl.mode === "hover" && win.cfg.closeOnLeave) closeTimer.restart();
    }
    // A click inside keeps a drawer opened by hover until a click elsewhere,
    // as one opened by a key is from the start. Not before the press that began
    // it is over.
    readonly property bool leaving: win.shown && win.ctl.inUse && !(win.ctl.mode === "used" && press.active)
    readonly property alias away: away
    ClickAway {
        id: away
        drawer: win
        area: hold
        svc: win.svc
        visible: win.leaving
        onClicked: win.svc.closeInUse("")
    }
    onShownChanged: {
        if (win.shown) { win.opened = body.item ? win.along : 0; opening.restart(); }
        if (win.shown && win.ctl.mode === "key") focusTimer.restart();
        if (!win.shown) closeTimer.stop();
    }
    Timer {
        id: openTimer
        interval: Math.max(0, win.cfg.openDelay)
        onTriggered: if (trigHover.hovered && !win.clickOnly) win.ctl.open(win.screenName, "hover")
    }
    Timer {
        id: closeTimer
        interval: Math.max(0, win.cfg.closeDelay)
        onTriggered: {
            if (!win.pointerIn && win.ctl.mode === "hover" && !(body.item && body.item.busy))
                win.ctl.close();
        }
    }
    // Made while the drawer is open: if the pointer has left meanwhile, this window never
    // sees it leave. One still inside is reported well within this time.
    Timer {
        id: rebuiltTimer
        interval: 600
        onTriggered: if (!win.pointerIn && win.cfg.closeOnLeave) closeTimer.restart()
    }
    Timer { id: focusTimer; interval: 80; onTriggered: if (body.item) body.item.focusInput() }

    // ── the keyboard ──
    // Hyprland gives it to nobody when another window that held it, like the Arrange
    // view or a launcher, closes just as this one opens. So a drawer opened by a key that
    // did not get it lets go and asks again; only while it opens, since later
    // it may be another window's by right.
    property bool letGo: false
    readonly property bool deaf: win.shown && win.ctl.mode === "key" && !scope.Window.active
    Timer { id: opening; interval: 1200 }
    Timer { interval: 150; running: win.deaf && opening.running && !win.letGo; onTriggered: { win.letGo = true; askAgain.start(); } }
    Timer { id: askAgain; interval: 50; onTriggered: win.letGo = false }
    // Inside the window something on the page has it, never just what is around the
    // page: a click beside the field gives it to the window alone, and a name that was being
    // changed takes it along when it goes.
    readonly property bool astray: win.shown && scope.Window.active && body.item !== null
        && win.isAround(scope.Window.activeFocusItem)
    // a list too, when what was in one of its rows is gone: a page whose list has the
    // keyboard by right gives it back to the list
    function isAround(item) {
        return [null, win.contentItem, scope, body, body.item, body.item.view || null].indexOf(item) >= 0
            || item instanceof ListView || item instanceof Loader;
    }
    onAstrayChanged: if (win.astray) Qt.callLater(win.settle)
    function settle() { if (win.astray) body.item.focusInput(); }

    // edge hot zone; keeps its size while open, so a pointer resting on it
    // neither loses the drawer nor triggers it again
    Item {
        id: trigger
        readonly property var r: win.box(win.zone.pos, win.zone.len, 0, win.rim + win.zoneDepth)
        x: trigger.r.x; y: trigger.r.y; width: trigger.r.w; height: trigger.r.h
        HoverHandler {
            id: trigHover
            cursorShape: win.clickOnly && !win.shown ? Qt.PointingHandCursor : Qt.ArrowCursor
            onHoveredChanged: hovered && !win.clickOnly ? openTimer.restart() : openTimer.stop()
        }
        TapHandler {
            enabled: win.strip && !win.shown
            onTapped: win.ctl.open(win.screenName, "hover")
        }
        Strip {
            id: stripView
            onLeastChanged: Qt.callLater(win.report)
            // past the rim, on the screen side of it
            readonly property var r: Layout.box(win.edge, 0, win.zone.len, win.rim, stripView.depth, trigger.width, trigger.height)
            x: stripView.r.x; y: stripView.r.y; width: stripView.r.w; height: stripView.r.h
            visible: win.strip && win.reveal < 0.999
            fade: 1 - win.reveal
            style: win.cfg.stripStyle
            edge: win.edge
            label: win.ctl.label
            showLabel: win.cfg.stripLabel
            filled: win.cfg.stripFill
            calm: win.cfg.stripColor === "ground"
            face: win.ctl.face
            thickness: win.cfg.stripThickness
            hovered: trigHover.hovered
            restOpacity: win.cfg.stripOpacity / 100
        }
    }

    // input area while open: the panel out to the screen edge
    Item {
        id: hold
        readonly property var r: win.box(win.panelSpan.pos, win.panelSpan.len, 0, win.rim + win.cfg.gap + win.depth)
        x: hold.r.x; y: hold.r.y
        width: win.shown ? hold.r.w : 0
        height: win.shown ? hold.r.h : 0
        HoverHandler { id: holdHover }
    }

    Item {
        id: panel
        // slides in from off the screen edge
        readonly property real hidden: -win.depth - 4
        readonly property var r: win.box(win.panelSpan.pos, win.panelSpan.len, panel.hidden + (win.rim + win.cfg.gap - panel.hidden) * win.reveal, win.depth)
        x: panel.r.x; y: panel.r.y; width: panel.r.w; height: panel.r.h
        visible: win.reveal > 0.001

        Plate { anchors.fill: parent; style: win.cfg.stripStyle; part: "panel"; cover: win.cfg.opacity / 100 }
        HoverHandler { id: panelHover }
        FocusScope {
            id: scope
            anchors.fill: parent
            anchors.margins: win.pad
            focus: true
            opacity: win.ctl.covered ? 0.35 : 1
            Behavior on opacity { NumberAnimation { duration: 120 } }
            Keys.onEscapePressed: win.ctl.close()
            // a body taller than the screen scrolls
            Flickable {
                id: scroller
                anchors.fill: parent
                contentHeight: body.height
                interactive: body.height > scroller.height
                boundsBehavior: Flickable.StopAtBounds
                clip: true
            Loader {
                id: body
                width: scroller.width
                height: Math.max(scroller.height, body.item ? body.item.implicitHeight : 0)
                focus: true
                Component.onCompleted: win.ctl.fill(body)
                onStatusChanged: if (body.status === Loader.Error) win.ctl.failed = true
                onLoaded: body.item.live = Qt.binding(() => win.out)
            }
            }
        }
        PlainLabel {
            objectName: "broken"
            anchors.centerIn: parent
            width: scope.width
            visible: win.ctl.failed
            fs: win.cfg.fontSize
            text: "This drawer could not be loaded."
            wrapMode: Text.Wrap
            horizontalAlignment: Text.AlignHCenter
        }
        // A press anywhere inside keeps a hover-opened drawer open. In front of
        // the content, which keeps presses to itself; this lets them through.
        Item {
            anchors.fill: parent
            PointHandler {
                id: press
                acceptedButtons: Qt.AllButtons
                onActiveChanged: {
                    if (!active) return;
                    win.svc.closeInUse(win.ctl.drawerId);     // for that one, a click elsewhere
                    if (win.ctl.covered) win.ctl.toFront();
                    if (win.cfg.pinOnClick && win.ctl.mode === "hover") win.ctl.mode = "used";
                }
            }
        }
    }
}
