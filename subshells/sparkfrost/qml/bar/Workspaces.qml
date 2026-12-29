pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Shapes
import Quickshell
import "../common"
import "../services"

// Workspaces, in two looks. The bar style picks one; Settings → Bar →
// Workspaces can choose either for every style.
//
// "stars": a constellation on a thread of light. An empty workspace is a
// small diamond; one with windows is a four-point star with a soft halo,
// with a dot under it for each window (or its program's icon instead of the
// star). The one in front is the Terminal star's little sister, in the same
// colours: a ring of fine dots, a thin ring with its windows riding round
// it, a crescent turning inside and a gold star in the middle. Switching
// glides the whole ring to the new workspace with a comet's tail along the
// thread, and the new star flares up. Now and then a light travels along
// the thread, the stars twinkle, and the thread glows on the beat of what
// plays.
//
// "tabs": numerals, as on the game's tab bars. The one in front sits in a
// frame with cut corners and a khaki diamond under it; frame and diamond
// glide from tab to tab, and a sheen crosses the frame now and then.
//
// Everything that moves runs on the ambient clock and stops in game mode.
Item {
    id: root

    property var screen: null
    property string look: "stars"
    // Where the diamond under the active tab sits, in this item's coordinates.
    property real markerY: root.height + 4
    // For a short bar (the crystal shards): the window dots go above the
    // stars, so the thread can sit in the middle.
    property bool compact: false
    // How wide the row may get. Past it the numbers go by like a tape: as
    // many as fit, with the one in front always among them.
    property real maxWidth: 1e6
    readonly property int fit: Math.max(3, Math.floor(root.maxWidth / root.step))
    property int first: 0
    readonly property bool before: root.first > 0
    property bool after: false
    onFitChanged: root.rebuild()
    // The tape sliding to its new place, in slots.
    property real slip: 0
    NumberAnimation {
        id: slide
        target: root
        property: "slip"
        to: 0
        duration: Math.round(320 * Theme.k)
        easing.type: Easing.OutCubic
    }

    readonly property string shape: Settings.o.wsLook === "stars" || Settings.o.wsLook === "tabs" ? Settings.o.wsLook : root.look
    readonly property bool tabs: root.shape === "tabs"

    // The compositor's workspaces, whichever compositor it is (Compositor.qml):
    // each screen's own where workspaces belong to an output (niri), all of
    // them where they are shared (Hyprland, Sway).
    readonly property string output: root.screen?.name ?? Compositor.focusedOutput
    readonly property var spaces: Compositor.workspacesOn(root.output).filter(w => w.index > 0)
    readonly property int activeIndex: Compositor.activeOn(root.output)?.index ?? 1

    // The slots the bar shows, in order. Numbered workspaces (Hyprland, Sway,
    // Ryoku's fixed model) show 1..n with the empty ones filled in, at least
    // Settings → Bar → Workspaces → How many; otherwise (niri) exactly the
    // list the compositor keeps. Rebuilt only when what it shows changes (a
    // window retitling changes nothing here), like Ryoku's own bars.
    property var slots: []
    property string signature: ""
    function rebuild() {
        let list;
        if (Compositor.fixed) {
            const byIndex = {};
            let max = 0;
            for (const w of root.spaces) {
                if (byIndex[w.index] === undefined)
                    byIndex[w.index] = w;
                max = Math.max(max, w.index);
            }
            const n = Math.max(Math.max(1, Math.min(10, Settings.o.wsMin)), max, root.activeIndex);
            list = [];
            for (let i = 1; i <= n; i++)
                list.push(byIndex[i] ?? {
                    index: i,
                    empty: true,
                    windows: 0,
                    urgent: false,
                    apps: []
                });
        } else {
            list = root.spaces.slice().sort((a, b) => a.index - b.index);
        }
        root.highest = list.reduce((m, w) => Math.max(m, w.index), 1);
        const total = list.length, room = Math.min(total, root.fit), was = root.first;
        const at = Math.max(0, list.findIndex(w => w.index === root.activeIndex));
        // One neighbour stays in sight on either side where there is one.
        const edge = room > 3 ? 1 : 0;
        let from = Math.max(at - room + 1 + edge, Math.min(was, at - edge));
        from = Math.max(0, Math.min(total - room, from));
        root.first = from;
        root.after = from + room < total;
        list = list.slice(from, from + room);
        if (from !== was && root.signature !== "" && Theme.k > 0) {
            root.slip = Math.max(-1, Math.min(1, from - was));
            slide.restart();
        }
        const sig = list.map(w => [w.id ?? "", w.index, w.empty ? 0 : 1, w.windows, w.urgent ? 1 : 0, (w.apps || []).join(",")].join(":")).join("|");
        if (sig !== root.signature) {
            root.signature = sig;
            root.slots = list;
        }
    }
    onSpacesChanged: root.rebuild()
    onActiveIndexChanged: root.rebuild()
    Connections {
        target: Settings.o
        function onWsMinChanged() {
            root.rebuild();
        }
    }
    // Ryoku says a moment after the start that its workspaces are numbered.
    Connections {
        target: Compositor
        function onFixedChanged() {
            root.rebuild();
        }
    }
    readonly property int count: Math.max(1, root.slots.length)
    // Where the workspace in front sits among the slots.
    readonly property int activeSlot: Math.max(0, root.slots.findIndex(w => w.index === root.activeIndex))
    readonly property bool numerals: Settings.o.wsNumbers && Settings.o.wsNumerals !== "none"
    readonly property bool windowDots: Settings.o.wsWindows
    readonly property bool apps: Settings.o.wsApps
    // The highest number there is; three signs want a wider place.
    property int highest: 1
    readonly property bool wide: root.numerals && ((Settings.o.wsNumerals === "kanji" && root.highest > 20) || (Settings.o.wsNumerals === "roman" && root.highest > 12))
    readonly property int step: (root.tabs ? (root.apps ? 50 : 36) : 30) + (root.wide ? (root.tabs ? 12 : 6) : 0)
    readonly property real lineY: root.tabs ? root.height / 2 : (root.compact && root.windowDots ? 19 : 15)
    readonly property real labelY: root.lineY + (Settings.o.wsNumerals === "kanji" ? 9 : 10)
    // With numbers under the stars the dots go above, clear of the snow.
    readonly property bool dotsAbove: root.compact || root.numerals
    readonly property real dotsY: root.dotsAbove ? root.lineY - 11 : root.lineY + 13

    readonly property bool alive: root.visible && Theme.live && !ShellState.coveredOutputs.includes(root.Screen.name)
    readonly property real auroraT: Settings.o.starLook === "aurora" ? Math.floor(AmbientClock.t * 2) / 2 : 0
    readonly property var tone: Settings.o.starLook === "aurora" ? StarTones.aurora(root.auroraT) : StarTones.of(Settings.o.starLook)
    readonly property real glowK: Math.max(0, Math.min(1, Settings.o.starGlow / 100))
    readonly property real speedK: Math.max(0.1, Settings.o.starSpeed / 100)
    property real phase: 0
    property real lastT: -1
    // The stars twinkle over seconds: thirty steps in each look the same as
    // sixty, for half the work.
    readonly property real slowPhase: Math.floor(root.phase * 30) / 30
    readonly property real breath: 0.8 + 0.2 * Math.sin(root.phase * 2 * Math.PI / 3.6)
    readonly property bool listening: root.alive && Settings.o.wsMusic && Media.playing
    property real beat: 0

    function iconOf(appId) {
        if (!appId)
            return "";
        try {
            const entry = DesktopEntries.heuristicLookup(appId);
            const path = Quickshell.iconPath(entry?.icon ?? appId, true);
            if (path)
                return path;
        } catch (e) {}
        try {
            return Quickshell.iconPath(String(appId).toLowerCase(), true) || "";
        } catch (e) {
            return "";
        }
    }

    implicitWidth: root.count * root.step
    implicitHeight: root.tabs ? 36 : (root.compact ? root.lineY + (root.numerals ? 22 : 12) : (root.numerals ? (root.windowDots ? 44 : 40) : (root.windowDots ? 32 : 30)))

    onAliveChanged: {
        AmbientClock.hold(root, root.alive);
        root.lastT = -1;
    }
    onListeningChanged: {
        Cava.watch(root.listening);
        if (!root.listening)
            root.beat = 0;
    }
    Component.onCompleted: {
        root.rebuild();
        AmbientClock.hold(root, root.alive);
        if (root.listening)
            Cava.watch(true);
    }
    Component.onDestruction: {
        AmbientClock.hold(root, false);
        if (root.listening)
            Cava.watch(false);
    }
    Connections {
        target: AmbientClock
        enabled: root.alive

        function onTChanged() {
            const t = AmbientClock.t;
            let dt = root.lastT < 0 ? 0 : t - root.lastT;
            if (dt < 0)
                dt += 3600;
            root.lastT = t;
            root.phase = (root.phase + Math.min(0.25, dt) * root.speedK) % 3600;
            if (root.listening) {
                const l = Cava.levels;
                const n = Math.min(4, l.length);
                let bass = 0;
                for (let i = 0; i < n; i++)
                    bass += l[i];
                bass = n > 0 ? bass / n : 0;
                root.beat = Math.max(bass, root.beat * 0.8);
            }
        }
    }

    // Where the ring (or the frame) was when the workspace changed: the
    // comet's tail runs from there to wherever the ring is now.
    property real trailFrom: 0
    onActiveSlotChanged: {
        root.trailFrom = mark.x + mark.width / 2;
        if (Settings.o.wsTrail && Theme.k > 0) {
            trailFade.restart();
            ignite.restart();
        }
    }

    // ── The thread linking the stars.
    Item {
        id: thread
        z: -3
        visible: !root.tabs
        x: root.step / 2
        width: (root.count - 1) * root.step
        y: root.lineY
        height: 1

        Rectangle {
            anchors.fill: parent
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop {
                    position: 0
                    color: Theme.alpha(Theme.text1, 0.14)
                }
                GradientStop {
                    position: Math.max(0, Math.min(1, root.activeSlot / Math.max(1, root.count - 1)))
                    color: Theme.alpha(root.tone.ring, 0.6)
                }
                GradientStop {
                    position: 1
                    color: Theme.alpha(Theme.text1, 0.14)
                }
            }
        }
        // The thread glows on the beat.
        Rectangle {
            visible: root.beat > 0.02
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width
            height: 5
            opacity: Math.min(0.8, root.beat * 0.9)
            gradient: Gradient {
                GradientStop {
                    position: 0
                    color: "transparent"
                }
                GradientStop {
                    position: 0.5
                    color: Theme.alpha(root.tone.glow, 0.55)
                }
                GradientStop {
                    position: 1
                    color: "transparent"
                }
            }
        }
        // A light travelling along it: four seconds across, three at rest.
        Item {
            visible: Settings.o.wsFlow
            x: 0
            y: -2
            width: parent.width
            height: 5
            clip: true

            Rectangle {
                readonly property real u: root.phase % 7 / 7
                width: 48
                height: 1
                y: 2
                x: u < 4 / 7 ? -width + (parent.width + width) * (u * 7 / 4) : parent.width + 4
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop {
                        position: 0
                        color: "transparent"
                    }
                    GradientStop {
                        position: 0.75
                        color: Theme.alpha(root.tone.core, 0.95)
                    }
                    GradientStop {
                        position: 1
                        color: "transparent"
                    }
                }
            }
        }
    }

    // The comet's tail after a switch, from the old place to the ring.
    Rectangle {
        id: trail
        z: -2
        readonly property real head: mark.x + mark.width / 2
        readonly property bool toRight: trail.head >= root.trailFrom
        x: Math.min(root.trailFrom, trail.head)
        width: Math.abs(trail.head - root.trailFrom)
        y: root.tabs ? root.markerY - 1 : root.lineY - 1
        height: 3
        radius: 1.5
        opacity: 0
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop {
                position: 0
                color: trail.toRight ? "transparent" : Theme.alpha(root.tabs ? Theme.khaki : root.tone.core, 0.95)
            }
            GradientStop {
                position: 1
                color: trail.toRight ? Theme.alpha(root.tabs ? Theme.khaki : root.tone.core, 0.95) : "transparent"
            }
        }
    }
    SequentialAnimation {
        id: trailFade

        NumberAnimation {
            property: "opacity"
            target: trail
            from: 0.9
            to: 0.9
            duration: Math.round(380 * Theme.k)
        }
        NumberAnimation {
            property: "opacity"
            target: trail
            from: 0.9
            to: 0
            duration: Math.round(420 * Theme.k)
            easing.type: Easing.OutCubic
        }
    }

    // ── One workspace each.
    Repeater {
        model: root.count

        delegate: Item {
            id: ws
            required property int index
            readonly property var slot: root.slots[ws.index] ?? ({
                    index: ws.index + 1,
                    empty: true,
                    windows: 0,
                    urgent: false,
                    apps: []
                })
            readonly property int wsId: ws.slot.index
            readonly property bool active: ws.index === root.activeSlot
            readonly property var space: ws.slot.empty ? null : ws.slot
            readonly property int windows: ws.space ? ws.space.windows : 0
            readonly property bool used: ws.space !== null && ws.windows !== 0
            readonly property bool urgent: ws.space?.urgent ?? false
            readonly property string icon: root.apps && ws.space && ws.space.apps.length > 0 ? root.iconOf(ws.space.apps[0]) : ""
            readonly property real twinkle: Settings.o.wsTwinkle ? 0.7 + 0.3 * Math.sin(root.slowPhase * (0.8 + ws.index * 0.37 % 1) + ws.index * 1.7) : 1

            // Coming in or going out at an end it fades, and the last one
            // before more is dimmer.
            readonly property real place: ws.index + root.slip
            readonly property bool hint: !ws.active && ((ws.index === 0 && root.before) || (ws.index === root.count - 1 && root.after))
            x: ws.place * root.step
            opacity: Math.max(0, 1 - Math.max(0, -ws.place, ws.place - root.count + 1)) * (ws.hint ? 0.45 : 1)
            width: root.step
            height: root.height
            activeFocusOnTab: true
            Accessible.role: Accessible.Button
            Accessible.name: I18n.t("workspace") + " " + ws.wsId
            Keys.onReturnPressed: Compositor.focusWorkspace(ws.slot)

            // ── Stars
            Item {
                visible: !root.tabs
                anchors.horizontalCenter: parent.horizontalCenter
                y: root.lineY - 12
                width: 24
                height: 24

                // Empty: a small diamond.
                Rectangle {
                    visible: !ws.used && !ws.active
                    anchors.centerIn: parent
                    width: mouse.containsMouse ? 7 : 5
                    height: width
                    rotation: 45
                    antialiasing: true
                    color: mouse.containsMouse ? Theme.alpha(Theme.text1, 0.25) : "transparent"
                    border.width: 1
                    border.color: Theme.alpha(Theme.text1, mouse.containsMouse ? 0.75 : 0.34)
                    opacity: ws.twinkle
                }
                // With windows: a star with a soft halo, or its program's icon.
                Glow {
                    visible: ws.used && !ws.active
                    anchors.centerIn: parent
                    width: 20
                    height: 20
                    color: Theme.text1
                    strength: 0.28 * Math.max(0.3, root.glowK)
                    opacity: ws.twinkle
                }
                Star {
                    visible: ws.used && !ws.active && ws.icon === ""
                    anchors.centerIn: parent
                    size: mouse.containsMouse ? 12 : 9.5
                    stretchY: 1.15
                    color: Theme.alpha(Theme.text1, 0.95)
                    opacity: 0.55 + 0.45 * ws.twinkle

                    Behavior on size {
                        NumberAnimation {
                            duration: Theme.t200
                            easing.type: Easing.OutCubic
                        }
                    }
                }
                Image {
                    visible: ws.used && !ws.active && ws.icon !== ""
                    anchors.centerIn: parent
                    width: mouse.containsMouse ? 17 : 15
                    height: width
                    source: ws.icon
                    sourceSize.width: 32
                    sourceSize.height: 32
                    asynchronous: true
                    smooth: true
                    opacity: 0.7 + 0.3 * ws.twinkle
                }
                // A window asking for attention: a red ring that pulses
                // (1.04 s) on the shared ambient clock. An endless animation
                // would keep the bar drawing at the screen's full rate for
                // as long as the window waits.
                Rectangle {
                    id: alarm
                    visible: ws.urgent && !ws.active
                    anchors.centerIn: parent
                    width: 17
                    height: 17
                    radius: 8.5
                    color: Theme.alpha(Theme.critical, 0.12)
                    border.width: 1
                    border.color: Theme.critical
                    opacity: alarm.visible && root.alive ? 0.6 + 0.4 * Math.cos(AmbientClock.t * Math.PI / 0.52) : 1
                }
            }
            Txt {
                visible: !root.tabs && root.numerals
                anchors.horizontalCenter: parent.horizontalCenter
                y: root.labelY
                text: Figures.workspace(ws.wsId)
                font.pixelSize: Settings.o.wsNumerals === "kanji" ? 11 : 10
                weight: ws.active || ws.used ? Font.DemiBold : Font.Medium
                color: ws.active ? (Theme.light ? Theme.gold : root.tone.mid) : (ws.used ? Theme.text1 : Theme.alpha(Theme.text1, 0.68))
                // Clear of the ice, the rain and the snow behind it.
                style: Text.Outline
                styleColor: Theme.alpha(Theme.deepest, 0.75)
            }
            Row {
                visible: !root.tabs && root.windowDots && ws.windows > 0 && !(root.dotsAbove && ws.active)
                anchors.horizontalCenter: parent.horizontalCenter
                y: root.dotsY
                spacing: 2

                Repeater {
                    model: Math.min(5, Math.max(0, ws.windows))

                    Rectangle {
                        width: 2
                        height: 2
                        radius: 1
                        color: ws.active ? root.tone.ring : Theme.alpha(Theme.text2, 0.75)
                    }
                }
            }

            // ── Tabs
            Shape {
                visible: root.tabs && mouse.containsMouse && !ws.active
                anchors.centerIn: parent
                width: root.step - 6
                height: 28
                preferredRendererType: Shape.CurveRenderer

                ShapePath {
                    strokeColor: Theme.hoverEdge
                    strokeWidth: 1
                    fillColor: Theme.alpha(Theme.lift, 0.35)
                    joinStyle: ShapePath.MiterJoin
                    PathSvg {
                        readonly property real w: root.step - 6
                        path: "M4 0.5H" + (w - 4) + "L" + (w - 0.5) + " 4V24L" + (w - 4) + " 27.5H4L0.5 24V4Z"
                    }
                }
            }
            Row {
                visible: root.tabs
                anchors.centerIn: parent
                anchors.verticalCenterOffset: root.windowDots && ws.windows > 0 ? -2 : 0
                spacing: 5

                Image {
                    visible: ws.icon !== ""
                    anchors.verticalCenter: parent.verticalCenter
                    width: 16
                    height: 16
                    source: ws.icon
                    sourceSize.width: 32
                    sourceSize.height: 32
                    asynchronous: true
                    smooth: true
                }
                Txt {
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.numerals ? Figures.workspace(ws.wsId) : (ws.icon === "" ? "◆" : "")
                    font.pixelSize: root.numerals ? (root.wide ? 12 : (Settings.o.wsNumerals === "kanji" && ws.wsId > 10 ? 13 : 14)) : 8
                    weight: ws.active ? Font.DemiBold : Font.Medium
                    color: ws.urgent && !ws.active ? Theme.critical : (ws.active ? Theme.select : (ws.used ? Theme.text1 : Theme.alpha(Theme.text1, 0.62)))
                }
            }
            Row {
                visible: root.tabs && root.windowDots && ws.windows > 0
                anchors.horizontalCenter: parent.horizontalCenter
                y: parent.height / 2 + 9
                spacing: 2

                Repeater {
                    model: Math.min(5, Math.max(0, ws.windows))

                    Rectangle {
                        width: 2
                        height: 2
                        radius: 1
                        color: ws.active ? Theme.khaki : Theme.alpha(Theme.text2, 0.7)
                    }
                }
            }

            MouseArea {
                id: mouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: Compositor.focusWorkspace(ws.slot)
            }
        }
    }

    // ── The workspace in front: one mark that glides from place to place.
    Item {
        id: mark
        z: -1
        readonly property int slot: Math.max(0, Math.min(root.count - 1, root.activeSlot))
        x: mark.slot * root.step + (root.step - mark.width) / 2
        y: root.tabs ? (root.height - mark.height) / 2 : root.lineY - mark.height / 2
        width: root.tabs ? root.step - 4 : 30
        height: root.tabs ? 30 : 30

        Behavior on x {
            enabled: Theme.k > 0
            NumberAnimation {
                duration: Math.round(420 * Theme.k)
                easing.type: Easing.OutCubic
            }
        }

        readonly property var space: root.slots[root.activeSlot] && !root.slots[root.activeSlot].empty ? root.slots[root.activeSlot] : null
        readonly property int windows: mark.space ? Math.max(0, mark.space.windows) : 0
        readonly property string icon: root.apps && mark.space && mark.space.apps.length > 0 ? root.iconOf(mark.space.apps[0]) : ""

        // ·· Stars: the Terminal star's little sister.
        Item {
            visible: !root.tabs
            anchors.fill: parent

            Glow {
                anchors.centerIn: parent
                width: 40
                height: 40
                color: root.tone.glow
                strength: 0.5
                core: 0.1
                opacity: Math.min(1, root.glowK * 0.85 * root.breath + root.beat * 0.45)
                scale: 1 + root.beat * 0.25
            }
            // A ring of fine dots, slowly turning.
            Item {
                anchors.centerIn: parent
                width: 28
                height: 28
                rotation: root.phase / 30 * 360 % 360

                Repeater {
                    model: 28

                    Rectangle {
                        required property int index
                        readonly property real a: index / 28 * 2 * Math.PI
                        width: index % 7 === 0 ? 1.6 : 1
                        height: width
                        radius: width / 2
                        x: 14 + 13.5 * Math.cos(a) - width / 2
                        y: 14 + 13.5 * Math.sin(a) - height / 2
                        color: root.tone.ring
                        opacity: index % 7 === 0 ? 0.85 : 0.45
                    }
                }
            }
            // The thin ring, its windows riding round it.
            Rectangle {
                anchors.centerIn: parent
                width: 21
                height: 21
                radius: 10.5
                color: "transparent"
                border.width: 1
                border.color: Theme.alpha(root.tone.ring, 0.62)
            }
            Item {
                anchors.centerIn: parent
                width: 21
                height: 21
                rotation: root.phase / 9 * 360 % 360

                Repeater {
                    model: Math.max(1, Math.min(6, mark.windows))

                    Rectangle {
                        required property int index
                        readonly property real a: index / Math.max(1, Math.min(6, mark.windows)) * 2 * Math.PI - Math.PI / 2
                        width: 3
                        height: 3
                        radius: 1.5
                        x: 10.5 + 10.5 * Math.cos(a) - 1.5
                        y: 10.5 + 10.5 * Math.sin(a) - 1.5
                        color: root.tone.core
                    }
                }
            }
            // A crescent turning the other way.
            Shape {
                anchors.centerIn: parent
                width: 16
                height: 16
                preferredRendererType: Shape.CurveRenderer
                rotation: 360 - root.phase / 11 * 360 % 360

                ShapePath {
                    strokeColor: Theme.alpha(root.tone.ring, 0.75)
                    strokeWidth: 1.1
                    fillColor: "transparent"
                    capStyle: ShapePath.RoundCap
                    PathSvg {
                        path: "M 8 1.5 A 6.5 6.5 0 0 1 14.5 8 M 8 14.5 A 6.5 6.5 0 0 1 2.4 11.3"
                    }
                }
            }
            Item {
                id: heart
                anchors.centerIn: parent
                width: 18
                height: 18

                StarGlyph {
                    visible: mark.icon === ""
                    anchors.centerIn: parent
                    size: 12.5
                    stretchY: 1.3
                    tone: root.tone
                    tails: false
                    streaks: false
                    core: 0.8 + 0.2 * root.breath
                    scale: 1 + root.beat * 0.1
                }
                Image {
                    visible: mark.icon !== ""
                    anchors.centerIn: parent
                    width: 15
                    height: 15
                    source: mark.icon
                    sourceSize.width: 32
                    sourceSize.height: 32
                    asynchronous: true
                    smooth: true
                }
            }
            // The flare when it arrives.
            Rectangle {
                id: flare
                anchors.centerIn: parent
                width: 22
                height: 22
                radius: 11
                color: "transparent"
                border.width: 1.5
                border.color: root.tone.glow
                opacity: 0
            }
        }

        // ·· Tabs: the frame with cut corners and its diamond.
        Item {
            visible: root.tabs
            anchors.fill: parent

            Shape {
                anchors.fill: parent
                preferredRendererType: Shape.CurveRenderer

                ShapePath {
                    strokeColor: Theme.khaki
                    strokeWidth: 2
                    joinStyle: ShapePath.MiterJoin
                    fillGradient: LinearGradient {
                        x1: 0
                        y1: 0
                        x2: 0
                        y2: mark.height
                        GradientStop {
                            position: 0
                            color: Theme.alpha(Theme.lift, 0.85)
                        }
                        GradientStop {
                            position: 1
                            color: Qt.rgba(Theme.lift.r * 0.82 + Theme.accent.r * 0.18, Theme.lift.g * 0.82 + Theme.accent.g * 0.18, Theme.lift.b * 0.82 + Theme.accent.b * 0.18, 0.9)
                        }
                    }
                    PathSvg {
                        readonly property real w: mark.width
                        readonly property real h: mark.height
                        path: "M5 1H" + (w - 5) + "L" + (w - 1) + " 5V" + (h - 5) + "L" + (w - 5) + " " + (h - 1) + "H5L1 " + (h - 5) + "V5Z"
                    }
                }
            }
            // Corner ticks just outside the frame.
            Repeater {
                model: 4

                Rectangle {
                    required property int index
                    width: 2
                    height: 2
                    x: index % 2 === 0 ? -3 : mark.width + 1
                    y: index < 2 ? -3 : mark.height + 1
                    color: Theme.alpha(Theme.khaki, 0.7)
                }
            }
            // A sheen crossing the frame now and then.
            Item {
                anchors.fill: parent
                anchors.margins: 2
                clip: true

                Rectangle {
                    readonly property real u: root.phase % 6 / 6
                    width: 14
                    height: parent.height * 2
                    y: -parent.height / 2
                    rotation: 20
                    x: u < 0.3 ? -width * 2 + (parent.width + width * 3) * (u / 0.3) : parent.width + 20
                    gradient: Gradient {
                        orientation: Gradient.Horizontal
                        GradientStop {
                            position: 0
                            color: "transparent"
                        }
                        GradientStop {
                            position: 0.5
                            color: Qt.rgba(1, 1, 1, 0.16)
                        }
                        GradientStop {
                            position: 1
                            color: "transparent"
                        }
                    }
                }
            }
            Rectangle {
                x: mark.width / 2 - 3
                y: root.markerY - mark.y - 3
                width: 6
                height: 6
                rotation: 45
                antialiasing: true
                color: Theme.khaki
                scale: 0.85 + 0.3 * (root.breath - 0.8) / 0.4 + root.beat * 0.3
            }
        }
    }

    // The new star flares up: a ring that opens and fades, the star swelling
    // back to its size.
    ParallelAnimation {
        id: ignite

        NumberAnimation {
            property: "scale"
            target: flare
            from: 0.5
            to: 2.1
            duration: Math.max(1, Theme.t500)
            easing.type: Easing.OutCubic
        }
        NumberAnimation {
            property: "opacity"
            target: flare
            from: 0.95
            to: 0
            duration: Math.max(1, Theme.t500)
            easing.type: Easing.OutCubic
        }
        NumberAnimation {
            property: "scale"
            target: heart
            from: 1.7
            to: 1
            duration: Math.max(1, Math.round(520 * Theme.k))
            easing.type: Easing.OutBack
        }
    }

    WheelHandler {
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        onWheel: event => Compositor.cycleWorkspace(event.angleDelta.y > 0 ? -1 : 1, root.output)
    }
}
