import QtQuick
import Quickshell
import Ryoku.Ui.Singletons
import shell.services as Ryoku
import "../../../kit"

// What you copied, line by line in a ledger; the open entry lies beside it as a large proof.
Leaf {
    id: win
    name: "clipboard"
    veil: 0.97
    property int tab: 0                    // all, text, pictures, kept
    property bool sure: false
    readonly property string query: search.text
    readonly property var list: Ryoku.Clipboard.entries.filter(e => e && (tab !== 1 || e.kind === "text") && (tab !== 2 || e.kind === "image") && (tab !== 3 || e.starred)
        && (query === "" || String(e.preview || e.mime).toLowerCase().includes(query.toLowerCase())))
    property int at: 0
    readonly property var chosen: list[at] ?? null
    readonly property int loose: Ryoku.Clipboard.entries.filter(e => e && !e.starred).length
    onListChanged: at = Math.max(0, Math.min(at, list.length - 1))
    onTabChanged: { at = 0; sure = false }
    onQueryChanged: at = 0
    function go(n) { if (list.length) at = Math.max(0, Math.min(list.length - 1, n)) }
    function copy() { if (!chosen || bye.running) return; Ryoku.Clipboard.copy(chosen.id); stamp.on = true; bye.start() }
    function star() { if (chosen) Ryoku.Clipboard.star(chosen.id, !chosen.starred) }
    function drop() { if (chosen) Ryoku.Clipboard.del(chosen.id) }
    function wipe() { if (!sure) { sure = true; calm.restart(); return } sure = false; Ryoku.Clipboard.clear() }
    Timer { id: bye; interval: 380; onTriggered: win.ctl.hide() }
    Timer { id: calm; interval: 3000; onTriggered: win.sure = false }
    onOpenChanged: if (open) { bye.stop(); stamp.on = false; sure = false; at = 0; search.text = ""; search.input.forceActiveFocus() }
    Component.onCompleted: search.input.forceActiveFocus()

    readonly property double now: clock.date.getTime()
    SystemClock { id: clock; precision: SystemClock.Minutes }
    function ago(ms) {
        if (!ms) return "";
        const m = Math.max(0, Math.floor((win.now - ms) / 60000));
        return m < 1 ? I18n.tr("now") : m < 60 ? I18n.tr("%1 min").arg(m) : m < 1440 ? I18n.tr("%1 h").arg(Math.floor(m / 60)) : I18n.tr("%1 d").arg(Math.floor(m / 1440));
    }
    function weight(n) { return n < 1024 ? n + " B" : n < 1048576 ? Math.round(n / 1024) + " KB" : (n / 1048576).toFixed(1) + " MB" }
    function isLink(e) { return e?.kind === "text" && /^https?:\/\/\S+$/.test(String(e.preview || "").trim()) }
    function kind(e) { return !e ? "" : e.kind === "image" ? I18n.tr("Picture") : e.kind === "binary" ? I18n.tr("File data") : isLink(e) ? I18n.tr("Link") : I18n.tr("Text") }
    function headline(e) { return e.kind === "text" ? String(e.preview || "").replace(/\s+/g, " ").trim() || I18n.tr("Blank text") : e.kind === "image" ? I18n.tr("Picture %1 × %2").arg(e.w || 0).arg(e.h || 0) : e.mime }

    Item {
        id: page
        width: Math.min(parent.width - Look.px(120), Look.px(1280)); height: Math.min(parent.height - Look.px(120), Look.px(800)); anchors.centerIn: parent
        MouseArea { anchors.fill: parent }
        readonly property real half: width * 0.52

        Worn { id: head; height: Look.px(58); width: Math.min(height * aspect, page.half - Look.px(110)); text: I18n.tr("Copied"); shown: win.step(0) }
        Say { anchors { right: rows.right; bottom: head.bottom } voice: "gothic"; size: 46; text: String(win.list.length).padStart(2, "0") }
        Field {
            id: search
            y: Look.px(78); width: page.half * 0.44; hint: I18n.tr("Find in what you copied")
            Keys.onPressed: e => {
                e.accepted = true;
                if (e.key === Qt.Key_Escape) search.text !== "" ? search.text = "" : win.ctl.hide();
                else if (e.key === Qt.Key_Down) win.go(win.at + 1);
                else if (e.key === Qt.Key_Up) win.go(win.at - 1);
                else if (e.key === Qt.Key_PageDown) win.go(win.at + 8);
                else if (e.key === Qt.Key_PageUp) win.go(win.at - 8);
                else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) win.copy();
                else if (e.key === Qt.Key_Tab) win.tab = (win.tab + 1) % 4;
                else if (e.key === Qt.Key_Backtab) win.tab = (win.tab + 3) % 4;
                else if (e.key === Qt.Key_Delete && search.text === "") win.drop();
                else if (e.key === Qt.Key_S && (e.modifiers & Qt.ControlModifier)) win.star();
                else e.accepted = false;
            }
        }
        Tabs { anchors { right: rows.right; rightMargin: Look.px(8) } y: Look.px(82); model: [I18n.tr("All"), I18n.tr("Text"), I18n.tr("Pictures"), I18n.tr("Kept")]; index: win.tab; onChosen: i => { win.tab = i; search.input.forceActiveFocus() } }

        ListView {
            id: rows
            y: Look.px(134); width: page.half; height: parent.height - y - Look.px(58); clip: true
            model: win.list.length; currentIndex: win.at; boundsBehavior: Flickable.StopAtBounds; highlightMoveDuration: Look.quick
            delegate: Item {
                id: row
                required property int index
                readonly property var e: win.list[index] ?? ({})
                readonly property bool on: win.at === index
                readonly property color ink: on ? Look.ground : Look.paper
                width: rows.width; height: Look.px(on ? 66 : 46); opacity: win.step(Math.min(index, 12) * 0.5)
                Behavior on height { NumberAnimation { duration: Look.quick; easing.type: Easing.OutCubic } }
                Accessible.role: Accessible.ListItem; Accessible.name: win.headline(e)
                Rectangle { height: parent.height; color: Look.paper; width: parent.width * run; property real run: row.on ? 1 : 0; Behavior on run { NumberAnimation { duration: Look.quick; easing.type: Easing.OutCubic } } }
                Rectangle { width: parent.width; height: 1; anchors.bottom: parent.bottom; color: Look.line }
                Say { x: Look.px(10); width: Look.px(44); anchors.verticalCenter: parent.verticalCenter; voice: "gothic"; size: row.on ? 32 : 22; color: row.on ? Look.ground : Look.dim; text: String(row.index + 1).padStart(2, "0") }
                Etching { id: mini; visible: row.e.kind === "image"; x: Look.px(62); width: visible ? parent.height * 1.3 : 0; height: parent.height - Look.px(10); anchors.verticalCenter: parent.verticalCenter; source: visible && row.e.thumb ? "file://" + row.e.thumb : ""; wide: 160; how: "dots" }
                Say { x: Look.px(62) + (mini.visible ? mini.width + Look.px(12) : 0); width: parent.width - x - Look.px(100); anchors.verticalCenter: parent.verticalCenter; size: 14; weight: row.on ? 680 : 460; color: row.ink; text: row.e.id !== undefined ? win.headline(row.e) : "" }
                Say { anchors { right: parent.right; rightMargin: Look.px(12); verticalCenter: parent.verticalCenter } voice: "micro"; size: 10; color: row.on ? Look.ground : Look.dim; text: win.ago(row.e.at) }
                Scrawl { visible: row.e.starred === true; on: visible; kind: "tick"; anchors { right: parent.right; rightMargin: Look.px(66); verticalCenter: parent.verticalCenter } width: Look.px(20); height: width; ink: row.on ? Look.red : Look.paper; thick: Look.px(2.4) }
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { win.at = row.index; search.input.forceActiveFocus() } onDoubleClicked: win.copy() }
            }
        }
        Column {
            visible: win.list.length === 0; anchors.centerIn: rows; spacing: Look.px(8)
            Etching { width: Look.px(210); height: Look.px(150); source: Look.art("hand"); how: "grain"; whole: true; anchors.horizontalCenter: parent.horizontalCenter; opacity: 0.8 }
            Say { anchors.horizontalCenter: parent.horizontalCenter; voice: "serif"; text: Ryoku.Clipboard.entries.length ? I18n.tr("Nothing matches") : I18n.tr("An empty hand. Copy something first.") }
        }
        Item {
            width: page.half; height: Look.px(34); anchors.bottom: parent.bottom
            Key { visible: win.loose > 0; danger: win.sure; on: win.sure; text: win.sure ? I18n.tr("Yes, clear %1").arg(win.loose) : I18n.tr("Clear all"); onClicked: { win.wipe(); search.input.forceActiveFocus() } }
            Say { anchors { right: parent.right; verticalCenter: parent.verticalCenter } voice: "micro"; text: I18n.tr("Ticked ones stay") }
        }

        // ---- the proof
        Item {
            id: proof
            x: page.half + Look.px(50); width: parent.width - x; height: parent.height; opacity: win.step(4); visible: win.chosen !== null
            Slip {
                id: sheet
                width: parent.width; height: parent.height - Look.px(128)
                Item {
                    anchors.fill: parent; anchors.margins: Look.px(26); clip: true
                    Etching { id: pic; visible: win.chosen?.kind === "image"; anchors.fill: parent; whole: true; source: visible && win.chosen?.thumb ? "file://" + win.chosen.thumb : ""; light: "#FFFFFF"; dark: "#000000"; colour: 1
                        // developed: dots first, then the picture itself
                        onSourceChanged: if (source != "") bath.restart()
                        NumberAnimation { id: bath; target: pic; property: "colour"; from: 0; to: 1; duration: Look.ms(700); easing.type: Easing.InQuad } }
                    Say {
                        visible: win.chosen?.kind === "text"; anchors.fill: parent; wrapMode: Text.Wrap; lineHeight: 1.15
                        readonly property int n: String(win.chosen?.preview || "").length
                        voice: n < 60 ? "serif" : "body"; fontSizeMode: n < 60 ? Text.Fit : Text.FixedSize; minimumPixelSize: 20; size: n < 24 ? 150 : n < 60 ? 64 : n < 200 ? 22 : 15; weight: 460
                        text: (win.chosen?.preview || "") + ((win.chosen?.size || 0) > n + 3 ? " …" : "")
                    }
                    Icon { visible: win.chosen?.kind === "binary"; anchors.centerIn: parent; name: "draft"; size: 110; color: Look.dim }
                }
                Scrawl { id: stamp; on: false; kind: "tick"; width: parent.width * 0.5; height: width * 0.8; anchors.centerIn: parent; ink: Look.red; thick: Look.px(16); span: 300 }
            }
            Row {
                y: sheet.height + Look.px(18); spacing: Look.px(28)
                Repeater {
                    model: [[I18n.tr("Kind"), win.kind(win.chosen)], [I18n.tr("Size"), win.weight(win.chosen?.size || 0)], [I18n.tr("Copied"), win.ago(win.chosen?.at)]]
                    Column { required property var modelData; Say { voice: "micro"; size: 9.5; text: modelData[0] } Say { voice: "wide"; size: 16; text: modelData[1] } }
                }
            }
            Row {
                anchors.bottom: parent.bottom; spacing: Look.px(10)
                Key { height: Look.px(40); width: Look.px(190); on: true; icon: "content_copy"; size: 13; text: I18n.tr("Copy again"); onClicked: win.copy() }
                Key { height: Look.px(40); icon: "check"; size: 13; on: win.chosen?.starred === true; text: I18n.tr("Keep"); onClicked: { win.star(); search.input.forceActiveFocus() } }
                Key { height: Look.px(40); icon: "delete"; size: 13; danger: true; text: I18n.tr("Delete"); onClicked: { win.drop(); search.input.forceActiveFocus() } }
            }
        }
    }
}
