pragma ComponentBehavior: Bound

import QtQuick
import "../common"
import "../services"
import "../launcher"
import "lay.js" as Lay

// Every open window at once, by workspace. A click or Enter goes to one, the
// arrows and Tab walk them, a number goes to a workspace, a middle click or
// Delete closes, and dragging one onto another workspace moves it there. It
// all runs down as ink, or as ice, and runs off again (fall.frag).
FocusScope {
    id: root

    property bool shown: false
    // The bar's height, kept clear.
    property real clear: 0
    readonly property bool drawn: Settings.o.winEffect && Theme.k > 0 && !ShellState.safe && !ShellState.quiet && GraphicsInfo.api !== GraphicsInfo.Software
    signal dismissed

    // 0 gone, 1 all there; and the way out.
    property real p: 0
    property real q: 0
    readonly property int coming: Math.max(1, root.drawn ? Math.round(980 * Theme.k) : Theme.t200)
    readonly property int going: Math.max(1, root.drawn ? Math.round(460 * Theme.k) : Theme.t200)
    // Made already shown, it waits until it is whole: an animation started
    // from inside its own making never ran.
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
            root.q = 0;
            root.p = 0;
            root.pick = "";
            root.fresh = null;
            root.sync();
            root.forceActiveFocus();
            arrive.restart();
        } else {
            arrive.stop();
            leave.restart();
        }
    }
    NumberAnimation {
        id: arrive
        target: root
        property: "p"
        from: 0
        to: 1
        duration: root.coming
    }
    NumberAnimation {
        id: leave
        target: root
        property: "q"
        from: 0
        to: 1
        duration: root.going
    }

    // ── What is open. The rows keep their windows, so a new title or a
    // closed window never makes the others over.
    readonly property var wins: root.shown ? Compositor.openWindows() : []
    onWinsChanged: if (root.whole)
        Qt.callLater(root.sync)
    property var held: ({})
    property var ratios: ({})
    property var groups: []
    property var boxes: ({ h: 0, groups: [] })
    property var places: ({})
    property string pick: ""
    property int count: 0
    readonly property var picked: root.held[root.pick] ?? null
    ListModel {
        id: rows
    }
    function nameOf(w) {
        const known = Apps.windows.find(x => x.window === w.toplevel);
        return known ?? {
            kind: "window",
            title: Privacy.titles ? I18n.t("lnWindow") : w.title || w.appId,
            sub: Privacy.titles ? "" : w.appId,
            icon: "",
            glyph: "layout"
        };
    }
    function sync() {
        if (!root.shown)
            return;
        const held = {}, groups = [], at = {};
        const spaces = Compositor.workspaces;
        for (const s of spaces)
            at[String(s.id)] = {
                space: s,
                wins: []
            };
        const loose = {
            space: null,
            wins: []
        };
        for (const w of root.wins) {
            held[w.key] = Object.assign({
                item: root.nameOf(w)
            }, w);
            const s = spaces.find(s => String(s.id) === w.workspace || s.name === w.workspace);
            (s ? at[String(s.id)] : loose).wins.push(w.key);
        }
        for (const s of spaces)
            if (at[String(s.id)].wins.length)
                groups.push(at[String(s.id)]);
        // The new desktop, in its own place, until it has a window.
        if (root.fresh && groups.some(g => root.same(g.space, root.fresh)))
            root.fresh = null;
        if (root.fresh) {
            const after = Compositor.fixed ? groups.findIndex(g => g.space.index > root.fresh.index) : -1;
            groups.splice(after < 0 ? groups.length : after, 0, {
                space: root.fresh,
                wins: [],
                fresh: true
            });
        }
        if (loose.wins.length)
            groups.push(loose);
        root.held = held;
        for (let i = rows.count - 1; i >= 0; i--)
            if (!held[rows.get(i).key])
                rows.remove(i);
        const there = {};
        for (let i = 0; i < rows.count; i++)
            there[rows.get(i).key] = true;
        for (const g of groups)
            for (const k of g.wins)
                if (!there[k])
                    rows.append({
                        key: k
                    });
        root.groups = groups;
        root.count = root.wins.length;
        if (!held[root.pick]) {
            const now = root.wins.find(w => w.toplevel?.activated) ?? null;
            root.pick = now?.key ?? groups[0]?.wins[0] ?? "";
        }
        root.arrange();
    }
    // The first time the page opens, the list of programs may still be on its
    // way: their icons and names go on when it is here.
    readonly property var programs: Apps.apps
    onProgramsChanged: Qt.callLater(root.sync)
    function arrange() {
        // No room yet: laid out when there is.
        if (room.width < 200 || room.height < 100)
            return;
        const shape = k => root.ratios[k] || (root.held[k]?.width > 0 && root.held[k]?.height > 0 ? root.held[k].width / root.held[k].height : 1.6);
        const boxes = Lay.lay(root.groups.map(g => ({
                    // A new desktop is as large as one window.
                    ratios: g.fresh ? [1.6] : g.wins.map(shape)
                })), room.width, room.height, Math.min(420, root.height * 0.36));
        const places = {};
        let n = 0;
        root.groups.forEach((g, i) => g.wins.forEach((k, j) => {
                const c = boxes.groups[i].cards[j], b = boxes.groups[i];
                places[k] = {
                    x: b.x + c.x,
                    y: b.y + c.y,
                    w: c.w,
                    h: c.h,
                    n: n++,
                    group: i,
                    space: g.space
                };
            }));
        root.places = places;
        root.boxes = boxes;
    }
    onWidthChanged: root.arrange()
    onHeightChanged: root.arrange()

    // ── A new desktop: the first number nobody uses, or the empty one the
    // compositor keeps at the end (niri).
    property var fresh: null
    property string output: ""
    function same(a, b) {
        return !!a && !!b && a.index === b.index && (Compositor.fixed || (a.output ?? "") === (b.output ?? ""));
    }
    function free() {
        const all = Compositor.workspaces, here = root.output || Compositor.focusedOutput;
        const used = s => s.windows !== 0 || s.focused || (s.output && here && s.output !== here);
        if (!Compositor.fixed)
            return all.filter(s => s.windows === 0 && (!here || s.output === here)).pop() ?? null;
        for (let i = 1; ; i++) {
            const s = all.find(s => s.index === i);
            if (!s || !used(s))
                return s ?? {
                    index: i,
                    name: String(i),
                    windows: 0
                };
        }
    }
    function make() {
        if (!Compositor.moves || root.fresh)
            return;
        root.fresh = root.free();
        root.sync();
    }
    function send(key, space) {
        const w = root.held[key];
        if (w && space && Compositor.moves && !root.same(root.places[key]?.space, space))
            Compositor.moveWindow(w, space);
    }

    // ── What you do with them
    function enter(key) {
        const w = root.held[key];
        root.dismissed();
        if (w)
            Qt.callLater(() => Compositor.focusWindow(w));
    }
    function shut(key) {
        root.held[key]?.toplevel?.close();
    }
    function go(space) {
        root.dismissed();
        Compositor.focusWorkspace(space);
    }
    function step(by) {
        const keys = Object.keys(root.places).sort((a, b) => root.places[a].n - root.places[b].n);
        if (keys.length)
            root.pick = keys[(Math.max(0, keys.indexOf(root.pick)) + by + keys.length) % keys.length];
    }
    function rise(by) {
        const a = root.places[root.pick];
        if (!a)
            return root.step(by);
        let best = "", least = 1e9;
        for (const k in root.places) {
            const b = root.places[k], dy = (b.y + b.h / 2 - a.y - a.h / 2) * by;
            if (dy < 20)
                continue;
            const far = dy * 2 + Math.abs(b.x + b.w / 2 - a.x - a.w / 2);
            if (far < least) {
                least = far;
                best = k;
            }
        }
        if (best)
            root.pick = best;
    }
    Keys.onPressed: event => {
        event.accepted = true;
        if (event.key === Qt.Key_Escape)
            root.dismissed();
        else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space)
            root.enter(root.pick);
        else if (event.key === Qt.Key_Tab || event.key === Qt.Key_Right)
            root.step(1);
        else if (event.key === Qt.Key_Backtab || event.key === Qt.Key_Left)
            root.step(-1);
        else if (event.key === Qt.Key_Down)
            root.rise(1);
        else if (event.key === Qt.Key_Up)
            root.rise(-1);
        else if (event.key === Qt.Key_Delete)
            root.shut(root.pick);
        else if (event.key === Qt.Key_N)
            root.make();
        else if (event.key === Qt.Key_M)
            root.send(root.pick, root.fresh ?? root.free());
        else if (event.key >= Qt.Key_1 && event.key <= Qt.Key_9) {
            const n = event.key - Qt.Key_0, s = root.slots.find(s => s.index === n);
            if (s && event.modifiers & Qt.ControlModifier)
                root.send(root.pick, s);
            else if (s)
                root.go(s);
        } else
            event.accepted = false;
    }

    // Workspaces to go to or drop on: the numbered ones, empty too.
    readonly property var slots: {
        const all = Compositor.workspaces;
        if (!Compositor.fixed)
            return all;
        const most = Math.max(5, ...all.map(s => s.index)), out = [];
        for (let i = 1; i <= Math.min(12, most); i++)
            out.push(all.find(s => s.index === i) ?? {
                index: i,
                name: String(i),
                windows: 0
            });
        return out;
    }
    property var target: null
    property bool overPlus: false
    function spaceAt(at) {
        const s = strip.mapFromItem(null, at.x, at.y), chip = strip.childAt(s.x, s.y);
        root.overPlus = chip === plus;
        if (chip?.space)
            return chip.space;
        if (root.overPlus)
            return root.fresh ?? root.free();
        const r = room.mapFromItem(null, at.x, at.y);
        const i = root.boxes.groups.findIndex(b => r.x >= b.x && r.x <= b.x + b.w && r.y >= b.y && r.y <= b.y + b.h);
        return root.groups[i]?.space ?? null;
    }
    function letGo(key, at) {
        const s = root.spaceAt(at);
        root.target = null;
        root.overPlus = false;
        root.send(key, s);
    }

    component Glide: NumberAnimation {
        duration: Theme.menu
        easing.type: Easing.OutCubic
    }

    // ── The page behind: dark, run down from the top.
    Item {
        id: ground
        anchors.fill: parent
        opacity: root.drawn ? (root.q < 1 ? 1 : 0) : root.p * (1 - root.q)
        Rectangle {
            anchors.fill: parent
            color: Theme.alpha(Theme.deepest, Settings.o.winDim / 100)
        }
    }
    Loader {
        active: root.drawn && (root.p < 1 || root.q > 0) && root.q < 1 && root.width > 0
        sourceComponent: Fall {
            face: ground
            cell: 74
            come: Math.min(1, root.p / 0.66)
            go: root.q
            seed: 0.31
        }
    }
    MouseArea {
        anchors.fill: parent
        onClicked: root.dismissed()
    }

    // ── Title
    Item {
        id: head
        y: root.clear + 20
        width: root.width
        height: 44
        opacity: Math.min(1, Math.max(0, root.p * 3 - 1)) * (1 - root.q)

        Row {
            anchors.centerIn: parent
            spacing: 16
            Rule {
                anchors.verticalCenter: parent.verticalCenter
                width: 150
            }
            Txt {
                text: I18n.t("winAll")
                font.pixelSize: 20
                weight: Font.DemiBold
                color: Theme.text1
            }
            Txt {
                anchors.verticalCenter: parent.verticalCenter
                text: root.count
                font.pixelSize: 20
                color: Theme.accent
            }
            Rule {
                anchors.verticalCenter: parent.verticalCenter
                width: 150
            }
        }
    }

    Item {
        id: room
        x: 48
        y: head.y + head.height + 14
        width: root.width - 96
        height: foot.y - y - 18
        onWidthChanged: Qt.callLater(root.arrange)
        onHeightChanged: Qt.callLater(root.arrange)

        // ── One plate for each workspace
        Repeater {
            model: root.groups.length

            delegate: Item {
                id: plate
                required property int index
                readonly property var box: root.boxes.groups[plate.index] ?? null
                readonly property var space: root.groups[plate.index]?.space ?? null
                readonly property bool aimed: root.same(root.target, plate.space)
                x: plate.box?.x ?? 0
                y: plate.box?.y ?? 0
                width: plate.box?.w ?? 0
                height: plate.box?.h ?? 0
                opacity: Math.min(1, Math.max(0, root.p * 4 - 0.6 - plate.index * 0.35)) * (1 - root.q)
                Behavior on x {
                    enabled: root.p >= 1
                    Glide {}
                }
                Behavior on y {
                    enabled: root.p >= 1
                    Glide {}
                }
                Behavior on width {
                    enabled: root.p >= 1
                    Glide {}
                }
                Behavior on height {
                    enabled: root.p >= 1
                    Glide {}
                }

                Crystal {
                    anchors.fill: parent
                    cut: 14
                    sweep: false
                    tint: Theme.panel
                    tintTop: Theme.panelTop
                }
                Rectangle {
                    anchors.fill: parent
                    visible: plate.aimed
                    color: Theme.alpha(Theme.accent, 0.12)
                    border.width: 1.5
                    border.color: Theme.accent
                }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: plate.space ? Qt.PointingHandCursor : Qt.ArrowCursor
                    onClicked: if (plate.space)
                        root.go(plate.space)
                }
                Row {
                    x: 16
                    height: 40
                    spacing: 9
                    Txt {
                        anchors.verticalCenter: parent.verticalCenter
                        text: plate.space ? Figures.workspace(plate.space.index) : "✦"
                        font.pixelSize: 20
                        weight: Font.DemiBold
                        color: plate.space?.active ? Theme.accent : Theme.text1
                    }
                    Txt {
                        anchors.verticalCenter: parent.verticalCenter
                        visible: text !== ""
                        width: Math.min(implicitWidth, Math.max(0, plate.width - 130))
                        elide: Text.ElideRight
                        text: !plate.space ? "" : root.groups[plate.index]?.fresh ? I18n.t("winFresh") : plate.space.focused ? I18n.t("winHere") : plate.space.name !== String(plate.space.index) ? plate.space.name : ""
                        font.pixelSize: 12
                        color: Theme.text3
                    }
                }
                // The new desktop, waiting for its first window.
                Loader {
                    active: root.groups[plate.index]?.fresh === true
                    x: 16
                    y: 44
                    width: plate.width - 32
                    height: plate.height - 60
                    sourceComponent: FreshSpot {
                        aimed: plate.aimed
                    }
                }
                Txt {
                    anchors.right: parent.right
                    anchors.rightMargin: 16
                    height: 40
                    verticalAlignment: Text.AlignVCenter
                    text: Compositor.manyScreens ? plate.space?.output ?? "" : ""
                    font.pixelSize: 11
                    color: Theme.text3
                }
            }
        }

        PickFrame {
            readonly property var box: root.places[root.pick] ?? null
            tight: true
            visible: !!box && !root.target
            epoch: box?.n ?? 0
            x: (box?.x ?? 0) - 5
            y: (box?.y ?? 0) - 5
            width: (box?.w ?? 0) + 10
            height: (box?.h ?? 0) + 10
            opacity: Math.max(0, root.p * 5 - 4) * (1 - root.q)
            Behavior on x {
                enabled: root.p >= 1
                NumberAnimation {
                    duration: Theme.t200
                    easing.type: Easing.OutCubic
                }
            }
            Behavior on y {
                enabled: root.p >= 1
                NumberAnimation {
                    duration: Theme.t200
                    easing.type: Easing.OutCubic
                }
            }
        }

        // ── The windows
        Repeater {
            model: rows

            delegate: WindowCard {
                id: card
                required property var model
                required property int index
                readonly property string key: card.model.key
                readonly property var box: root.places[card.key] ?? null
                // Top rows first, and from the middle outward.
                readonly property real late: 0.16 + 0.22 * Math.min(1, (card.box?.y ?? 0) / Math.max(1, room.height)) + 0.12 * Math.abs(((card.box?.x ?? 0) + (card.box?.w ?? 0) / 2) / Math.max(1, room.width) - 0.5) * 2
                win: root.held[card.key] ?? null
                now: card.win?.toplevel?.activated === true
                picked: root.pick === card.key
                drawn: root.drawn
                movable: Compositor.moves
                serial: card.index + 1
                visible: !!card.box
                z: card.lifted ? 5 : 1
                x: card.box?.x ?? 0
                y: card.box?.y ?? 0
                width: card.box?.w ?? 0
                pictureHeight: card.box?.h ?? 0
                come: Math.max(0, Math.min(1, (root.p - card.late) / 0.5))
                go: root.q
                onPointed: root.pick = card.key
                onChosen: root.enter(card.key)
                onClosing: root.shut(card.key)
                onDragged: at => root.target = root.spaceAt(at)
                onDropped: at => root.letGo(card.key, at)
                Behavior on x {
                    enabled: root.p >= 1
                    NumberAnimation {
                        duration: Theme.menu
                        easing.type: Easing.OutCubic
                    }
                }
                Behavior on y {
                    enabled: root.p >= 1
                    NumberAnimation {
                        duration: Theme.menu
                        easing.type: Easing.OutCubic
                    }
                }
                Behavior on width {
                    enabled: root.p >= 1
                    NumberAnimation {
                        duration: Theme.menu
                        easing.type: Easing.OutCubic
                    }
                }
            }
        }
        Txt {
            anchors.centerIn: parent
            visible: root.count === 0
            opacity: root.p * (1 - root.q)
            text: I18n.t("winNone")
            font.pixelSize: 16
            color: Theme.text2
        }
    }

    // ── The workspaces, and the keys
    Column {
        id: foot
        anchors.horizontalCenter: parent.horizontalCenter
        y: root.height - height - 22
        spacing: 14
        opacity: Math.min(1, Math.max(0, root.p * 3 - 1.6)) * (1 - root.q)

        Row {
            id: strip
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 8

            Repeater {
                model: root.slots

                delegate: Rectangle {
                    id: chip
                    required property var modelData
                    readonly property var space: chip.modelData
                    readonly property bool aimed: root.same(root.target, chip.space)
                    width: 54
                    height: 40
                    color: chip.aimed ? Theme.alpha(Theme.accent, 0.25) : tap.containsMouse ? Theme.hover : Theme.alpha(Theme.deepest, 0.6)
                    border.width: 1
                    border.color: chip.aimed || chip.space.focused ? Theme.accent : Theme.alpha(Theme.khaki, 0.35)

                    Txt {
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: 5
                        text: Figures.workspace(chip.space.index)
                        font.pixelSize: 16
                        weight: Font.Medium
                        color: chip.space.focused ? Theme.accent : chip.space.windows !== 0 ? Theme.text1 : Theme.text3
                    }
                    Row {
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: 30
                        spacing: 4
                        Repeater {
                            model: Math.max(0, Math.min(5, chip.space.windows ?? 0))
                            Rectangle {
                                width: 4
                                height: 4
                                rotation: 45
                                antialiasing: true
                                color: chip.space.focused ? Theme.accent : Theme.khaki
                            }
                        }
                    }
                    MouseArea {
                        id: tap
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.go(chip.space)
                    }
                }
            }
            // One more. A click makes it; a window let go on it moves there.
            Rectangle {
                id: plus
                visible: Compositor.moves
                width: 54
                height: 40
                color: plus.lit ? Theme.alpha(Theme.accent, 0.25) : plusTap.containsMouse ? Theme.hover : Theme.alpha(Theme.deepest, 0.6)
                readonly property bool lit: root.overPlus || root.fresh !== null
                border.width: 1
                border.color: plus.lit ? Theme.accent : Theme.alpha(Theme.khaki, 0.35)
                Accessible.role: Accessible.Button
                Accessible.name: I18n.t("winKeyNew")

                Icon {
                    anchors.centerIn: parent
                    name: "plus"
                    size: 18
                    color: plus.lit || plusTap.containsMouse ? Theme.select : Theme.text2
                }
                MouseArea {
                    id: plusTap
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.make()
                }
            }
        }
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: Math.min(14, root.width / 100)

            Repeater {
                model: [["Enter", "winKeyGo"], ["Tab", "winKeyNext"], ["Del", "winKeyClose"]].concat(Compositor.moves ? [["N", "winKeyNew"], ["M", "winKeyMove"]] : [], [["1–9", "winKeySpace"]], Compositor.moves ? [["Ctrl 1–9", "winKeySend"]] : [], [["Esc", "lnKeyClose"]])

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
                        color: Theme.text3
                    }
                }
            }
        }
    }
}
