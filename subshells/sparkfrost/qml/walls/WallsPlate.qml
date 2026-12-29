pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import "../common"
import "../services"
import "../launcher"

// The wallpapers, one large and the rest beside it. The arrows, the wheel and
// the ruler run along them, letters search, Tab changes the kind, Enter puts
// one on the desktop and Space, held, shows a still there first.
FocusScope {
    id: root

    property bool shown: false
    property real clear: 0
    property string output: ""
    property alias library: lib
    signal dismissed

    // 0 gone, 1 all there.
    property real p: 0
    readonly property bool rich: Theme.k > 0 && !ShellState.safe
    readonly property int coming: Math.max(1, Math.round((root.rich ? 900 : 200) * Theme.k))
    readonly property int going: Math.max(1, Math.round((root.rich ? 380 : 160) * Theme.k))
    // Made already shown, it waits until it is whole (see WindowsPlate).
    property bool whole: false
    onShownChanged: if (root.whole)
        root.turn()
    Component.onCompleted: Qt.callLater(() => {
        root.whole = true;
        if (root.shown)
            root.turn();
    })
    function turn() {
        if (root.shown) {
            leave.stop();
            root.query = "";
            root.kind = "all";
            root.said = "";
            root.busy = false;
            cut.stop();
            root.strike = 0;
            root.settled = false;
            root.forceActiveFocus();
            lib.wanted = true;
            root.settle();
            arrive.restart();
        } else {
            root.look(false);
            lib.wanted = false;
            arrive.stop();
            leave.restart();
        }
    }
    NumberAnimation {
        id: arrive
        target: root
        property: "p"
        to: 1
        duration: root.coming
    }
    NumberAnimation {
        id: leave
        target: root
        property: "p"
        to: 0
        duration: root.going
    }
    function part(from, span) {
        const u = Math.max(0, Math.min(1, (root.p - from) / span));
        return u * u * (3 - 2 * u);
    }

    // Quick, then slower and slower: something let down on a cord.
    function fall(from, span) {
        const u = 1 - Math.max(0, Math.min(1, (root.p - from) / span));
        return 1 - u * u * u;
    }

    // ── What there is
    Library {
        id: lib
    }
    property string kind: "all"
    property string query: ""
    readonly property var kinds: [["all", "wlAll"], ["static", "wlStill"], ["video", "wlVideo"], ["we", "wlEngine"], ["loved", "wlLoved"]].map(k => ({
                value: k[0],
                label: I18n.t(k[1])
            }))
    readonly property var list: {
        const q = root.query.trim().toLowerCase();
        return lib.all.filter(e => (root.kind === "all" || (root.kind === "loved" ? !!e.favourite : e.type === root.kind)) && (q === "" || (root.nameOf(e) + " " + (e.tags ?? "")).toLowerCase().includes(q)));
    }
    property string held: ""
    onListChanged: {
        // Stay on the same one while it is there.
        const i = root.list.findIndex(e => e.key === root.held);
        root.go(i >= 0 ? i : 0, true);
        Qt.callLater(root.settle);
    }
    function nameOf(e) {
        if (!e)
            return "";
        if (e.type === "we")
            return e.name;
        const n = String(e.name).replace(/\.[a-z0-9]{2,5}$/i, "").replace(/^(moewalls|motionbgs)-/, "");
        return n.includes(" ") ? n : n.replace(/[-_]+/g, " ");
    }
    onWornHereChanged: Qt.callLater(root.settle)
    readonly property string wornHere: lib.outputs[root.output]?.path ?? Object.values(lib.outputs)[0]?.path ?? ""
    function isWorn(e) {
        return !!e && Object.values(lib.outputs).some(o => o.path === e.path);
    }
    // It opens on the one the screen wears.
    property bool settled: false
    function settle() {
        if (root.settled || !root.shown || root.list.length === 0 || root.wornHere === "")
            return;
        root.settled = true;
        const i = root.list.findIndex(e => e.path === root.wornHere);
        if (i >= 0)
            root.go(i, true);
    }

    // ── Where along the row
    // The row is a weight on a spring: it never starts or stops short, and a
    // new step while it moves only bends its way.
    property int at: 0
    property real pos: 0
    property real goal: 0
    property real speed: 0
    // What hangs swings when the row moves, and comes to rest. Degrees.
    property real sway: 0
    property real swing: 0
    readonly property var picked: root.list[root.at] ?? null
    FrameAnimation {
        id: mover
        running: root.shown && Theme.k > 0 && !hand.active && (Math.abs(root.goal - root.pos) > 0.0004 || Math.abs(root.speed) > 0.002 || Math.abs(root.sway) > 0.015 || Math.abs(root.swing) > 0.05)
        onTriggered: {
            const dt = Math.min(0.04, frameTime), w = 10.5 / Theme.k;
            const off = root.pos - root.goal, b = root.speed + w * off, fade = Math.exp(-w * dt);
            root.pos = root.goal + (off + b * dt) * fade;
            root.speed = (b - w * (off + b * dt)) * fade;
            root.hang(dt);
        }
        // Afterwards: what is set here is what it runs by.
        onRunningChanged: if (!mover.running)
            Qt.callLater(root.land)
    }
    function land() {
        if (mover.running || hand.active)
            return;
        root.pos = root.goal;
        root.speed = root.sway = root.swing = 0;
    }
    function hang(dt) {
        if (!Theme.ryoku || !root.rich)
            return;
        // In small steps, so a late frame does not throw it.
        for (let i = 0; i < 4; i++) {
            const lean = Math.max(-3.4, Math.min(3.4, -root.speed * 0.6));
            root.swing += ((lean - root.sway) * 62 - root.swing * 3.6) * dt / 4;
            root.sway += root.swing * dt / 4;
        }
    }
    function go(i, now) {
        const to = Math.max(0, Math.min(root.list.length - 1, i));
        root.look(false);
        root.said = "";
        root.at = to;
        root.held = root.list[to]?.key ?? "";
        root.goal = to;
        if (now || Theme.k === 0) {
            root.pos = to;
            root.speed = 0;
        } else if (Math.abs(to - root.pos) > 9)
            // From far off it starts near: nobody follows a hundred going by.
            root.pos = to - 9 * Math.sign(to - root.pos);
        still.restart();
        roll.restart();
    }
    // Not made yet: this one first.
    Timer {
        id: still
        interval: 160
        onTriggered: Baker.hurry(root.picked)
    }

    // The film of the chosen one. The card that was chosen before keeps its
    // own until its colours are gone, so nothing jumps.
    property string filmed: ""
    readonly property url filmOf: root.filmed === "" ? "" : (Baker.serial, Baker.film(root.list.find(e => e.key === root.filmed)))
    Timer {
        id: roll
        interval: Math.max(120, Math.round((cinema.item ? 420 : 900) * Theme.k))
        onTriggered: {
            root.filmed = root.picked?.key ?? "";
            root.thread();
        }
    }
    // Qt tries every video decoder of the card before its first film, and all
    // stands still for half a second. So only once there is one to show, and
    // not while anything moves.
    property bool films: false
    function thread() {
        if (root.shown && root.p === 1 && !roll.running && root.filmOf != "")
            root.films = true;
    }
    onFilmOfChanged: Qt.callLater(root.thread)
    onPChanged: if (root.p === 1)
        roll.restart()
    Loader {
        id: cinema
        active: root.films && Settings.o.wallsMove && Theme.k > 0 && !ShellState.safe && (root.shown || root.p > 0)
        source: active ? Qt.resolvedUrl("WallFilm.qml") : ""
        width: 1600
        height: 900
        onLoaded: {
            cinema.item.film = Qt.binding(() => root.filmOf);
            cinema.item.playing = Qt.binding(() => root.shown && root.p > 0.7);
        }
    }
    ShaderEffectSource {
        id: reel
        width: 1
        height: 1
        opacity: 0
        sourceItem: cinema.item
        hideSource: true
        live: !!cinema.item && cinema.item.ready
        textureSize: Qt.size(Math.min(1600, Math.ceil(root.cardW * Screen.devicePixelRatio * Theme.zoom)), Math.min(900, Math.ceil(root.cardH * Screen.devicePixelRatio * Theme.zoom)))
    }

    // ── What you do with it
    property string screen: ""
    readonly property var screens: Object.keys(lib.outputs).sort()
    readonly property string aim: root.screen !== "" ? root.screen : lib.here ? root.output : ""
    function turnScreen() {
        const all = [""].concat(root.screens);
        root.screen = all[(all.indexOf(root.screen) + 1) % all.length];
    }
    property bool busy: false
    property string said: ""
    property real strike: 0
    // One stroke, and everything is gone with it.
    SequentialAnimation {
        id: cut
        NumberAnimation {
            target: root
            property: "strike"
            from: 0
            to: 1
            duration: Math.max(1, Math.round((root.rich ? 340 : 120) * Theme.k))
        }
        ScriptAction {
            script: {
                if (lib.closes) {
                    root.p = 0;
                    root.dismissed();
                } else
                    root.strike = 0;
            }
        }
    }
    function put() {
        const e = root.picked;
        if (!e || root.busy)
            return;
        root.busy = true;
        root.said = "";
        cut.restart();
        lib.put(e, root.aim, (ok, why) => {
            root.busy = false;
            if (ok)
                return;
            root.said = I18n.t("wlFailed") + (why ? "  " + why : "");
            // The page has gone already.
            if (!root.shown)
                Quickshell.execDetached(["notify-send", "-a", "SparkFrost", I18n.t("wlTitle"), root.said]);
        });
    }
    // What is round the struck one goes at once.
    readonly property real rest: 1 - Math.min(1, Math.max(0, root.strike - 0.10) * 2.4)
    property bool looking: false
    property real see: root.looking ? 0 : 1
    Behavior on see {
        NumberAnimation {
            duration: Theme.t300
            easing.type: Easing.OutCubic
        }
    }
    function look(on) {
        if (on === root.looking || (on && root.picked?.type !== "static"))
            return;
        root.looking = on;
        if (on)
            lib.preview(root.picked, root.aim);
        else if (!root.busy)
            lib.unpreview();
    }
    function discover() {
        root.dismissed();
        Quickshell.execDetached(["ryogami", "wallpaper", "ui", "builtin"]);
    }
    function chance() {
        if (root.list.length > 1)
            root.go((root.at + 1 + Math.floor(Math.random() * (root.list.length - 1))) % root.list.length);
    }

    Keys.onPressed: event => {
        event.accepted = true;
        const ctrl = event.modifiers & Qt.ControlModifier;
        if (event.key === Qt.Key_Escape) {
            if (root.query !== "")
                root.query = "";
            else
                root.dismissed();
        } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter)
            root.put();
        else if (event.key === Qt.Key_Right || event.key === Qt.Key_Down)
            root.go(root.at + 1);
        else if (event.key === Qt.Key_Left || event.key === Qt.Key_Up)
            root.go(root.at - 1);
        else if (event.key === Qt.Key_PageDown)
            root.go(root.at + 6);
        else if (event.key === Qt.Key_PageUp)
            root.go(root.at - 6);
        else if (event.key === Qt.Key_Home)
            root.go(0);
        else if (event.key === Qt.Key_End)
            root.go(root.list.length - 1);
        else if (event.key === Qt.Key_Tab || event.key === Qt.Key_Backtab) {
            const i = root.kinds.findIndex(k => k.value === root.kind), n = root.kinds.length;
            root.kind = root.kinds[(i + (event.key === Qt.Key_Tab ? 1 : n - 1)) % n].value;
        } else if (event.key === Qt.Key_Backspace)
            root.query = ctrl ? "" : root.query.slice(0, -1);
        else if (event.key === Qt.Key_Space && root.query === "") {
            if (!event.isAutoRepeat)
                root.look(true);
        } else if (ctrl && event.key === Qt.Key_D) {
            if (root.picked)
                lib.love(root.picked);
        } else if (ctrl && event.key === Qt.Key_R)
            root.chance();
        else if (ctrl && event.key === Qt.Key_M)
            Settings.o.wallsMove = !Settings.o.wallsMove;
        else if (!ctrl && !(event.modifiers & (Qt.AltModifier | Qt.MetaModifier)) && event.text.length === 1 && event.text >= " ")
            root.query += event.text;
        else
            event.accepted = false;
    }
    Keys.onReleased: event => {
        if (event.key === Qt.Key_Space && !event.isAutoRepeat)
            root.look(false);
    }

    // ── Measures. The same air above and below.
    readonly property bool low: root.height < 860
    readonly property real cardH: Math.round(Math.max(120, Math.min(root.height - root.clear - (root.low ? 400 : 476), root.width * 0.46 * 9 / 16)))
    readonly property real cardW: Math.round(root.cardH * 16 / 9)
    readonly property real slimW: Math.round(Math.max(64, root.cardH * 0.31))
    readonly property real gap: Theme.ryoku ? 44 : 26
    readonly property real spare: Math.max(0, root.height - root.clear - (root.low ? 400 : 476) - root.cardH)
    readonly property real cardTop: root.clear + (root.low ? 150 : 180) + root.spare * 0.45

    Pulse {
        id: pulse
        anchors.fill: parent
        want: root.shown && root.rich
    }
    ShaderEffect {
        anchors.fill: parent
        visible: root.p > 0
        readonly property vector2d size: Qt.vector2d(width, height)
        readonly property real kind: Theme.ryoku ? 1 : 0
        readonly property real come: root.part(0, 0.45) * (1 - Math.pow(Math.max(0, root.strike - 0.25) / 0.75, 1.5))
        readonly property real see: root.see
        readonly property real t: pulse.t
        readonly property real ground: root.cardTop + root.cardH + (Theme.ryoku ? 34 : 4)
        readonly property real beam: root.cardTop - 38
        readonly property real disc: root.cardW * 0.62
        readonly property real drift: root.pos
        readonly property color accent: Theme.accent
        readonly property color bone: Theme.text1
        readonly property color deep: Theme.deepest
        readonly property vector4d shift: Theme.shift
        fragmentShader: Qt.resolvedUrl("../shaders/wallveil.frag.qsb")
    }
    MouseArea {
        anchors.fill: parent
        onClicked: root.dismissed()
        property real turned: 0
        onWheel: wheel => {
            // A wheel's notch is one; a touchpad adds up to it.
            turned += wheel.angleDelta.y || -wheel.angleDelta.x;
            const n = Math.trunc(turned / 120);
            if (n !== 0) {
                turned -= n * 120;
                root.go(root.at - n);
            }
        }
    }

    // ── Above: the name of the page or what is searched, and the kinds
    Item {
        id: top
        width: root.width
        y: root.clear + (root.low ? 10 : 18) + root.spare * 0.2
        height: 40
        opacity: root.part(0.12, 0.35) * root.see * root.rest

        Row {
            anchors.centerIn: parent
            spacing: 16
            Rule {
                anchors.verticalCenter: parent.verticalCenter
                width: 130
            }
            Icon {
                visible: root.query !== ""
                anchors.verticalCenter: parent.verticalCenter
                name: "search"
                size: 18
                color: Theme.accent
            }
            Txt {
                text: root.query !== "" ? root.query : I18n.t("wlTitle")
                width: Math.min(implicitWidth, root.width * 0.4)
                elide: Text.ElideLeft
                font.pixelSize: 20
                weight: Font.DemiBold
                color: Theme.text1
            }
            Txt {
                text: root.list.length
                font.pixelSize: 20
                color: Theme.accent
            }
            Rule {
                anchors.verticalCenter: parent.verticalCenter
                width: 130
            }
        }
        Row {
            x: 48
            anchors.verticalCenter: parent.verticalCenter
            visible: root.width > 1000
            spacing: 22
            Btn {
                visible: root.screens.length > 0
                icon: lib.muted ? "volumeMute" : "volume"
                text: I18n.t(lib.muted ? "wlMuted" : "wlSound")
                onClicked: lib.mute(!lib.muted)
            }
            Btn {
                icon: Settings.o.wallsMove ? "play" : "pause"
                selected: Settings.o.wallsMove
                text: I18n.t(Settings.o.wallsMove ? "wlMoves" : "wlStays")
                onClicked: Settings.o.wallsMove = !Settings.o.wallsMove
            }
        }
        Btn {
            anchors.right: parent.right
            anchors.rightMargin: 48
            anchors.verticalCenter: parent.verticalCenter
            visible: root.width > 1000
            icon: "globe"
            text: I18n.t("wlDiscover")
            onClicked: root.discover()
        }
    }
    PageTabs {
        id: tabs
        anchors.horizontalCenter: parent.horizontalCenter
        y: top.y + top.height + (root.low ? 4 : 10)
        width: Math.min(root.width - 40, 640)
        height: 34
        opacity: root.part(0.18, 0.35) * root.see * root.rest
        options: root.kinds
        current: root.kind
        onPicked: value => root.kind = value
    }

    // ── The row. A place in it keeps its picture while it stays in sight, so
    // one step along loads one picture.
    Item {
        id: stage
        y: root.cardTop
        width: root.width
        height: root.cardH
        opacity: root.see

        readonly property int base: Math.round(root.pos)
        // Pulled along by hand; let go, it runs on a little and settles.
        DragHandler {
            id: hand
            target: null
            yAxis.enabled: false
            property real from: 0
            readonly property real step: (root.cardW + root.slimW) / 2 + root.gap
            onActiveChanged: {
                if (hand.active) {
                    root.look(false);
                    hand.from = root.pos;
                } else {
                    root.speed = -hand.centroid.velocity.x / hand.step;
                    const near = Math.round(root.pos + Math.max(-4, Math.min(4, root.speed * 0.16)));
                    root.go(near);
                }
            }
            onActiveTranslationChanged: if (hand.active) {
                root.pos = Math.max(-0.4, Math.min(root.list.length - 0.6, hand.from - hand.activeTranslation.x / hand.step));
                root.at = Math.max(0, Math.min(root.list.length - 1, Math.round(root.pos)));
                root.goal = root.at;
            }
        }
        Repeater {
            model: 13

            delegate: WallCard {
                id: card
                required property int index
                readonly property int item: {
                    const from = stage.base - 6;
                    return from + ((card.index - from) % 13 + 13) % 13;
                }
                readonly property var e: root.list[card.item] ?? null
                readonly property real d: card.item - root.pos
                readonly property real a: Math.abs(card.d)
                readonly property real near: Math.min(1, card.a)
                readonly property real step: root.cardW / 2 + root.gap + root.slimW / 2
                visible: !!card.e && card.opacity > 0 && card.x < root.width + 30 && card.x + card.width > -30 && root.p > 0.05
                z: 10 - card.a
                width: root.cardW + (root.slimW - root.cardW) * card.near
                height: root.cardH * (1 - 0.10 * card.near - 0.035 * Math.max(0, Math.min(3, card.a - 1)))
                // Hung from one beam, or stood on one ground.
                y: Theme.ryoku ? 0 : root.cardH - card.height
                x: root.width / 2 + Math.sign(card.d) * (card.near * card.step + Math.max(0, card.a - 1) * (root.slimW + root.gap)) - card.width / 2
                front: 1 - card.near
                slide: Math.max(-3, Math.min(3, card.d))
                sway: root.sway * (0.72 + 0.56 * card.seed) * (1 - 0.35 * card.front)
                chosen: card.item === root.at
                span: root.cardW
                rise: root.cardH
                far: Math.min(1, Math.max(0, card.a - 0.6) / 4)
                open: root.rich ? root.fall(0.10 + 0.065 * Math.min(5, card.a), 0.56) : root.p
                strike: card.item === root.at ? root.strike : 0
                opacity: card.item === root.at ? 1 : root.rest
                film: card.e && card.e.key === root.filmed && cinema.item ? reel : null
                plays: card.chosen && !!cinema.item && cinema.item.ready
                seed: (card.item * 0.6180339) % 1
                t: pulse.t
                thumb: card.e ? Baker.url(card.e.thumb) : ""
                // The next ones too, so each is there when it arrives.
                sharp: card.e && Math.abs(card.item - root.at) < 2 ? (Baker.serial, Baker.sharp(card.e)) : ""
                ink: card.e ? (Baker.serial, Baker.ink(card.e)) : ""
                worn: root.isWorn(card.e)
                loved: !!card.e?.favourite
                onPressed: card.item === root.at ? root.put() : root.go(card.item)
            }
        }
        Rectangle {
            anchors.centerIn: parent
            width: empty.width + 64
            height: empty.height + 44
            visible: empty.visible
            opacity: empty.opacity
            color: Theme.alpha(Theme.deepest, 0.86)
            border.width: 1
            border.color: Theme.alpha(Theme.khaki, 0.5)
        }
        Column {
            id: empty
            anchors.centerIn: parent
            visible: root.list.length === 0
            opacity: root.part(0.3, 0.4)
            spacing: 14
            Icon {
                anchors.horizontalCenter: parent.horizontalCenter
                name: "image"
                size: 40
                color: Theme.khaki
            }
            Txt {
                anchors.horizontalCenter: parent.horizontalCenter
                text: I18n.t(!lib.loaded ? "wlLoading" : lib.failed ? "wlNoRyogami" : root.query !== "" ? "wlNoMatch" : root.kind === "loved" ? "wlNoLoved" : "wlNone")
                font.pixelSize: 16
                color: Theme.text1
            }
        }
    }

    // ── Below: its name, what to do with it, and the ruler
    Column {
        id: foot
        anchors.horizontalCenter: parent.horizontalCenter
        y: root.cardTop + root.cardH + (root.low ? 44 : 62)
        spacing: root.low ? 10 : 16
        opacity: root.part(0.35, 0.35) * root.see * root.rest
        visible: root.list.length > 0

        Column {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 4
            Txt {
                anchors.horizontalCenter: parent.horizontalCenter
                width: Math.min(implicitWidth, root.width - 80, 900)
                text: Privacy.titles ? Privacy.dots : root.nameOf(root.picked)
                font.pixelSize: 20
                weight: Font.DemiBold
                color: Theme.select
            }
            Txt {
                anchors.horizontalCenter: parent.horizontalCenter
                width: Math.min(implicitWidth, root.width - 80, 900)
                text: {
                    if (root.said !== "")
                        return root.said;
                    const e = root.picked;
                    if (!e)
                        return "";
                    const out = [I18n.t(e.type === "we" ? "wlEngine" : e.type === "video" ? "wlOneVideo" : "wlOneStill")];
                    if (e.width > 0)
                        out.push(e.width + " × " + e.height);
                    if (e.filesize > 0)
                        out.push((e.filesize / 1048576).toFixed(1) + " MB");
                    if (root.isWorn(e))
                        out.push(I18n.t("wlWorn"));
                    return out.join("   ");
                }
                font.pixelSize: 13
                color: root.said !== "" ? Theme.critical : Theme.text2
            }
        }
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            scale: Math.min(1, (root.width - 24) / Math.max(1, width))
            spacing: 12
            Btn {
                anchors.verticalCenter: parent.verticalCenter
                ends: false
                icon: "star"
                selected: !!root.picked?.favourite
                text: I18n.t("wlLove")
                onClicked: lib.love(root.picked)
            }
            Btn {
                anchors.verticalCenter: parent.verticalCenter
                ends: false
                icon: "shuffle"
                text: I18n.t("wlChance")
                onClicked: root.chance()
            }
            Btn {
                size: 40
                primary: true
                text: I18n.t(root.busy ? "wlPutting" : "wlPut")
                onClicked: root.put()
            }
            Btn {
                id: eye
                anchors.verticalCenter: parent.verticalCenter
                ends: false
                icon: "eye"
                enabledState: root.picked?.type === "static"
                text: I18n.t("wlLook")
                HoverHandler {
                    enabled: eye.enabledState
                    onHoveredChanged: root.look(hovered)
                }
            }
            Btn {
                anchors.verticalCenter: parent.verticalCenter
                ends: false
                icon: "monitor"
                text: root.aim === "" ? I18n.t("wlEvery") : root.aim
                enabledState: root.screens.length > 1
                onClicked: root.turnScreen()
            }
        }
        // Every wallpaper as a mark in its own main colour.
        Item {
            id: ruler
            anchors.horizontalCenter: parent.horizontalCenter
            readonly property int n: root.list.length
            width: Math.min(root.width - 120, Math.max(1, ruler.n) * 14, 1100)
            height: 34
            readonly property real cell: ruler.width / Math.max(1, ruler.n)
            Rectangle {
                y: parent.height - 1
                width: parent.width
                height: 1
                color: Theme.hairlineStrong
            }
            Repeater {
                model: Math.min(ruler.n, 400)
                Rectangle {
                    id: tick
                    required property int index
                    readonly property var e: root.list[Math.floor(tick.index * ruler.n / Math.min(ruler.n, 400))] ?? null
                    readonly property real lift: Math.max(0, 1 - Math.abs(tick.index * ruler.n / Math.min(ruler.n, 400) - root.pos) / 5)
                    width: Math.max(1, Math.min(6, ruler.width / Math.min(ruler.n, 400) * 0.45))
                    height: 8 + 20 * tick.lift * tick.lift
                    x: (tick.index + 0.5) * ruler.width / Math.min(ruler.n, 400) - width / 2
                    y: ruler.height - 1 - height
                    radius: Theme.ryoku ? 0 : width / 2
                    color: !tick.e || tick.e.hue > 11 || tick.e.sat < 12 ? Theme.text3 : Qt.hsla(tick.e.hue / 12, 0.55, Theme.light ? 0.42 : 0.62, 1)
                    opacity: 0.55 + 0.45 * tick.lift
                }
            }
            Star {
                x: (root.pos + 0.5) * ruler.cell - width / 2
                y: ruler.height - 1 - height / 2
                size: 15
                color: Theme.select
                glow: 0.6
            }
            MouseArea {
                anchors.fill: parent
                anchors.topMargin: -6
                anchors.bottomMargin: -8
                cursorShape: Qt.PointingHandCursor
                function to(x) {
                    const i = Math.max(0, Math.min(ruler.n - 1, Math.floor(x / ruler.cell)));
                    if (i !== root.at)
                        root.go(i);
                }
                onPressed: mouse => to(mouse.x)
                onPositionChanged: mouse => to(mouse.x)
            }
        }
    }
    Row {
        anchors.horizontalCenter: parent.horizontalCenter
        y: root.height - height - (root.low ? 10 : 22)
        visible: root.width >= 940 && root.height >= 640
        spacing: Math.min(16, root.width / 100)
        opacity: root.part(0.45, 0.35) * root.see * root.rest

        Repeater {
            model: [["Enter", "wlPut"], ["← →", "wlKeyMove"], ["Tab", "wlKeyKind"], ["Space", "wlLook"], ["A–Z", "wlKeyFind"], ["Ctrl D", "wlLove"], ["Ctrl R", "wlChance"], ["Ctrl M", "wlMoves"], ["Esc", "lnKeyClose"]]

            Row {
                id: hint
                required property var modelData
                spacing: 6
                Rectangle {
                    width: cap.implicitWidth + 12
                    height: 19
                    color: Theme.alpha(Theme.deepest, 0.7)
                    border.width: 1
                    border.color: Theme.alpha(Theme.khaki, 0.4)
                    Txt {
                        id: cap
                        anchors.centerIn: parent
                        text: hint.modelData[0]
                        mono: true
                        font.pixelSize: 10
                        color: Theme.text2
                    }
                }
                Txt {
                    anchors.verticalCenter: parent.verticalCenter
                    text: I18n.t(hint.modelData[1])
                    font.pixelSize: 11
                    color: Theme.text2
                }
            }
        }
    }
}
