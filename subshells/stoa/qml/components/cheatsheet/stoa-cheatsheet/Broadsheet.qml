import QtQuick
import Quickshell.Io
import Ryoku.Ui.Singletons
import "../../../kit"

// The shortcuts as a broadsheet: chapters in worn capitals, the one under the pointer set huge at the side.
Leaf {
    id: win
    name: "cheatsheet"
    veil: 0.985
    property var chapters: []
    property bool read: false
    property int at: 0
    property int row: 0
    readonly property string query: search.text
    readonly property var rows: {
        const q = win.query.trim().toLowerCase();
        if (!q) return win.chapters[win.at]?.binds ?? [];
        const out = [];
        for (const c of win.chapters) for (const b of c.binds)
            if ((I18n.tr(b.desc || b.label || "") + " " + (b.hint || "") + " " + (b.keys || []).join(" ")).toLowerCase().includes(q)) out.push(Object.assign({ chapter: c.name }, b));
        return out;
    }
    readonly property var chosen: rows[Math.min(row, rows.length - 1)] ?? null
    onRowsChanged: { row = 0; grid.contentY = 0 }
    function turn(n) { search.text = ""; if (chapters.length) at = (n + chapters.length) % chapters.length }
    readonly property var short_: ({ Left: "←", Right: "→", Up: "↑", Down: "↓", Return: "Enter", Escape: "Esc", Page_Up: "PgUp", Page_Down: "PgDn", BracketLeft: "[", BracketRight: "]", Comma: ",", Period: ".", Slash: "/", Minus: "−", Equal: "=" })
    function cap(k) { return short_[k] || k }
    Process {
        running: true
        command: ["ryoku-hub", "keybinds"]
        stdout: StdioCollector {
            onStreamFinished: {
                try { win.chapters = (JSON.parse(text).categories || []).map(c => ({ name: c.name, binds: (c.binds || []).filter(b => !b.disabled) })).filter(c => c.binds.length) } catch (e) { win.chapters = [] }
                win.read = true;
            }
        }
    }
    onOpenChanged: if (open) { search.text = ""; search.input.forceActiveFocus() }
    Component.onCompleted: search.input.forceActiveFocus()

    Item {
        id: page
        width: parent.width - Look.px(140); height: parent.height - Look.px(110); anchors.centerIn: parent
        MouseArea { anchors.fill: parent }
        Worn { id: head; width: parent.width; height: Math.min(Look.px(120), parent.height * 0.15); text: win.query ? I18n.tr("Found") : I18n.tr(win.chapters[win.at]?.name ?? "Keys"); shown: win.step(0); onTextChanged: slap.restart(); NumberAnimation { id: slap; target: head; property: "tear"; from: 0.7; to: 0; duration: Look.ms(320) } }
        Rectangle { y: head.height + Look.px(12); width: parent.width; height: Look.px(3); color: Look.paper }

        // ---- the chapters
        Column {
            id: index
            y: head.height + Look.px(34); width: Look.px(230); spacing: Look.px(3)
            Field {
                id: search
                width: parent.width; hint: I18n.tr("Find a shortcut")
                Keys.onPressed: e => {
                    e.accepted = true;
                    if (e.key === Qt.Key_Escape) search.text !== "" ? search.text = "" : win.ctl.hide();
                    else if (e.key === Qt.Key_Tab) win.turn(win.at + 1);
                    else if (e.key === Qt.Key_Backtab) win.turn(win.at - 1);
                    else if (e.key === Qt.Key_Down) win.row = Math.min(win.rows.length - 1, win.row + 1);
                    else if (e.key === Qt.Key_Up) win.row = Math.max(0, win.row - 1);
                    else e.accepted = false;
                }
            }
            Item { width: 1; height: Look.px(14) }
            Repeater {
                model: win.chapters
                Item {
                    id: ch
                    required property var modelData
                    required property int index
                    readonly property bool on: win.at === index && !win.query
                    width: index_.width; height: Math.min(Look.px(34), (page.height - head.height - Look.px(110)) / Math.max(1, win.chapters.length)); readonly property var index_: parent
                    Accessible.role: Accessible.PageTab; Accessible.name: I18n.tr(modelData.name); Accessible.selected: on
                    Say { anchors.verticalCenter: parent.verticalCenter; width: Math.min(implicitWidth, parent.width - Look.px(40)); id: chw; voice: "narrow"; size: ch.on ? 24 : 19; color: ch.on || chp.hot ? Look.paper : Look.dim; text: I18n.tr(ch.modelData.name) }
                    Say { anchors { right: parent.right; verticalCenter: parent.verticalCenter } voice: "gothic"; size: 18; color: ch.on ? Look.paper : Look.dim; text: String(ch.modelData.binds.length).padStart(2, "0") }
                    Scrawl { kind: "line"; on: ch.on; seed: ch.index; width: chw.width + Look.px(8); height: Look.px(8); x: -Look.px(4); anchors.bottom: parent.bottom; anchors.bottomMargin: -Look.px(3); ink: Look.red; thick: Look.px(3) }
                    Press { id: chp; anchors.fill: parent; onActed: { win.turn(ch.index); search.input.forceActiveFocus() } }
                }
            }
        }

        // ---- the lines
        ListView {
            id: grid
            x: Look.px(280); y: index.y; width: (parent.width - x) * 0.56; height: parent.height - y; clip: true
            model: win.rows.length; currentIndex: win.row; boundsBehavior: Flickable.StopAtBounds; highlightMoveDuration: Look.quick
            delegate: Item {
                id: line
                required property int index
                readonly property var b: win.rows[index] ?? ({ keys: [] })
                readonly property bool on: win.row === index
                readonly property string name: I18n.tr(b.desc || b.label || "")
                width: grid.width; height: Look.px(38)
                Accessible.role: Accessible.ListItem; Accessible.name: name + ": " + (b.keys || []).join(" + ")
                opacity: 0
                SequentialAnimation on opacity { PauseAnimation { duration: Look.ms(Math.min(line.index, 20) * 14) } NumberAnimation { to: 1; duration: Look.ms(90) } }
                Rectangle { anchors.fill: parent; color: line.on ? Look.paper : "transparent" }
                Rectangle { width: parent.width; height: 1; anchors.bottom: parent.bottom; color: Look.line }
                Say { x: Look.px(10); width: parent.width - x - keys.width - Look.px(26); anchors.verticalCenter: parent.verticalCenter; size: 14; weight: line.on ? 660 : 480; color: line.on ? Look.ground : Look.paper; text: line.name }
                Row {
                    id: keys
                    anchors { right: parent.right; rightMargin: Look.px(10); verticalCenter: parent.verticalCenter } spacing: Look.px(4)
                    Repeater {
                        model: line.b.keys || []
                        Rectangle { required property string modelData; width: Math.max(Look.px(24), t.implicitWidth + Look.px(12)); height: Look.px(24); color: "transparent"; border.width: 1; border.color: line.on ? Look.ground : Look.dim; Say { id: t; anchors.centerIn: parent; voice: "narrow"; stretch: 85; weight: 700; size: 11.5; color: line.on ? Look.ground : Look.paper; text: win.cap(modelData) } }
                    }
                }
                MouseArea { property point from: Qt.point(-1, -1); anchors.fill: parent; hoverEnabled: true; onPositionChanged: m => { const p = mapToItem(page, m.x, m.y); if (from.x >= 0 && Math.abs(p.x - from.x) + Math.abs(p.y - from.y) > 3) win.row = line.index; from = p } onClicked: win.row = line.index }
            }
        }
        Rectangle { visible: grid.visibleArea.heightRatio < 1; x: grid.x + grid.width + Look.px(8); width: Look.px(3); color: Look.dim; y: grid.y + grid.height * grid.visibleArea.yPosition; height: grid.height * grid.visibleArea.heightRatio }
        Say { visible: win.read && win.rows.length === 0; anchors.centerIn: grid; voice: "serif"; text: win.chapters.length ? I18n.tr("No shortcut by that name") : I18n.tr("No shortcuts to list") }

        // ---- the chosen one, set large
        Item {
            id: big
            x: grid.x + grid.width + Look.px(44); y: grid.y; width: parent.width - x; height: grid.height; visible: win.chosen !== null
            Etching { width: parent.width; height: Math.min(parent.height * 0.52, parent.height - words.height - Look.px(16)); visible: height > Look.px(110); anchors.bottom: parent.bottom; source: Look.art("hand"); how: "grain"; whole: true; opacity: 0.85 }
            Column {
                id: words
                width: parent.width; spacing: Look.px(6)
                Repeater {
                    model: win.chosen?.keys ?? []
                    Item {
                        id: k
                        required property string modelData
                        required property int index
                        readonly property int n: (win.chosen?.keys ?? []).length
                        height: Math.min(Look.px(120), big.height * 0.52 / Math.max(1, n)); width: Math.min(big.width, height * 0.9 * kw.aspect + Look.px(26))
                        Rectangle { anchors.fill: parent; color: k.index === k.n - 1 ? Look.paper : "transparent"; border.width: Look.px(2); border.color: Look.paper }
                        Worn { id: kw; anchors.fill: parent; anchors.margins: Look.px(9); text: win.cap(k.modelData); color: k.index === k.n - 1 ? Look.ground : Look.paper }
                        NumberAnimation on scale { from: 1.12; to: 1; duration: Look.ms(180); easing.type: Easing.OutBack }
                    }
                }
                Say { topPadding: Look.px(8); width: parent.width; wrapMode: Text.WordWrap; voice: "serif"; size: 24; text: win.chosen ? I18n.tr(win.chosen.desc || win.chosen.label || "") : "" }
                Say { width: parent.width; wrapMode: Text.WordWrap; color: Look.ash; visible: text !== ""; text: win.chosen?.chapter ? I18n.tr(win.chosen.chapter) : I18n.tr(win.chosen?.unhonored || win.chosen?.hint || "") }
            }
        }
    }
}
