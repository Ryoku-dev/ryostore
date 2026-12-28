pragma ComponentBehavior: Bound

import QtQuick
import inir
import inir.services
import inir.modules.shared.background.widgets
import inir.modules.ansi.style
import inir.modules.ansi.modules
import inir.modules.ansi.state

// A desktop widget as ANSi draws it: a pane of the board standing on the wallpaper. With its background off, only the
// cells that hold something keep a ground. A press on its title opens the module with the keys on it.
Item {
    id: root

    required property var widget
    // The module it shows, or "" for a face that draws itself.
    property string module: ""
    // Any other module put in its place by hand.
    readonly property string other: String(root.pick("ansi.module", ""))
    readonly property string shows: ModuleList.has(root.other) ? root.other : root.module
    property string title: ""
    property string status: ""
    property bool raw: false
    property int padX: 1
    default property alias content: drawn.data

    readonly property string size: root.widget.sizeClass
    readonly property bool small: root.size === "small"
    readonly property bool large: root.size === "large"
    readonly property int cols: frame.cols
    readonly property int rows: frame.rows
    // Seen: the desktop under it is on show. Anything that ticks follows this.
    readonly property bool moving: root.widget.powerActive && root.widget.visible && root.widget.motionActive
    readonly property bool plated: root.widget.showBackground !== false
    readonly property bool framed: root.widget.showBorder !== false && Tui.dress("widgets").frame !== "none"
    function pick(key: string, fallback: var): var { return root.widget._readConfigKey(key) ?? fallback }

    // What the shared card decks ask of a face.
    readonly property color ink: Tui.fg
    readonly property color inkSecondary: Tui.dim
    readonly property color accent: Tui.accent
    readonly property string fontMain: Tui.fontFamily
    readonly property real deckInset: root.framed ? Tui.ch : 0
    readonly property real deckCorner: 0

    opacity: root.widget.widgetOpacity * root.widget.dimOpacity

    readonly property bool stacked: root.widget.stacked
    readonly property real slide: root.widget.stackPos

    Item {
        id: page
        width: root.width
        height: root.height
        // A stack turns by whole rows.
        y: Math.round(root.slide * root.height * 0.5 / Tui.ch) * Tui.ch
        opacity: 1 - Math.pow(Math.min(1, Math.abs(root.slide)), 1.5)

        ModuleHost {
            id: frame
            anchors.fill: parent
            module: root.shows
            widget: root.widget
            live: root.moving
            desk: true
            padX: root.padX
            part: "widgets"
            kind: root.framed ? frame.wear.frame : "none"
            ground: root.plated
            groundColor: Tui.deskGround
            focused: root.widget.stackDropHint
            raw: root.raw
            title: !root.framed ? "" : root.shows.length > 0 ? frame.named : root.title
            status: !root.framed ? "" : root.shows.length > 0 ? frame.said : root.status
            // What a face draws by itself.
            Item { id: drawn; anchors.fill: parent; visible: root.shows.length === 0 }
        }
        THand {
            visible: root.framed && root.shows.length > 0 && !GlobalStates.widgetEditMode && !GlobalStates.screenLocked
            width: parent.width
            height: Tui.ch
            Accessible.role: Accessible.Button
            Accessible.name: frame.title
            onClicked: AnsiState.show("pane", root.shows, root.widget.outputName, root.mapToItem(null, root.width / 2, 0).x, AnsiState.edge)
        }
        Loader {
            anchors.fill: parent
            active: !root.plated
            sourceComponent: TBacked { from: frame; ground: Tui.deskGround; offset: frame.slack; rim: root.framed ? 1 : 0 }
        }
    }

    // The wheel over a stack turns one page for each gesture; the page that comes waits for the wheel to go quiet.
    readonly property bool turning: root.stacked && root.widget.stackShown
    property real travel: 0
    onTurningChanged: { root.travel = 0; if (root.turning) hold.restart() }
    Timer { id: hold; interval: 360 }
    Timer { id: rest; interval: 260; onTriggered: root.travel = 0 }
    WheelHandler {
        enabled: root.turning
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        onWheel: event => {
            if (hold.running) { hold.restart(); return }
            root.travel += event.angleDelta.y
            rest.restart()
            if (Math.abs(root.travel) < 120) return
            const by = root.travel < 0 ? 1 : -1
            root.travel = 0
            hold.restart()
            DesktopWidgetStacks.step(root.widget.outputName, root.widget.stack.id, by)
        }
    }
    HoverHandler { id: over; enabled: root.stacked }
    readonly property bool held: root.turning && (over.hovered || root.widget.containsPress)
    onHeldChanged: if (root.stacked) DesktopWidgetStacks.setHovered(root.widget.stack.id, root.held)
}
