pragma ComponentBehavior: Bound

import QtQuick
import "../common"
import "../services"
import "../common/Daylight.js" as Daylight
import Quickshell

// The dock itself: the launcher at one end, the games (or every window) at
// the other, and between them the pinned and the open programs, evenly about
// the middle. The light behind goes to the program in front (dock.frag). The
// plate never changes size under the pointer: icons grow over it, away from
// the screen's edge.
Item {
    id: root

    property string edge: "bottom"
    property var screen: null
    // Room along the edge.
    property real most: 1800
    // What Main has open over the dock.
    property var open: null
    signal asked(string kind, string key, real at)

    readonly property bool upright: root.edge === "left" || root.edge === "right"
    // Once the icons are at their smallest, no more than the screen's edge
    // has room for: the pinned, then the newest of the others.
    readonly property int fits: Math.max(1, Math.floor((root.most - 2 * root.pad - 2 * root.between) / 34) - 2)
    readonly property var keys: {
        const all = Docked.keys;
        if (all.length <= root.fits)
            return all;
        const pins = all.filter(k => Docked.pinned(k)).slice(0, root.fits), rest = all.filter(k => !Docked.pinned(k));
        return pins.concat(rest.slice(rest.length - (root.fits - pins.length)));
    }
    // Smaller icons once a full row would not fit.
    readonly property real full: Docked.size
    readonly property real size: Math.max(20, Math.min(root.full, (root.most - 2 * root.pad - 34) / Math.max(1, root.keys.length + 2) - 14))
    readonly property real cell: root.size + 14
    readonly property real pad: 12
    readonly property real between: 17
    readonly property real depth: root.full + 22
    readonly property real tiles: root.keys.length * root.cell
    readonly property real length: 2 * root.pad + 2 * root.cell + 2 * root.between + root.tiles
    readonly property bool held: tracker.hovered || root.dragged !== ""

    width: root.upright ? root.depth : root.span
    height: root.upright ? root.span : root.depth
    property real span: root.length
    Behavior on span {
        enabled: root.settled && Theme.k > 0
        NumberAnimation {
            duration: Theme.t300
            easing.type: Easing.OutCubic
        }
    }
    // The first row is simply there.
    property bool settled: false
    Timer {
        interval: 1500
        running: true
        onTriggered: root.settled = true
    }

    // ── The pointer
    readonly property real at: root.upright ? tracker.point.position.y : tracker.point.position.x
    property real near: tracker.hovered && root.open === null ? 1 : 0
    Behavior on near {
        enabled: Theme.k > 0
        NumberAnimation {
            duration: Theme.t200
            easing.type: Easing.OutCubic
        }
    }
    // It keeps its last place while the icons sink back.
    property real spot: 0
    onAtChanged: if (tracker.hovered)
        root.spot = root.at
    HoverHandler {
        id: tracker
    }
    function swell(centre) {
        if (!Docked.magnify)
            return 0;
        const d = Math.abs(centre - root.spot) / (root.cell * 1.9);
        return d >= 1 ? 0 : root.near * (0.5 + 0.5 * Math.cos(Math.PI * d));
    }
    readonly property string overKey: {
        if (!tracker.hovered || root.open !== null)
            return "";
        const a = root.at - root.pad;
        if (a >= 0 && a < root.cell)
            return "launcher";
        const b = root.at - (root.span - root.pad - root.cell);
        if (b >= 0 && b < root.cell)
            return "far";
        const i = Math.floor((root.at - root.first) / root.cell);
        return i >= 0 && i < root.keys.length ? root.keys[i] : "";
    }
    readonly property real first: (root.span - root.tiles) / 2
    // The same, held over the gaps between the places, for the light; with a
    // menu or the games open it stays with what they were asked from.
    property string lastOver: ""
    function hold() {
        const key = root.open?.kind === "games" ? "far" : root.open ? root.open.key : root.overKey;
        if (key !== "" || !tracker.hovered || !["launcher", "far"].includes(root.lastOver) && !root.keys.includes(root.lastOver))
            root.lastOver = key;
    }
    // Later: as the pointer comes in, it is over the dock a moment before its
    // place is known.
    onOverKeyChanged: Qt.callLater(root.hold)
    onOpenChanged: Qt.callLater(root.hold)
    Connections {
        target: tracker
        function onHoveredChanged() {
            Qt.callLater(root.hold);
        }
    }

    // ── The plate
    readonly property int frontAt: root.keys.indexOf(Docked.frontKey)
    ShaderEffect {
        id: plate
        anchors.fill: parent
        visible: GraphicsInfo.api !== GraphicsInfo.Software
        readonly property vector2d size: Qt.vector2d(width, height)
        readonly property real side: ["bottom", "top", "left", "right"].indexOf(root.edge)
        readonly property real cut: 13
        // Its sea drifts about a pixel a second: five pictures a second look the
        // same as thirty while the pointer is elsewhere, for a sixth of the work.
        readonly property real t: plate.hot > 0 ? pulse.t : Math.floor(pulse.t / 0.2) * 0.2
        property real sun: root.span / 2
        property real lit: plate.goal >= 0 ? 1 : 0
        readonly property real at: root.spot
        readonly property real hot: root.near
        readonly property real bone: Theme.ryoku ? 1 : 0
        readonly property real day: Theme.light ? 1 : 0
        readonly property real grain: Theme.grain
        // The year and its feasts, as over the bar (SkyClock).
        readonly property real knot: root.pad + root.cell + root.between / 2
        readonly property vector4d seats: Qt.vector4d(root.first, root.cell, root.keys.length, root.size)
        readonly property var kinds: ["spring", "summer", "autumn", "winter"]
        readonly property var year: Settings.o.skySeason === "off" && !yearTurn.running ? [0, 0, 0, 0] : Daylight.seasons(plate.turned + (plate.kinds.includes(Settings.o.skySeason) ? plate.kinds.indexOf(Settings.o.skySeason) + 0.5 : Daylight.year(clock.date, Settings.o.latitude)))
        readonly property vector4d season: Qt.vector4d(plate.year[0], plate.year[1], plate.year[2], plate.year[3])
        readonly property string feast: ShellState.skyDay !== "" ? ShellState.skyDay : Settings.o.skyDays ? Daylight.feast(clock.date, Settings.o.skyBirthday) : "none"
        readonly property real lamps: (Daylight.FEASTS[plate.feast] ?? Daylight.FEASTS.none).lights
        // The whole year, played from Settings.
        property real turned: 0
        readonly property bool icy: !Theme.ryoku && Settings.o.barIce
        readonly property vector4d ice: Qt.vector4d(plate.icy && Settings.o.barIcicles ? 1 : 0, plate.icy && Settings.o.barCrystals ? 1 : 0, 0, 0)
        readonly property real solid: Math.max(0.80, Theme.glassAlpha + 0.25)
        readonly property color tint: Theme.alpha(Theme.deepest, plate.solid)
        readonly property color tintTop: plate.tint
        readonly property color hair: Theme.hairlineStrong
        readonly property color rim: Theme.rim
        readonly property color ink: Theme.text2
        readonly property color fire: Theme.accentLit
        readonly property color leaf_: Theme.accent
        readonly property color warm: Theme.accent.hslHue > 0.2 && Theme.accent.hslHue < 0.88 ? Theme.warmGold : Theme.accent
        // The bough in the wallpaper's colours, as over the bar (Landscape).
        readonly property bool dyed: Settings.o.skyBranch === "wallpaper" && WallAccent.ready
        readonly property color dye: plate.dyed ? Qt.rgba(WallAccent.color.r, WallAccent.color.g, WallAccent.color.b, 1) : Qt.rgba(1, 1, 1, 0)
        fragmentShader: Qt.resolvedUrl("../shaders/dock.frag.qsb")

        Behavior on sun {
            enabled: plate.lit > 0.05 && Theme.k > 0
            NumberAnimation {
                duration: root.lastOver !== "" ? Theme.t300 : Theme.t500
                easing.type: Easing.OutCubic
            }
        }
        Behavior on lit {
            NumberAnimation {
                duration: Theme.t300
            }
        }
        // Behind what the pointer is on, else the program in front. It stays
        // where it was while it goes out.
        readonly property real goal: {
            const key = root.lastOver, at = root.keys.indexOf(key), i = at < 0 ? root.frontAt : at;
            return key === "launcher" ? root.pad + root.cell / 2 : key === "far" ? root.span - root.pad - root.cell / 2 : i < 0 ? -1 : root.first + (i + 0.5) * root.cell;
        }
        onGoalChanged: if (plate.goal >= 0)
            plate.sun = plate.goal
        Component.onCompleted: if (plate.goal >= 0)
            plate.sun = plate.goal
    }
    Rectangle {
        anchors.fill: parent
        visible: !plate.visible
        color: Theme.alpha(Theme.deepest, 0.94)
        border.width: 1
        border.color: Theme.hairlineStrong
    }
    SystemClock {
        id: clock
        precision: SystemClock.Hours
    }
    NumberAnimation {
        id: yearTurn
        target: plate
        property: "turned"
        from: 0
        to: 4
        duration: 28000
        easing.type: Easing.InOutSine
        onStopped: plate.turned = 0
    }
    Connections {
        target: ShellState
        function onYearShowChanged() {
            if (Theme.k > 0 && !ShellState.safe)
                yearTurn.restart();
        }
    }
    Pulse {
        id: pulse
        anchors.fill: parent
    }

    // A thread between the ends and the middle, with a star or a cut stone.
    Repeater {
        model: 2
        Item {
            id: rule
            required property int index
            readonly property real along: rule.index === 0 ? root.pad + root.cell + root.between / 2 : root.span - root.pad - root.cell - root.between / 2
            x: root.upright ? root.depth / 2 : along
            y: root.upright ? along : root.depth / 2
            rotation: root.upright ? 90 : 0
            Repeater {
                model: 2
                Rectangle {
                    required property int index
                    readonly property real reach: root.depth * 0.5 - 17
                    x: -0.5
                    y: index === 0 ? -reach - 6 : 6
                    width: 1
                    height: reach
                    gradient: Gradient {
                        GradientStop {
                            position: 0
                            color: Theme.alpha(Theme.khaki, index === 0 ? 0 : 0.6)
                        }
                        GradientStop {
                            position: 1
                            color: Theme.alpha(Theme.khaki, index === 0 ? 0.6 : 0)
                        }
                    }
                }
            }
            Rectangle {
                visible: Theme.ryoku
                x: -2.5
                y: -2.5
                width: 5
                height: 5
                rotation: 45
                antialiasing: true
                color: Theme.accent
            }
            Star {
                visible: !Theme.ryoku
                x: -5
                y: -5
                size: 10
                color: Theme.accent
            }
        }
    }

    // ── The ends
    DockEnd {
        plate: root
        centre: root.pad + root.cell / 2
        mark: true
        label: I18n.t("dkLauncher")
        over: root.overKey === "launcher"
        onClicked: {
            if (Host.inRyoku)
                Host.ryoku.openLauncher(root.screen?.name ?? "");
            else
                ShellState.launcherAsked(root.screen?.name ?? "");
        }
        onRightClicked: ShellState.openSettings("dock")
    }
    DockEnd {
        readonly property bool games: Settings.o.launcherGames
        plate: root
        centre: root.span - root.pad - root.cell / 2
        icon: games ? "gamepad" : "layout"
        label: I18n.t(games ? "dkGames" : "winOverview")
        over: root.overKey === "far"
        on: root.open?.kind === "games"
        onClicked: {
            if (games)
                root.asked("games", "", centre);
            else
                Apps.act("winOverview");
        }
        onRightClicked: ShellState.openSettings("dock")
    }

    // ── The programs
    // One place each, kept while the rest come and go around it.
    ListModel {
        id: rows
    }
    function sync() {
        const keys = root.keys;
        // Closed while it was carried: nothing says the button was let go.
        if (root.dragged !== "" && !keys.includes(root.dragged))
            root.dragged = "";
        for (let i = rows.count - 1; i >= 0; i--)
            if (!keys.includes(rows.get(i).key))
                rows.remove(i);
        for (let i = 0; i < keys.length; i++) {
            let at = -1;
            for (let j = i; j < rows.count; j++)
                if (rows.get(j).key === keys[i]) {
                    at = j;
                    break;
                }
            if (at < 0)
                rows.insert(i, {
                    key: keys[i]
                });
            else if (at !== i)
                rows.move(at, i, 1);
        }
    }
    onKeysChanged: {
        root.sync();
        Qt.callLater(root.hold);
    }
    Component.onCompleted: root.sync()

    // A pinned program carried along the dock to another place.
    property string dragged: ""
    property real carried: 0
    function carry(key, along) {
        root.dragged = key;
        root.carried = along;
        const pins = Docked.pins.filter(p => root.keys.includes(p)), from = pins.indexOf(key);
        const to = Math.max(0, Math.min(pins.length - 1, Math.floor((along - root.first) / root.cell)));
        if (from >= 0 && to !== from)
            Docked.move(key, Docked.pins.indexOf(pins[to]));
    }

    Repeater {
        model: rows

        delegate: DockTile {
            required property int index
            plate: root
            place: index
            over: root.overKey === key
        }
    }

    // ── The name of what is under the pointer
    readonly property string name: {
        if (root.overKey === "" || root.dragged !== "")
            return "";
        if (root.overKey === "launcher")
            return I18n.t("dkLauncher");
        if (root.overKey === "far")
            return I18n.t(Settings.o.launcherGames ? "dkGames" : "winOverview");
        const n = (Docked.open[root.overKey] ?? []).length;
        return Docked.itemOf(root.overKey).title + (n > 1 ? "  " + n : "");
    }
    onNameChanged: if (root.name !== "")
        label.text = root.name
    Item {
        id: tip
        readonly property real centre: root.overKey === "launcher" ? root.pad + root.cell / 2 : root.overKey === "far" ? root.span - root.pad - root.cell / 2 : root.first + (root.keys.indexOf(root.overKey) + 0.5) * root.cell
        property real along: 0
        onCentreChanged: if (root.overKey !== "")
            tip.along = tip.centre
        readonly property real off: (Docked.magnify ? root.size * 0.34 : 0) + 9
        width: Math.min(190, label.implicitWidth) + 22
        height: 25
        opacity: root.name !== "" ? 1 : 0
        visible: opacity > 0
        x: root.edge === "left" ? root.depth + tip.off : root.edge === "right" ? -width - tip.off : tip.along - width / 2
        y: root.edge === "top" ? root.depth + tip.off : root.edge === "bottom" ? -height - tip.off : tip.along - height / 2
        Behavior on opacity {
            NumberAnimation {
                duration: Theme.quick
            }
        }
        Behavior on along {
            enabled: tip.opacity > 0.5 && Theme.k > 0
            NumberAnimation {
                duration: Theme.quick
                easing.type: Easing.OutCubic
            }
        }
        MarkedBox {
            anchors.fill: parent
            arm: 5
            lit: true
        }
        Txt {
            id: label
            anchors.centerIn: parent
            width: Math.min(190, implicitWidth)
            font.pixelSize: 12
            color: Theme.select
        }
    }
}
