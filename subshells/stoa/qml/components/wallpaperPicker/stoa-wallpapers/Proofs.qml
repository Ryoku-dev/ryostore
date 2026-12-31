import QtQuick
import Quickshell
import Quickshell.Io
import Ryoku.Ui.Singletons
import shell.services as Ryoku
import "../../../kit"

// The library as black and white proofs in rows. The chosen one turns to colour, large, at the side.
Leaf {
    id: win
    name: "wallpapers"
    veil: 0.975
    readonly property string home: Quickshell.env("HOME")
    function real_(p) { return String(p || "").replace(/^~/, home) }
    property var library: []
    property bool read: false
    property string current: ""
    FileView {
        path: (Quickshell.env("XDG_CACHE_HOME") || win.home + "/.cache") + "/ryogami/wallpaper/index.json"
        watchChanges: true; printErrors: false
        onFileChanged: reload()
        onLoaded: {
            let all = [];
            try { all = Object.values(JSON.parse(text())) } catch (e) {}
            win.library = all.filter(e => e && e.path && (e.type === "static" || e.type === "video"))
                .map(e => ({ path: win.real_(e.path), name: String(e.name || e.path).replace(/^.*\//, "").replace(/\.[^.]+$/, ""), thumb: win.real_(e.thumb || e.thumb_sm || (e.type === "static" ? e.path : "")), video: e.type === "video", fav: !!e.favourite, tags: String(e.tags || "") }))
                .sort((a, b) => a.name.localeCompare(b.name, undefined, { numeric: true }));
            win.read = true; win.rest();
        }
        onLoadFailed: win.read = true
    }
    FileView {
        path: (Quickshell.env("XDG_STATE_HOME") || win.home + "/.local/state") + "/ryoku-wallpaper"
        watchChanges: true; printErrors: false
        onFileChanged: reload()
        onLoaded: { win.current = text().trim(); win.rest() }
    }
    property int tab: 0
    readonly property string query: search.text
    readonly property var list: library.filter(e => (tab !== 1 || e.fav) && (tab !== 2 || e.video) && (query === "" || (e.name + " " + e.tags).toLowerCase().includes(query.toLowerCase())))
    property int at: 0
    property bool moved: false
    readonly property var chosen: list[at] ?? null
    function rest() { if (!moved) at = Math.max(0, list.findIndex(e => e.path === current)) }
    onListChanged: if (query !== "" || tab) at = 0; else { moved = false; rest() }
    function go(n) { if (!list.length) return; moved = true; at = Math.max(0, Math.min(list.length - 1, n)) }
    property bool applied: false
    function apply() { if (!chosen || applied) return; applied = true; Ryoku.WallpaperApply.apply(chosen.path, ""); bye.start() }
    Timer { id: bye; interval: 420; onTriggered: win.ctl.hide() }
    onOpenChanged: if (open) { bye.stop(); applied = false; moved = false; search.text = ""; rest(); search.input.forceActiveFocus() }
    Component.onCompleted: search.input.forceActiveFocus()

    Item {
        id: page
        width: parent.width - Look.px(130); height: parent.height - Look.px(110); anchors.centerIn: parent
        MouseArea { anchors.fill: parent }
        readonly property real side: width * 0.4
        Worn { id: head; height: Look.px(54); width: Math.min(height * aspect, grid.width * 0.62); text: I18n.tr("Wallpapers"); shown: win.step(0) }
        Say { anchors { right: grid.right; rightMargin: Look.px(16) } y: head.height - height; voice: "gothic"; size: 40; text: String(win.list.length) }
        Field {
            id: search
            y: Look.px(74); width: Look.px(270); hint: I18n.tr("Find a wallpaper")
            Keys.onPressed: e => {
                e.accepted = true;
                if (e.key === Qt.Key_Escape) search.text !== "" ? search.text = "" : win.ctl.hide();
                else if (e.key === Qt.Key_Right) win.go(win.at + 1);
                else if (e.key === Qt.Key_Left) win.go(win.at - 1);
                else if (e.key === Qt.Key_Down) win.go(win.at + grid.cols);
                else if (e.key === Qt.Key_Up) win.go(win.at - grid.cols);
                else if (e.key === Qt.Key_Tab) win.tab = (win.tab + 1) % 3;
                else if (e.key === Qt.Key_Backtab) win.tab = (win.tab + 2) % 3;
                else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) win.apply();
                else e.accepted = false;
            }
        }
        Tabs { anchors { right: grid.right; rightMargin: Look.px(24) } y: Look.px(78); model: [I18n.tr("All"), I18n.tr("Favourites"), I18n.tr("Moving")]; index: win.tab; onChosen: i => { win.tab = i; search.input.forceActiveFocus() } }

        GridView {
            id: grid
            readonly property int cols: Math.max(2, Math.floor(width / Look.px(190)))
            y: Look.px(130); width: page.width - page.side - Look.px(50); height: parent.height - y; clip: true
            cellWidth: Math.floor(width / cols); cellHeight: Math.floor(cellWidth * 0.68)
            model: win.list.length; currentIndex: win.at; boundsBehavior: Flickable.StopAtBounds; highlightMoveDuration: Look.quick; cacheBuffer: Look.px(300)
            delegate: Item {
                id: card
                required property int index
                readonly property var w: win.list[index] ?? ({})
                readonly property bool on: win.at === index
                width: grid.cellWidth; height: grid.cellHeight; z: on ? 2 : 0; opacity: win.step(Math.min(index, 14) * 0.4)
                Accessible.role: Accessible.Button; Accessible.name: w.name ?? ""
                Etching {
                    anchors { fill: parent; margins: Look.px(8); bottomMargin: Look.px(22) } wide: 360; source: card.w.thumb ? "file://" + card.w.thumb : ""; light: Look.stone; dark: "#050505"
                    colour: card.on || area.containsMouse || Prefs.prints === "colour" ? 1 : 0; Behavior on colour { NumberAnimation { duration: Look.swift } }
                }
                Say { anchors { left: parent.left; right: parent.right; bottom: parent.bottom; leftMargin: Look.px(8); rightMargin: Look.px(8); bottomMargin: Look.px(6) } voice: "micro"; size: 9; color: card.on ? Look.paper : Look.dim; text: (card.w.path === win.current ? I18n.tr("In use") + "  " : "") + (card.w.name ?? "") }
                Scrawl { kind: "circle"; on: card.on; anchors { fill: parent; margins: -Look.px(1); bottomMargin: Look.px(12) } ink: Look.red; thick: Look.px(3.6); seed: card.index; hot: card.on }
                Icon { visible: card.w.video === true; anchors { right: parent.right; top: parent.top; margins: Look.px(12) } name: "play_arrow"; size: 18; color: "#FFFFFF" }
                MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: { card.on ? win.apply() : win.go(card.index); search.input.forceActiveFocus() } }
            }
        }
        Column {
            visible: win.read && win.list.length === 0; anchors.centerIn: grid; spacing: Look.px(10)
            Say { anchors.horizontalCenter: parent.horizontalCenter; voice: "serif"; text: win.library.length ? I18n.tr("Nothing matches") : I18n.tr("No wallpapers yet") }
            Say { visible: !win.library.length; anchors.horizontalCenter: parent.horizontalCenter; color: Look.ash; text: I18n.tr("Put pictures in your wallpaper folder, or get some in Ryogami.") }
        }

        Item {
            id: proof
            x: page.width - page.side; width: page.side; height: parent.height; visible: win.chosen !== null; opacity: win.step(4)
            Slip {
                id: sheet
                width: parent.width; height: Math.min(width * 0.66, parent.height * 0.6)
                Etching {
                    id: large
                    anchors.fill: parent; anchors.margins: Look.px(14); light: "#FFFFFF"; dark: "#000000"; wide: 1100
                    source: win.chosen ? "file://" + (win.chosen.video ? win.chosen.thumb : win.chosen.path) : ""
                    onStatusChanged: if (status === Image.Ready) bath.restart()
                    ParallelAnimation { id: bath; NumberAnimation { target: large; property: "colour"; from: 0; to: 1; duration: Look.ms(620); easing.type: Easing.InQuad } NumberAnimation { target: large; property: "shown"; from: 0.2; to: 1; duration: Look.ms(260) } }
                }
                Scrawl { on: win.applied; kind: "tick"; width: parent.width * 0.4; height: width * 0.8; anchors.centerIn: parent; ink: Look.red; thick: Look.px(14); span: 300 }
            }
            Worn { id: nm; y: sheet.height + Look.px(26); height: Look.px(40); width: Math.min(parent.width, height * aspect); text: String(win.chosen?.name ?? "").replace(/[-_]+/g, " ").slice(0, 28) }
            Say { y: nm.y + nm.height + Look.px(10); width: parent.width; color: Look.ash; text: win.chosen ? (win.chosen.video ? I18n.tr("Moving picture") : I18n.tr("Still picture")) + (win.chosen.tags ? "   " + win.chosen.tags : "") : "" }
            Say { y: nm.y + nm.height + Look.px(34); width: parent.width; wrapMode: Text.WordWrap; color: Look.dim; text: Prefs.board ? I18n.tr("The board and the poster cover it. Turn the board off in Stoa's settings to see it on the desktop.") : "" }
            Row {
                anchors.bottom: parent.bottom; spacing: Look.px(10)
                Key { width: Look.px(210); height: Look.px(40); size: 13; on: true; icon: "check"; text: win.chosen?.path === win.current ? I18n.tr("Keep this one") : I18n.tr("Use this one"); onClicked: win.apply() }
                Key { height: Look.px(40); size: 13; text: I18n.tr("Open Ryogami"); onClicked: { win.ctl.hide(); Quickshell.execDetached(["ryogami", "wallpaper", "collection", "wallpapers"]) } }
            }
        }
    }
}
