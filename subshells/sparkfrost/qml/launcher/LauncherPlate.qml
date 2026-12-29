pragma ComponentBehavior: Bound

import QtQuick
import "../common"
import "../bar"
import "../services"
import "../services/Ways.js" as Ways

// The launcher's plate, the same left and right of its middle: a line to type
// in with the bar's landscape on both sides, the tabs, two cards of one size
// (what it finds, and the picked thing in full), and the games under both.
// Ink or ice running down from the bar makes it (InkFall.qml). The keyboard
// never leaves the line; every key is read here.
Crystal {
    id: root

    property bool shown: false
    property real areaWidth: 1920
    property real areaHeight: 1080
    signal dismissed

    // Width, height, icons and covers in a row.
    readonly property var sizes: ({
            compact: [880, 640, 4, 7],
            normal: [1000, 742, 4, 8],
            large: [1240, 880, 5, 9]
        })
    readonly property var size: root.sizes[Settings.o.launcherSize] ?? root.sizes.normal
    readonly property bool full: Settings.o.launcherStyle !== "simple"
    readonly property bool leading: Settings.o.launcherLead
    readonly property int pad: 28
    readonly property int cardTop: 126
    readonly property int cardWidth: root.leading ? Math.floor((root.width - 2 * root.pad - 16) / 2) : root.width - 2 * root.pad
    readonly property int cardHeight: root.height - root.cardTop - 46 - (root.shelf ? root.shelfHeight + 12 : 0)
    readonly property int tilePer: root.leading ? root.size[2] : Math.round(root.size[2] * 1.5)
    readonly property int coverPer: root.size[3]
    // The games under both cards, on the first page.
    readonly property bool shelving: Settings.o.launcherShelf && Apps.games.length > 0
    readonly property bool shelf: root.rows.length > 0 && root.rows[root.rows.length - 1].shelf === true
    readonly property int shelfHeight: 30 + Math.round((root.width - 2 * root.pad) / root.coverPer * 1.42)
    readonly property bool shelved: root.shelf && root.row === root.rows.length - 1

    property string tab: "all"
    property int row: 0
    property int col: 0
    property int picks: 0
    // In the pane at the right, on this step.
    property bool inSteps: false
    property int step: 0
    // The other ways to open the picked program (services/Ways.js): the list
    // is open, what is chosen for this once, and whether to remember it.
    property bool inWays: false
    property var ways: []
    property bool keeping: false
    // A grave action asked for once; a second time runs it.
    property string armed: ""

    readonly property string query: field.text
    // Kept while it fades out, not worked on while closed.
    property var rows: []
    readonly property var wantedRows: root.shown ? root.build(root.query, root.tab) : null
    onWantedRowsChanged: if (root.wantedRows !== null) {
        // The same thing stays picked when the list around it changes (a
        // favourite added, a window closed).
        const id = root.picked?.id;
        root.rows = root.wantedRows;
        const r = id && root.picked?.id !== id ? root.rows.findIndex(l => (l.items ?? []).some(i => i.id === id)) : -1;
        if (r >= 0) {
            root.row = r;
            root.col = root.rows[r].items.findIndex(i => i.id === id);
        } else if (!root.canPick(root.row))
            root.home();
        else
            root.col = Math.min(root.col, root.rows[root.row].items.length - 1);
        root.settle();
    }
    readonly property var picked: root.rows[root.row]?.items?.[root.col] ?? null
    readonly property int found: root.rows.reduce((n, r) => n + (r.items?.length ?? 0), 0)

    // ── The lines of the list
    function chunk(kind, list, per) {
        const out = [];
        for (let i = 0; i < list.length; i += per)
            out.push({
                kind: kind,
                items: list.slice(i, i + per),
                per: per
            });
        return out;
    }
    function build(text, tab) {
        const q = text.trim(), per = root.tilePer, out = [];
        const head = key => out.push({
                kind: "head",
                text: I18n.t(key)
            });
        const list = items => items.forEach((it, i) => out.push({
                    kind: "item",
                    items: [it],
                    per: 1,
                    n: i + 1
                }));
        if (q === "") {
            if (tab === "all") {
                // As many as the card has room for.
                const room = root.height - root.cardTop - 46 - 16 - 34 - (root.shelving ? root.shelfHeight + 12 : 0);
                head("lnFavourites");
                if (Settings.o.launcherHome === "rows")
                    list(Apps.favourites(Math.max(9, Math.floor(room / 54))));
                else
                    out.push(...root.chunk("tiles", Apps.favourites(per * Math.max(1, Math.floor(room / 102))), per));
                if (root.shelving)
                    out.push({
                        kind: "covers",
                        items: Apps.games.slice(0, root.coverPer),
                        per: root.coverPer,
                        shelf: true
                    });
            } else if (tab === "apps") {
                out.push(...root.chunk("tiles", Apps.apps, per));
            } else if (tab === "games") {
                out.push(...root.chunk("covers", Apps.games, root.leading ? root.tilePer : root.coverPer));
            } else {
                list(Apps.search("", tab));
            }
            return out;
        }
        if (q.startsWith("?")) {
            const w = Apps.web(q.slice(1).trim());
            list(w && w.title !== "" ? [w] : []);
            return out;
        }
        if (q.startsWith("/")) {
            list(Apps.search(q.slice(1), "actions"));
            return out;
        }
        if (q.startsWith("=")) {
            list([Apps.calc(q)]);
            const past = Apps.pastSums();
            if (past.length > 0) {
                head("lnPast");
                list(past);
            }
            return out;
        }
        const alarm = tab === "all" ? Apps.alarmOf(q) : null;
        if (alarm || (tab === "all" && Alarms.asks(q))) {
            list([].concat(alarm ? [alarm] : [], Apps.search(q, tab)));
            const set = Apps.alarmsSet();
            if (set.length > 0) {
                head("alSet");
                list(set);
            }
            if (out.length > 0)
                return out;
        }
        const sum = tab === "all" ? Apps.sumOf(q) : null;
        const hits = Apps.search(q, tab);
        const web = tab === "all" ? Apps.web(q) : null;
        list([].concat(sum ? [sum] : [], hits, web ? [web] : []));
        return out;
    }
    function heightOf(line) {
        switch (line?.kind) {
        case "head":
            return 34;
        case "tiles":
            return 102;
        case "covers":
            return Math.round((list.width - 16) / line.per * 1.42);
        }
        return 54;
    }

    // ── Picking
    function canPick(i) {
        return (root.rows[i]?.items?.length ?? 0) > 0;
    }
    function pick(r, c) {
        if (!root.canPick(r))
            return;
        const col = Math.max(0, Math.min(root.rows[r].items.length - 1, c));
        if (r === root.row && col === root.col)
            return;
        root.row = r;
        root.col = col;
        root.inSteps = false;
        root.inWays = false;
        root.armed = "";
        root.picks++;
        root.settle();
        root.reach();
    }
    // A list moves its current line by itself when lines come and go; this
    // puts it back.
    function settle() {
        list.forceLayout();
        list.currentIndex = root.shelved ? -1 : root.row;
    }
    function home() {
        root.row = Math.max(0, root.rows.findIndex(r => (r.items?.length ?? 0) > 0));
        root.col = 0;
        root.inSteps = false;
        root.inWays = false;
        root.armed = "";
        root.picks++;
        glide.stop();
        root.settle();
        list.positionViewAtBeginning();
    }
    function moveRow(by) {
        let r = root.row;
        do {
            r += by;
        } while (r >= 0 && r < root.rows.length && !root.canPick(r));
        if (!root.canPick(r)) {
            // Past an end: up shows the first heading, a list goes round.
            if (by < 0)
                root.slide(() => list.positionViewAtBeginning());
            return;
        }
        // Straight up or down, whatever the number of columns; the shelf is
        // as wide as both cards.
        const from = root.rows[root.row], to = root.rows[r];
        const a = from?.per ?? 1, b = to.per, wide = l => l?.shelf || !root.leading ? 1 : 0.5;
        root.pick(r, a === b && wide(from) === wide(to) ? root.col : Math.floor(Math.min(0.999, (root.col + 0.5) / a * wide(from) / wide(to)) * b));
    }
    function moveCol(by) {
        const n = root.rows[root.row]?.items?.length ?? 0;
        if (root.col + by >= 0 && root.col + by < n) {
            root.pick(root.row, root.col + by);
            return;
        }
        const r = root.row + (by > 0 ? 1 : -1);
        if ((root.rows[r]?.per ?? 1) > 1)
            root.pick(r, by > 0 ? 0 : 99);
    }
    // The list glides to what was picked.
    function reach() {
        if (!root.shelved)
            root.slide(() => list.positionViewAtIndex(root.row, ListView.Contain));
    }
    function slide(place) {
        const was = list.contentY;
        glide.stop();
        list.forceLayout();
        place();
        const to = list.contentY;
        if (Theme.k <= 0 || Math.abs(to - was) < 1)
            return;
        list.contentY = was;
        glide.from = was;
        glide.to = to;
        glide.restart();
    }
    // The frame is there before the eye is.
    readonly property int glideTime: Math.max(1, Math.round(120 * Theme.k))
    property point pointer: Qt.point(-1, -1)
    function point(r, c, at) {
        // The first report after opening is only where the pointer rests.
        // Told from there, not from the last report: a fast mouse sends steps
        // of a pixel or less.
        if (root.pointer.x < 0)
            root.pointer = at;
        else if (Math.abs(at.x - root.pointer.x) + Math.abs(at.y - root.pointer.y) > 1.5) {
            root.pointer = at;
            root.pick(r, c);
        }
    }
    function press(r, c, button) {
        root.pick(r, c);
        if (button === Qt.RightButton) {
            const it = root.picked;
            if (it?.kind === "app" || it?.kind === "game")
                Apps.pin(it.id);
            return;
        }
        root.take(root.picked, null);
    }

    // ── The calculator
    readonly property bool calc: root.query.trim().startsWith("=") || root.picked?.kind === "sum"
    // Struck on the pad: at the cursor, with the "=" before it.
    function strike(what) {
        if (!root.query.trim().startsWith("="))
            field.text = "=" + field.text;
        if (what === "C") {
            field.text = "=";
        } else if (what === "⌫") {
            if (field.cursorPosition > 1)
                field.remove(field.cursorPosition - 1, field.cursorPosition);
        } else if (what === "=") {
            root.carry();
        } else {
            field.insert(Math.max(1, field.cursorPosition), what);
        }
        field.forceActiveFocus();
    }
    // Go on from the result.
    function carry() {
        const it = root.picked;
        if (it?.kind !== "sum" || it.open)
            return;
        Apps.keepSum(it);
        field.text = "=" + it.title;
    }
    // Begin a line with its sign ("=", "?", "/"), for the mouse.
    function begins(sign) {
        const rest = field.text.trim().replace(/^[=?\/]\s*/, "");
        field.text = field.text.trim().startsWith(sign) ? rest : sign + rest;
        field.forceActiveFocus();
    }

    // ── Doing
    readonly property var steps: {
        const it = root.picked;
        if (!it)
            return [];
        const out = [], open = Apps.windowsOf(it);
        const add = (text, icon, run, more) => out.push(Object.assign({
                text: text,
                icon: icon,
                run: run
            }, more ?? {}));
        if (root.inWays) {
            const ws = Ways.workspace(root.ways);
            add(I18n.t("lnOpenSo"), "arrowUpRight", () => root.take(it, null));
            for (const w of Apps.waysFor(it)) {
                if (w.name === "ws")
                    add(I18n.t("lnWay_ws").replace("%1", ws > 0 ? ws : "–"), w.icon, () => root.setWays(Ways.turnWorkspace(root.ways, 1)), {
                        turn: by => root.setWays(Ways.turnWorkspace(root.ways, by)),
                        checked: ws > 0,
                        note: I18n.t("lnWayNote_ws")
                    });
                else
                    add(I18n.t("lnWay_" + w.name), w.icon, () => root.setWays(Ways.toggle(root.ways, w.name)), {
                        checked: root.ways.includes(w.name),
                        note: I18n.t("lnWayNote_" + w.name)
                    });
            }
            add(I18n.t("lnWaysKeep"), "star", () => {
                root.keeping = !root.keeping;
                Apps.keepWays(it.id, root.keeping ? root.ways : []);
            }, {
                checked: root.keeping,
                note: I18n.t("lnWaysKeepNote")
            });
            add(I18n.t("lnWaysBack"), "chevronLeft", () => root.closeWays());
            return out;
        }
        const first = {
            app: ["lnOpen", "arrowUpRight"],
            game: ["lnPlay", "play"],
            window: ["lnGo", "arrowUpRight"],
            action: ["lnRun", it.glyph],
            alarm: ["alStart", "alarm"],
            alarmOn: ["alDrop", "x"],
            copy: ["clipAgain", "copy"],
            web: ["lnSearch", "search"]
        }[it.kind];
        if (it.kind === "sum") {
            if (!it.open) {
                add(I18n.t("lnCopy"), "check", () => root.take(it, null));
                add(I18n.t("lnCarry"), "chevronRight", () => root.carry());
            }
            return out;
        }
        add(root.armed === it.id ? I18n.t("confirm") : I18n.t(first[0]), first[1], () => root.take(it, null));
        if (it.kind === "app")
            add(I18n.t("lnWays"), "sliders", () => root.openWays(), {
                note: ""
            });
        const hide = Privacy.titles;
        for (const [n, w] of open.slice(0, 3).entries())
            add(!hide ? I18n.t("lnGoTo").replace("%1", w.title) : I18n.t("lnGoWindow") + (open.length > 1 ? " " + (n + 1) : ""), "layout", () => root.take(w, null));
        if (it.kind === "app")
            for (const a of Array.from(it.entry.actions ?? []).slice(0, 6))
                add(a.name, "chevronRight", () => root.take(it, a));
        if (it.kind === "app" || it.kind === "game")
            add(I18n.t(Apps.pinned(it.id) ? "lnUnpin" : "lnPin"), "star", () => Apps.pin(it.id));
        if (it.kind === "copy") {
            add(I18n.t("clipDrop"), "x", () => Copied.drop(it));
            add(I18n.t("clipClear"), "trash", () => Copied.clear());
        }
        if (it.kind === "window")
            add(I18n.t("lnClose"), "x", () => it.window.close());
        return out;
    }
    function openWays() {
        const it = root.picked;
        if (it?.kind !== "app")
            return;
        root.ways = Apps.waysOf(it.id);
        root.keeping = root.ways.length > 0;
        root.inWays = true;
        root.inSteps = true;
        root.step = 1;
    }
    function closeWays() {
        root.inWays = false;
        root.step = 1;
    }
    function setWays(ways) {
        root.ways = ways;
        if (root.keeping)
            Apps.keepWays(root.picked.id, ways);
    }
    function take(item, action) {
        if (!item || !root.shown)
            return;
        if (item.grave && root.armed !== item.id) {
            root.armed = item.id;
            return;
        }
        if (item.kind === "copy" || item.kind === "alarm") {
            Apps.open(item, null);
            root.dismissed();
            return;
        }
        if (item.kind === "alarmOn") {
            Apps.open(item, null);
            return;
        }
        if (item.kind === "sum") {
            if (item.open)
                return;
            Apps.open(item, null);
            root.dismissed();
            return;
        }
        const ways = root.inWays && item.kind === "app" && item.id === root.picked?.id ? root.ways : null;
        root.dismissed();
        // Once the keyboard is given back, so a window can take it.
        Qt.callLater(() => Apps.open(item, action, ways));
    }

    readonly property var tabs: ["all", "apps"].concat(Settings.o.launcherGames && Apps.games.length > 0 ? ["games"] : [], Settings.o.clipKeep ? ["copied"] : [], ["windows", "actions"])
    function turn(by) {
        const n = root.tabs.length;
        root.show(root.tabs[(root.tabs.indexOf(root.tab) + by + n) % n]);
    }
    function show(tab) {
        root.tab = tab;
        root.home();
    }

    function key(event) {
        const ctrl = event.modifiers & Qt.ControlModifier, alt = event.modifiers & Qt.AltModifier, shift = event.modifiers & Qt.ShiftModifier;
        const wide = (root.rows[root.row]?.per ?? 1) > 1;
        const k = event.key;
        event.accepted = true;
        if (k === Qt.Key_Escape) {
            if (root.inWays)
                root.closeWays();
            else if (root.inSteps)
                root.inSteps = false;
            else if (root.query !== "")
                field.text = "";
            else
                root.dismissed();
        } else if (ctrl && (k === Qt.Key_Tab || k === Qt.Key_PageDown)) {
            root.turn(1);
        } else if (ctrl && (k === Qt.Key_Backtab || k === Qt.Key_PageUp)) {
            root.turn(-1);
        } else if (k === Qt.Key_Tab || k === Qt.Key_Backtab) {
            const n = root.steps.length;
            if (root.calc)
                root.carry();
            else if (!root.leading)
                root.turn(k === Qt.Key_Tab ? 1 : -1);
            else if (!root.inSteps && n > 1) {
                root.inSteps = true;
                root.step = k === Qt.Key_Tab ? 1 : n - 1;
            } else if (root.inSteps) {
                root.inSteps = false;
                root.inWays = false;
            }
        } else if (shift && root.leading && !root.inWays && (k === Qt.Key_Return || k === Qt.Key_Enter)) {
            root.openWays();
        } else if (k === Qt.Key_Return || k === Qt.Key_Enter) {
            if (root.inSteps)
                root.steps[root.step]?.run();
            else
                root.take(root.picked, null);
        } else if (k === Qt.Key_Down || (ctrl && (k === Qt.Key_J || k === Qt.Key_N))) {
            if (root.inSteps)
                root.step = Math.min(root.steps.length - 1, root.step + 1);
            else
                root.moveRow(1);
        } else if (k === Qt.Key_Up || (ctrl && (k === Qt.Key_K || k === Qt.Key_P))) {
            if (root.inSteps)
                root.step = Math.max(0, root.step - 1);
            else
                root.moveRow(-1);
        } else if (k === Qt.Key_PageDown || k === Qt.Key_PageUp) {
            for (let i = 0; i < 4; i++)
                root.moveRow(k === Qt.Key_PageDown ? 1 : -1);
        } else if (root.inSteps && (k === Qt.Key_Left || k === Qt.Key_Right)) {
            const turn = root.steps[root.step]?.turn;
            if (turn)
                turn(k === Qt.Key_Right ? 1 : -1);
            else if (k === Qt.Key_Left && root.inWays)
                root.closeWays();
            else if (k === Qt.Key_Left)
                root.inSteps = false;
        } else if (wide && root.query === "" && (k === Qt.Key_Left || k === Qt.Key_Right)) {
            root.moveCol(k === Qt.Key_Right ? 1 : -1);
        } else if ((k === Qt.Key_Right || k === Qt.Key_End) && !shift && field.cursorPosition === field.text.length && ghost.rest !== "") {
            field.text = field.text + ghost.rest;
        } else if (alt && k >= Qt.Key_1 && k <= Qt.Key_9) {
            const all = [].concat(...root.rows.map((r, i) => (r.items ?? []).map((_, c) => [i, c])));
            const at = all[k - Qt.Key_1];
            if (at) {
                root.pick(at[0], at[1]);
                root.take(root.picked, null);
            }
        } else if (ctrl && k === Qt.Key_D) {
            const it = root.picked;
            if (it?.kind === "app" || it?.kind === "game")
                Apps.pin(it.id);
        } else {
            event.accepted = false;
        }
    }

    onShownChanged: {
        if (root.shown)
            root.begin();
        else
            fall.leave();
    }
    Component.onCompleted: root.begin()
    function begin() {
        if (!root.shown)
            return;
        field.text = "";
        root.tab = "all";
        root.pointer = Qt.point(-1, -1);
        root.home();
        field.forceActiveFocus();
        fall.come();
    }

    // ── The plate
    cut: 14
    tint: Theme.panel
    tintTop: Theme.panelTop
    scene: root.full
    sceneSeed: 0.62
    sceneCentred: true
    // The ice editions' orbits stand on one side only.
    constellation: Theme.ryoku
    sceneRunning: root.shown
    anchor: 0.5
    art: Settings.o.panelArt !== "" ? "file://" + encodeURI(Settings.o.panelArt) : ""
    artOpacity: Settings.o.panelArtOpacity / 100
    artPlay: root.shown
    width: Math.min(root.leading ? root.size[0] : Math.round(root.size[0] * 0.72), root.areaWidth - 48)
    height: Math.min(root.size[1], root.areaHeight - 48)
    x: Math.round((root.areaWidth - width) / 2)
    y: Settings.o.launcherPlace === "top" ? Math.min(Theme.barHeight + 26, root.areaHeight - height - 12) : Math.round((root.areaHeight - height) / 2)
    opacity: fall.shows
    // Over the ink it comes from.
    z: 1
    transform: Translate {
        y: fall.flowing ? 0 : 14 * (1 - fall.shows)
    }

    // Clicks between things do not fall through and close it.
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
    }

    // ── The season and the weather outside, as in the bar
    ShaderEffect {
        id: shed
        anchors.fill: parent
        visible: root.full && Settings.o.launcherFall > 0 && GraphicsInfo.api !== GraphicsInfo.Software
        readonly property vector2d size: Qt.vector2d(width, height)
        readonly property vector4d season: land.season
        readonly property vector4d air: land.air
        readonly property vector2d up: land.up
        readonly property real t: land.t
        readonly property real gone: land.gone
        readonly property real strength: Settings.o.launcherFall / 100
        readonly property real cut: root.cut
        readonly property color paper: land.paper
        readonly property color ink: land.ink
        readonly property color accent: land.accent
        readonly property color fire: land.fire
        fragmentShader: Qt.resolvedUrl("../shaders/seasonfall.frag.qsb")
    }
    Landscape {
        id: land
        x: 3
        y: 3
        width: root.width - 6
        height: 72
        visible: root.full && (Settings.o.launcherSky || shed.visible)
        opacity: Settings.o.launcherSky ? 1 : 0
        free: 1
        land: 1
        // The mountain and the gate stand on one side only.
        sights: false
        born: fall.cut
        gapL: Qt.vector2d(6, line.x - 10)
        gapR: Qt.vector2d(line.x + line.width + 4, width - 6)
        box: Qt.vector2d(line.x - 3, line.x + line.width - 3)
        ink: Theme.ryoku ? Theme.khaki : Theme.text2
    }

    // ── The line
    MarkedBox {
        x: line.x
        y: line.y
        width: line.width
        height: line.height
        lit: root.query !== "" || mark.hit > 0
    }
    Item {
        id: line
        anchors.horizontalCenter: parent.horizontalCenter
        y: 14
        width: Math.round(root.width * (root.leading ? 0.48 : 0.6))
        height: 48

        Item {
            id: mark
            x: 12
            width: 30
            height: 30
            anchors.verticalCenter: parent.verticalCenter

            // A key struck: the mark answers.
            property real hit: 0
            NumberAnimation {
                id: strike
                target: mark
                property: "hit"
                from: 1
                to: 0
                duration: Theme.t500
                easing.type: Easing.OutCubic
            }
            Loader {
                anchors.centerIn: parent
                active: Theme.ryoku
                sourceComponent: RyokuMark {
                    size: 24
                    tip: Theme.accent
                    scale: 1 + 0.14 * mark.hit
                }
            }
            Star {
                visible: !Theme.ryoku
                anchors.centerIn: parent
                size: 26
                color: Theme.select
                glow: 0.35 + 0.6 * mark.hit + 0.08 * Math.sin(breath.t * 1.6)
                rotation: 45 * mark.hit
                scale: 1 + 0.2 * mark.hit
            }
            Pulse {
                id: breath
                anchors.fill: parent
                want: root.shown
            }
        }

        TextInput {
            id: field
            x: 54
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - x - 16
            clip: true
            font.family: Theme.sans
            font.pixelSize: 20
            color: Theme.text1
            selectionColor: Theme.alpha(Theme.accent, 0.4)
            selectedTextColor: Theme.text1
            focus: true
            Accessible.role: Accessible.EditableText
            Accessible.name: I18n.t("lnAsk")
            onTextChanged: {
                // Once what it finds is in.
                Qt.callLater(root.home);
                Apps.work(field.text);
                if (Theme.k > 0 && field.text !== "")
                    strike.restart();
            }
            Keys.priority: Keys.BeforeItem
            Keys.onPressed: event => root.key(event)

            cursorDelegate: Rectangle {
                width: 2
                color: Theme.accent
                visible: field.activeFocus
                opacity: 0.65 + 0.35 * Math.sin(breath.t * 4)
            }
        }
        Txt {
            x: field.x + 6
            anchors.verticalCenter: parent.verticalCenter
            width: field.width - 6
            visible: field.text === ""
            text: I18n.t("lnAsk")
            font.pixelSize: 20
            color: Theme.text3
        }
        // The rest of the first name found, faint after what is typed.
        Txt {
            id: ghost
            readonly property string rest: {
                const t = root.rows[0]?.items?.[0];
                const q = field.text;
                return q !== "" && (t?.kind === "app" || t?.kind === "game") && t.title.toLowerCase().startsWith(q.toLowerCase()) ? t.title.slice(q.length) : "";
            }
            x: field.x + Math.min(field.width, field.contentWidth)
            anchors.verticalCenter: parent.verticalCenter
            width: Math.max(0, field.width - field.contentWidth)
            text: ghost.rest
            font.pixelSize: 20
            color: Theme.alpha(Theme.text1, 0.28)
        }
    }
    // The rule under it lights from the middle as you type.
    Rectangle {
        x: root.pad
        y: 76
        width: root.width - 2 * root.pad
        height: 1
        color: Theme.alpha(Theme.text1, 0.16)
        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            width: parent.width * (root.query === "" ? 0.24 : Math.min(1, 0.3 + root.query.length * 0.09))
            height: 2
            opacity: 0.55 + 0.45 * mark.hit
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop {
                    position: 0
                    color: "transparent"
                }
                GradientStop {
                    position: 0.5
                    color: Theme.accent
                }
                GradientStop {
                    position: 1
                    color: "transparent"
                }
            }
            Behavior on width {
                NumberAnimation {
                    duration: Theme.t500
                    easing.type: Easing.OutCubic
                }
            }
        }
    }

    Reveal {
        x: root.pad
        y: 84
        width: root.width - 2 * root.pad
        height: 32
        PageTabs {
            anchors.horizontalCenter: parent.horizontalCenter
            width: Math.min(parent.width, 124 * root.tabs.length)
            height: 32
            options: root.tabs.map(t => ({
                        label: I18n.t("lnTab_" + t),
                        value: t
                    }))
            current: root.tab
            onPicked: v => {
                root.show(v);
                field.forceActiveFocus();
            }
        }
    }

    // ── What was found
    Reveal {
        x: root.pad
        y: root.cardTop
        width: root.cardWidth
        height: root.cardHeight
        order: 1

        PlateCard {
            anchors.fill: parent
        }
        ListView {
            id: list
            // Room for the frame's corners.
            x: 4
            y: 8
            width: parent.width - 8
            height: parent.height - 16
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            Component.onCompleted: Theme.still(this)
            cacheBuffer: 200
            // A number, so a new list changes the lines instead of remaking them.
            model: root.rows.length - (root.shelf ? 1 : 0)
            keyNavigationEnabled: false
            highlightFollowsCurrentItem: false
            onMovementStarted: glide.stop()

            delegate: Item {
                id: slot
                required property int index
                width: list.width
                height: root.heightOf(root.rows[slot.index])
                z: 1
                LauncherRow {
                    x: 8
                    width: parent.width - 16
                    height: parent.height
                    line: root.rows[slot.index] ?? null
                    at: slot.index
                    plate: root
                }
            }

            PickFrame {
                id: frame
                parent: list.contentItem
                z: 0
                visible: root.picked !== null && !root.shelved
                epoch: root.picks
                tight: spot.line?.kind === "covers"
                opacity: root.inSteps ? 0.45 : 1

                // Holds its place while the line it goes to is being made.
                QtObject {
                    id: spot
                    readonly property var line: root.rows[root.row] ?? null
                    readonly property Item on: list.currentItem
                    readonly property real cell: (list.width - 16) / (spot.line?.per ?? 1)
                    readonly property real inset: spot.line?.kind === "covers" ? 5 : (spot.line?.kind === "tiles" ? 3 : 2)
                }
                x: 8 + root.col * spot.cell + spot.inset
                y: (spot.on?.y ?? 0) + spot.inset
                width: spot.cell - 2 * spot.inset
                height: Math.max(10, root.heightOf(spot.line) - 2 * spot.inset)

                Behavior on x {
                    enabled: root.shown && root.picks > 1
                    NumberAnimation {
                        duration: root.glideTime
                        easing.type: Easing.OutCubic
                    }
                }
                Behavior on y {
                    enabled: root.shown && root.picks > 1
                    NumberAnimation {
                        duration: root.glideTime
                        easing.type: Easing.OutCubic
                    }
                }
                Behavior on width {
                    NumberAnimation {
                        duration: root.glideTime
                        easing.type: Easing.OutCubic
                    }
                }
                Behavior on height {
                    NumberAnimation {
                        duration: root.glideTime
                        easing.type: Easing.OutCubic
                    }
                }
            }
            NumberAnimation {
                id: glide
                target: list
                property: "contentY"
                duration: root.glideTime
                easing.type: Easing.OutCubic
            }
        }
        Column {
            anchors.centerIn: parent
            visible: root.found === 0
            spacing: 12
            Icon {
                anchors.horizontalCenter: parent.horizontalCenter
                name: "search"
                size: 30
                color: Theme.khaki
            }
            Txt {
                anchors.horizontalCenter: parent.horizontalCenter
                text: I18n.t(root.tab === "copied" && root.query === "" ? "clipEmpty" : "lnNothing")
                color: Theme.text2
            }
        }
    }

    Loader {
        active: root.leading
        sourceComponent: Reveal {
            parent: root
            x: root.width - root.pad - width
            y: root.cardTop
            width: root.cardWidth
            height: root.cardHeight
            order: 1
            PlateCard {
                anchors.fill: parent
            }
            Loader {
                anchors.fill: parent
                active: root.calc || pad.item !== null
                id: pad
                visible: root.calc
                sourceComponent: CalcPad {
                    plate: root
                    item: root.picked?.kind === "sum" ? root.picked : null
                    typed: root.query
                }
            }
            LeadPane {
                visible: !root.calc
                width: parent.width
                height: parent.height
                item: root.picked
                number: root.numberOf(root.row, root.col)
                plate: root
            }
        }
    }
    // Which one it is, counted from the first.
    function numberOf(row, col) {
        let n = col + 1;
        for (let i = 0; i < row; i++)
            n += root.rows[i]?.items?.length ?? 0;
        return n;
    }

    // ── The games, under both cards
    Reveal {
        id: shelfBox
        x: root.pad
        y: root.height - 46 - root.shelfHeight
        width: root.width - 2 * root.pad
        height: root.shelfHeight
        visible: root.shelf
        order: 2
        readonly property var games: root.shelf ? root.rows[root.rows.length - 1] : null

        PlateHead {
            width: parent.width
            height: 30
            text: I18n.t("lnGames")
        }
        PickFrame {
            readonly property real cell: parent.width / root.coverPer
            visible: root.shelved
            tight: true
            epoch: root.picks
            opacity: root.inSteps ? 0.45 : 1
            x: (root.coverPer - (shelfBox.games?.items.length ?? 0)) / 2 * cell + root.col * cell + 5
            y: 35
            width: cell - 10
            height: root.shelfHeight - 40
            Behavior on x {
                enabled: root.shelved
                NumberAnimation {
                    duration: root.glideTime
                    easing.type: Easing.OutCubic
                }
            }
        }
        LauncherRow {
            y: 30
            width: parent.width
            height: root.shelfHeight - 30
            line: shelfBox.games
            at: root.rows.length - 1
            plate: root
        }
    }

    // ── The keys
    Row {
        id: hints
        anchors.horizontalCenter: parent.horizontalCenter
        y: root.height - 33
        spacing: root.width < 1100 ? 10 : 14
        Repeater {
            // The signs a line can begin with stay, whatever the width.
            model: root.calc ? [["Enter", "lnKeyCopy"], ["Tab", "lnKeyCarry"], ["Esc", "lnKeyClose"]] : [["Enter", "lnKeyOpen"]].concat(root.leading ? [["Shift Enter", "lnKeyWays"]] : [], [["Tab", root.leading ? "lnKeyMore" : "lnKeyTab"]], root.width < 940 ? [] : [["Ctrl D", "lnKeyPin"], ["Alt 1–9", "lnKeyQuick"]], [["=", "lnKeyCalc"], ["?", "lnKeyWeb"], ["/", "lnKeyDo"], ["Esc", "lnKeyClose"]]).filter(k => k[0] !== "?" || Apps.engines[Settings.o.launcherWeb])
            delegate: Row {
                id: hint
                required property var modelData
                readonly property bool sign: ["=", "?", "/"].includes(hint.modelData[0])
                spacing: 6
                Rectangle {
                    width: Math.max(18, cap.implicitWidth + 10)
                    height: 18
                    anchors.verticalCenter: parent.verticalCenter
                    color: hint.sign && way.containsMouse ? Theme.hover : Theme.alpha(Theme.deepest, 0.7)
                    border.width: 1
                    border.color: hint.sign && way.containsMouse ? Theme.accent : Theme.alpha(Theme.khaki, 0.4)
                    MouseArea {
                        id: way
                        width: hint.width
                        height: hint.height
                        enabled: hint.sign
                        hoverEnabled: true
                        cursorShape: hint.sign ? Qt.PointingHandCursor : Qt.ArrowCursor
                        onClicked: root.begins(hint.modelData[0])
                    }
                    Txt {
                        id: cap
                        anchors.centerIn: parent
                        text: hint.modelData[0]
                        mono: true
                        font.pixelSize: 10
                        color: Theme.gold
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
    Txt {
        x: root.pad
        y: root.height - 30
        visible: hints.x - x > width + 14
        text: "SF · LN-09"
        mono: true
        font.pixelSize: 9
        font.letterSpacing: 1.2
        color: Theme.alpha(Theme.text1, 0.4)
    }
    Txt {
        x: root.width - root.pad - width
        y: root.height - 30
        visible: hints.x - root.pad > width + 14
        text: I18n.t("lnFound").replace("%1", String(root.found).padStart(3, "0"))
        mono: true
        font.pixelSize: 9
        font.letterSpacing: 1.2
        color: Theme.alpha(Theme.text1, 0.4)
    }

    // ── The way in and out
    InkFall {
        id: fall
        parent: root.parent
        areaWidth: root.areaWidth
        areaHeight: root.areaHeight
        plateBox: Qt.rect(root.x, root.y, root.width, root.height)
        season: land.season
        want: Settings.o.launcherOpening
        flowing: root.full && Settings.o.launcherOpening !== "fade" && Theme.k > 0 && GraphicsInfo.api !== GraphicsInfo.Software
        // Its contents come in once the plate is there.
        onLanded: {
            root.bloom();
            ShellState.panelEpoch++;
        }
    }
}
