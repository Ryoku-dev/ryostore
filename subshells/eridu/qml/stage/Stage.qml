import QtQuick
import Quickshell
import Quickshell.Wayland
import Ryoku.Ui.Singletons
import shell.services as Ryoku
import "../kit"

// The agent's side of the screen. It reserves its own width, so windows tile beside the agent on every compositor.
PanelWindow {
    id: win
    required property var modelData
    readonly property string output: modelData?.name ?? ""
    readonly property real wide: Math.round(Math.min((modelData?.width ?? 1920) * 0.36, Look.px(({ slim: 400, normal: 480, wide: 570 })[Prefs.width] || 480)))
    // how far hair, tails and knives reach over the windows; only `touch` takes clicks. A pose grows with the screen's height, not with `wide`.
    readonly property real over: Math.round(agent.poses ? Math.min((modelData?.width ?? 1920) - wide, (Agents.current.reach ?? 1.3) / agent.zoom * height - wide / 2) : wide * 0.26)

    screen: modelData
    color: "transparent"
    anchors { left: true; top: true; bottom: true }
    implicitWidth: wide + over
    // under Eridu's own bar the stage keeps its full height, whatever the dock reserves; under another bar it steps aside
    readonly property bool own: Stagehand.barOn(output)
    exclusionMode: own ? ExclusionMode.Ignore : ExclusionMode.Normal
    exclusiveZone: own ? -1 : keeps
    // a little more than its width, so the leaning edge does not cut the first letters of a window
    readonly property int keeps: Math.round(wide * (agent.poses ? 1.2 : 1.07))
    margins.top: own && Prefs.bar !== "auto" ? Look.px(54) : 0
    Reserve { screen: win.modelData; tall: win.own ? win.keeps : 0 }
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.namespace: "eridu-stage"
    mask: Region { item: touch }

    Component.onCompleted: Stagehand.setStage(output, wide)
    onWideChanged: Stagehand.setStage(output, wide)
    Component.onDestruction: Stagehand.setStage(output, 0)

    // ---- workspaces turn the agent
    readonly property var spaces: Stagehand.spacesOn(output)
    readonly property int spot: Math.max(0, spaces.findIndex(w => w.active))
    readonly property string spotId: spaces[spot]?.id ?? ""
    property string lastId: ""
    property int lastSpot: 0
    property int way: 1
    property bool turning: false
    onSpotIdChanged: Qt.callLater(win.moved)
    function moved() {
        if (win.spotId === win.lastId) return;
        const first = win.lastId === "";
        win.way = win.spot >= win.lastSpot ? 1 : -1;
        win.lastId = win.spotId;
        win.lastSpot = win.spot;
        film.at = win.spot;
        if (first || !Prefs.spin || Look.still) return;
        agent.wish = {};
        if (agent.poses) { agent.next(); return }
        agent.play(win.way > 0 ? "spinL" : "spinR");
        whirl.restart();
    }
    readonly property bool asleep: Ryoku.Presence.dark || Wm.outputHasFullscreen(win.output)
    readonly property var here: spaces.find(w => w.active) ?? null
    property bool busySpace: false
    // Locked, they stand behind the windows: same size and place, what reaches further ends where the first window begins.
    // niri does not say where that is: a lone column stands in the middle of the free space, more of them begin beside the strip.
    // ponytail: two narrow columns that do not fill the space may stand further right; exact once niri names a tile's place.
    readonly property bool behind: Prefs.inside && busySpace
    readonly property real firstWindow: {
        const least = keeps + Prefs.gap, left = modelData?.x ?? 0;
        const tiled = Wm.windowsOnWorkspace(here?.id ?? "").filter(w => !w.floating && w.width > 0);
        const at = tiled.filter(w => w.x - left >= keeps).map(w => w.x - left);
        if (at.length) return Math.min(...at);
        // one column: all as wide, and together no taller than the screen
        const lone = Prefs.centred && tiled.length > 0 && tiled.every(w => w.width === tiled[0].width) && tiled.reduce((sum, w) => sum + w.height, 0) <= (modelData?.height ?? 0);
        return lone ? Math.max(least, (keeps + (modelData?.width ?? 0) - tiled[0].width) / 2) : least;
    }
    property real edge: behind ? Math.min(width, firstWindow) : width
    Behavior on edge { NumberAnimation { duration: Look.ms(320); easing.type: Easing.OutCubic } }
    onHereChanged: if (here) busySpace = here.occupied === true      // between two workspaces there can be a moment with none

    // ---- backdrop: a leaning black panel with the agent's name crawling over it
    Item {
        id: ground
        width: win.wide * 1.6; height: win.height * 1.4
        anchors.verticalCenter: parent.verticalCenter
        x: win.wide * 0.88 - width
        rotation: 11; antialiasing: true; clip: true
        Rectangle { anchors.fill: parent; color: Look.void_ }
        Backdrop {
            anchors.fill: parent
            visible: Prefs.crawl
            word: Agents.current.full.toUpperCase()
            rows: 5; size: 230; tilt: -25; running: false; at: agent.clock * 14
            tone: Look.blend(Look.void_, Look.paper, 0.10)
        }
        Rectangle { width: Look.px(5); height: parent.height; color: Look.rim; anchors.right: parent.right }
    }
    Film {
        id: film
        height: parent.height; width: win.wide * 0.56
        x: (win.wide - width) / 2 - win.wide * 0.02
        element: Agents.current.element
        names: win.spaces.map(w => String(w.index ?? w.name))
        Behavior on at { NumberAnimation { duration: Look.ms(720); easing.type: Easing.BezierSpline; easing.bezierCurve: [0.3, 1.25, 0.4, 1, 1, 1] } }
    }
    // dusk at their feet, cut along the same leaning edge as the black panel
    Item {
        visible: Look.dark
        x: ground.x; y: ground.y; width: ground.width; height: ground.height
        rotation: ground.rotation; antialiasing: true; clip: true
        Rectangle {
            readonly property real turn: ground.rotation * Math.PI / 180
            readonly property real dx: win.wide * 0.32
            readonly property real dy: win.height * 0.33
            width: win.wide * 2; height: win.height * 0.34; rotation: -ground.rotation
            x: parent.width / 2 + dx * Math.cos(turn) + dy * Math.sin(turn) - width / 2
            y: parent.height / 2 - dx * Math.sin(turn) + dy * Math.cos(turn) - height / 2
            gradient: Gradient { GradientStop { position: 0; color: "transparent" } GradientStop { position: 1; color: "#8C000000" } }
        }
    }

    // ---- the floor under them
    Rectangle {
        id: floor
        width: win.wide * 0.6; height: width; radius: width / 2
        x: (win.wide - width) / 2; y: win.height * agentBox.floorAt - height * 0.52
        visible: agent.ready && !agent.poses && Prefs.pose === "full"
        color: "#90000000"
        border.width: Look.px(7); border.color: Look.voltA
        Rectangle { anchors.centerIn: parent; width: parent.width * 0.78; height: width; radius: width / 2; color: "transparent"; border.width: Look.px(3); border.color: "#60ffffff" }
        transform: Scale { origin.x: floor.width / 2; origin.y: floor.height / 2; xScale: 1 + 0.14 * Math.sin(Math.PI * whirl.t); yScale: xScale * 0.17 }
    }

    // the lock cuts them at the first window's edge, so they stand behind it
    Item {
        width: win.edge; height: win.height
        clip: width < win.width
        Whirl { id: far; anchors.fill: agentBox; t: whirl.t; way: win.way }
        Item {
            id: agentBox
            readonly property real floorAt: 0.925
            x: agent.poses ? 0 : -win.over; width: win.wide + win.over * (agent.poses ? 1 : 2); height: win.height
            Agent {
                id: agent
                anchors.fill: parent
                dir: Agents.dirOf(Prefs.agent)
                accent: Agents.accent
                running: win.visible && !win.asleep && !Look.still
                turn: 0
                mid: win.wide / 2 - agentBox.x
                zoom: Prefs.pose === "close" ? 1.2 : 1.5
                fps: Ryoku.Perf.onBattery || Ryoku.Perf.saver ? Math.min(20, Prefs.fps) : Prefs.fps
                lively: grip.pressed || spring.running || whirl.running || flash > 0
                // full: the whole figure stands on the floor ring; close: from the thighs up, as on the agent screen
                readonly property real tall: Prefs.pose === "close" ? 112 : Math.max(205, (info?.height ?? 0) * 1.16)
                distance: tall / 2 / Math.tan(fov * Math.PI / 360)
                frameY: Prefs.pose === "close" ? (info?.height ?? 190) - tall * 0.40 : tall * (0.5 - (1 - agentBox.floorAt))
                onReadyChanged: if (ready) { flash = 1; if (Look.still) step(0.03); else Qt.callLater(win.greet) }      // a moment later, when it is known that they have poses of their own
                onFinished: c => { if (c === "hello") agent.wish = {} }
            }
        }
        Whirl { id: near; anchors.fill: agentBox; t: whirl.t; way: win.way; front: true }
    }
    NumberAnimation {
        id: whirl
        property real t: 1
        target: whirl; property: "t"; from: 0; to: 1; duration: 1050
    }

    // ---- where they look: the pointer, wherever it is on this screen; where the compositor keeps that to itself, only while it is over the stage
    HoverHandler { id: near_; onPointChanged: if (Prefs.gaze) win.watch() }
    Connections {
        target: Pointing
        function onMoved(output, x, y) {
            if (output === win.output && Prefs.gaze) agent.point = Qt.vector2d(x * win.modelData.width, y * win.modelData.height - win.modelData.height + win.height);
        }
    }
    Connections { target: Prefs; function onGazeChanged() { agent.point = null; win.watch() } }
    onBusySpaceChanged: win.watch()
    function watch() {
        if (!Prefs.gaze) { agent.gaze = Qt.vector2d(0, 0); return }
        if (near_.hovered) {
            const p = near_.point.position;
            if (!Pointing.live) agent.point = Qt.vector2d(p.x, p.y);
            agent.gaze = Qt.vector2d(Math.max(-1, Math.min(1, (p.x - win.wide / 2) / (win.wide * 0.5))), Math.max(-1, Math.min(1, (win.height * 0.2 - p.y) / (win.height * 0.5))));
        } else agent.gaze = agent.poses ? Qt.vector2d(0, 0) : Qt.vector2d(win.busySpace ? 0.3 : -0.15, 0);
    }
    // at rest they stand a little open to the windows, so tails and long hair show
    readonly property real front: !Prefs.gaze || !agent.ready || agent.poses ? 0 : busySpace ? 20 : 9
    onFrontChanged: { spring.to = front; if (!grip.pressed) spring.restart() }      // set here: a bound target is still the old one at this moment
    Connections { target: near_; function onHoveredChanged() { win.watch() } }
    Timer {
        running: agent.running && agent.ready && !Look.calm; repeat: true; interval: 16000
        onTriggered: {
            interval = 14000 + Math.random() * 26000;
            if (!agent.poses && !agent.now && !near_.hovered) agent.play("look");
        }
    }

    // ---- hands on: drag to turn them, click to say hello, right click for the roster
    Item { id: touch; width: win.wide; height: win.height }
    MouseArea {
        id: grip
        anchors.fill: touch
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        property real fromX: 0
        property real fromTurn: 0
        property bool dragged: false
        onPressed: m => { spring.stop(); fromX = m.x; fromTurn = agent.turn; dragged = false }
        onPositionChanged: m => { if (Math.abs(m.x - fromX) > 6) dragged = true; if (dragged) agent.turn = fromTurn + (m.x - fromX) * 0.7 }
        onReleased: m => {
            if (dragged) { agent.turn = ((agent.turn + 180) % 360 + 360) % 360 - 180; spring.restart() }
            else if (m.button === Qt.RightButton || !Agents.has) Stagehand.openSelect(win.output);
            else win.greet();
            if (!dragged && agent.turn !== spring.to) spring.restart();       // the press stopped it halfway
        }
    }
    SpringAnimation { id: spring; target: agent; property: "turn"; to: 0; spring: 1.6; damping: 0.16; epsilon: 0.2 }
    function greet() {
        if (agent.poses) {
            agent.wish = {};         // the smile that was asked of whoever stood here before
            if (Prefs.talk) words.say(Agents.current.line);
            agent.next();
            return;
        }
        agent.wish = { smile: 1, open: 0.25 };
        agent.play("hello");
        if (Prefs.talk) words.say(Agents.current.line);
    }
    Connections { target: Stagehand; function onCue(clip) { if (clip === "hello" || agent.poses) win.greet(); else agent.play(clip) } }

    // the terminal greeting's picture follows the agent; one screen draws it, out of sight
    Loader { active: Prefs.terminal && Quickshell.screens[0]?.name === win.output; x: -2000; source: "TerminalCard.qml" }

    // ---- words at the foot of the stage
    Column {
        id: foot
        x: Look.px(20); width: win.wide - Look.px(40)
        anchors { bottom: parent.bottom; bottomMargin: Look.px(18) }
        spacing: Look.px(8)
        Line {
            id: words
            width: parent.width
            who: Agents.current.name
        }
        Plate {
            width: parent.width
            visible: Agents.has && !Agents.busy
            open: near_.hovered
            onSwitchAsked: Stagehand.openSelect(win.output)
            onHelloAsked: win.greet()
            onPoseAsked: Prefs.set("pose", Prefs.pose === "full" ? "close" : "full")
            onLockAsked: Prefs.set("inside", !Prefs.inside)
        }
    }
    Arrival { x: 0; width: win.wide; height: win.height; visible: Agents.known && (!Agents.has || Agents.busy !== ""); onPickAsked: Stagehand.openSelect(win.output) }
}
