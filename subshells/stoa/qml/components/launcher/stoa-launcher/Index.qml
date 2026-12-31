import QtQuick
import Quickshell
import Quickshell.Io
import Ryoku.Ui.Singletons
import "../../../kit"

// The index: what you type is set as the headline, what answers to it is listed in condensed type.
Leaf {
    id: win
    name: "launcher"
    veil: 0.965
    readonly property alias query: field.text
    readonly property int count: apps.results.length
    property int at: 0
    property bool gone_: false
    readonly property var current: verb ? null : apps.results[at] ?? null
    readonly property string verb: { const q = query.trim(); return apps.sum || q.startsWith("=") ? "sum" : q.startsWith(">") ? "shell" : q.startsWith("?") ? "web" : "" }
    readonly property real m: Math.round(Math.max(Look.px(36), width * 0.035))
    readonly property real leftW: Math.round(width * 0.46)

    // a pointer that lies still does not choose, also when the list changes under it
    property point rest: Qt.point(-1, -1)
    function moved(x, y) { const far = rest.x >= 0 && Math.hypot(x - rest.x, y - rest.y) > 6; if (rest.x < 0 || far) rest = Qt.point(x, y); return far }
    function go(d) { if (apps.results.length) win.at = Math.max(0, Math.min(apps.results.length - 1, win.at + d)) }
    function turn(d) { const l = apps.tabs, i = Math.max(0, l.findIndex(g => g.key === apps.tab)); apps.tab = l[(i + d + l.length) % l.length].key }
    function launch(entry, action) {
        if (!entry || win.gone_ || !win.open) return;
        win.gone_ = true; stamp.restart(); fire.entry = entry; fire.action = action ?? null; fire.start();
    }
    function act() {
        const q = query.trim();
        if (verb === "sum") { if (!apps.answer) return; Quickshell.clipboardText = apps.answer }
        else if (verb === "shell") { if (q.length < 2) return; Spawn.run(["sh", "-c", q.slice(1).trim()]) }
        else if (verb === "web") { if (q.length < 2) return; Spawn.run(["xdg-open", ({ google: "https://www.google.com/search?q=", brave: "https://search.brave.com/search?q=", startpage: "https://www.startpage.com/do/search?q=" }[Prefs.web] || "https://duckduckgo.com/?q=") + encodeURIComponent(q.slice(1).trim())]) }
        else { win.launch(win.current, null); return }
        ctl.hide();
    }
    Timer { id: fire; property var entry: null; property var action: null; interval: Look.ms(190) + 1; onTriggered: { apps.run(entry, action); win.ctl.hide() } }
    onOpenChanged: if (open) { gone_ = false; field.text = ""; field.forceActiveFocus() }
    Apps { id: apps; query: field.text; onResultsChanged: if (win.at >= results.length || field.text) win.at = 0; onTabChanged: win.at = 0 }

    TextInput {
        id: field
        width: 1; height: 1; opacity: 0; focus: true
        Component.onCompleted: forceActiveFocus()
        Accessible.role: Accessible.EditableText; Accessible.name: I18n.tr("Search apps")
        onTextChanged: { win.rest = Qt.point(-1, -1); if (!Look.still) stamp.restart() }
        Keys.onPressed: e => {
            if (e.key === Qt.Key_Escape) { if (field.text) field.text = ""; else win.ctl.hide() }
            else if (e.key === Qt.Key_Down || e.key === Qt.Key_N && e.modifiers & Qt.ControlModifier) win.go(1);
            else if (e.key === Qt.Key_Up || e.key === Qt.Key_P && e.modifiers & Qt.ControlModifier) win.go(-1);
            else if (e.key === Qt.Key_PageDown) win.go(8);
            else if (e.key === Qt.Key_PageUp) win.go(-8);
            else if (e.key === Qt.Key_Tab) win.turn(1);
            else if (e.key === Qt.Key_Backtab) win.turn(-1);
            else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) win.act();
            else return;
            e.accepted = true;
        }
    }
    QtObject { id: press; property real t: 0 }
    SequentialAnimation {
        id: stamp
        onRunningChanged: Look.boil(win, running)
        NumberAnimation { target: press; property: "t"; from: 0.7; to: 0; duration: 240; easing.type: Easing.OutQuad }
    }
    Component.onDestruction: Look.boil(win, false)

    // ---- the picture: the chosen app's own icon in dots, cut by the headline
    Etching {
        id: big
        visible: !win.verb && win.current !== null
        width: Math.min(win.leftW - win.m, about.y - y - Look.px(24)); height: width
        x: win.m + (win.leftW - win.m - width) / 2; y: win.height * 0.27
        source: win.current ? apps.icon(win.current) : ""
        how: "dots"; colour: Prefs.prints === "colour" ? 1 : 0; whole: true; wide: 512; light: Look.iconLight; dark: Look.dark ? Look.alpha(Look.ground, 0) : Look.paper
        tear: press.t * 0.5; opacity: 0.92
        transform: Translate { y: (1 - win.step(2)) * Look.px(40) }
    }
    Etching { visible: !win.verb && win.current === null; width: big.width; height: big.height; x: big.x; y: big.y; source: Look.art("silence"); whole: true; tear: press.t * 0.5 }

    Item {
        x: win.m; y: win.m; width: win.leftW - win.m; height: Look.px(20)
        opacity: win.step(1)
        Say { id: say; voice: "micro"; text: win.verb === "sum" ? I18n.tr("Sum") : win.verb === "shell" ? I18n.tr("Run a command") : win.verb === "web" ? I18n.tr("Search the web") : I18n.tr("Type to search") }
        Rectangle { x: say.width + Look.px(14); width: sp.x - x - Look.px(12); height: 1; color: Look.line; y: Look.px(7) }
        Spark { id: sp; width: Look.px(16); anchors.right: parent.right }
    }
    // the headline
    Worn {
        id: head
        readonly property string raw: win.verb && !apps.sum || win.query.trim().startsWith("=") ? win.query.trim().slice(1).trim() : win.query.trim()
        text: raw || (win.verb ? "…" : I18n.tr("Index"))
        color: raw ? Look.paper : Look.blend(Look.ground, Look.paper, 0.22)
        x: win.m; y: win.m + Look.px(34); height: win.height * 0.17; width: Math.min(win.leftW - win.m, height * aspect * 1.05)
        tear: press.t; shown: win.step(1)
    }
    Rectangle { visible: win.open; x: head.x + head.width + Look.px(8); y: head.y; width: Look.px(5); height: head.height; color: Look.paper; SequentialAnimation on opacity { running: win.open && !Look.calm; loops: Animation.Infinite; NumberAnimation { to: 1; duration: 0 } PauseAnimation { duration: 560 } NumberAnimation { to: 0; duration: 0 } PauseAnimation { duration: 440 } } }

    // ---- what the picture is
    Column {
        id: about
        x: win.m; y: parent.height - win.m - height; width: win.leftW - win.m; spacing: Look.px(10)
        visible: !win.verb; opacity: win.step(3)
        Say { visible: win.current !== null; width: parent.width; voice: "serif"; size: 40; text: win.current?.name ?? "" }
        Say { width: parent.width; size: 14; color: Look.ash; wrapMode: Text.WordWrap; maximumLineCount: 2; text: win.current ? win.current.comment || win.current.genericName || "" : I18n.tr("Nothing by that name. Try fewer letters.") }
        Flow {
            width: parent.width; spacing: Look.px(8)
            Key { visible: win.current !== null; text: I18n.tr("Open"); on: true; onClicked: win.launch(win.current, null) }
            Repeater { model: Array.from(win.current?.actions ?? []).slice(0, 3); Key { required property var modelData; text: modelData.name; onClicked: win.launch(win.current, modelData) } }
        }
    }

    // ---- the list
    Row {
        id: tabs
        visible: !win.verb
        x: win.leftW + win.m; y: win.m - Look.px(8); opacity: win.step(2)
        Tabs { model: apps.tabs.map(g => g.label); index: Math.max(0, apps.tabs.findIndex(g => g.key === apps.tab)); activeFocusOnTab: false; onChosen: i => { apps.tab = apps.tabs[i].key; field.forceActiveFocus() } }
    }
    ListView {
        id: list
        visible: !win.verb
        x: win.leftW + win.m; width: parent.width - x - win.m; y: win.m + Look.px(34); height: parent.height - y - win.m
        clip: true; model: apps.results; currentIndex: win.at; boundsBehavior: Flickable.StopAtBounds; reuseItems: true
        highlightFollowsCurrentItem: true; highlightMoveDuration: Look.quick; highlightMoveVelocity: -1; preferredHighlightBegin: height * 0.2; preferredHighlightEnd: height * 0.8; highlightRangeMode: ListView.ApplyRange
        highlight: Rectangle { color: Look.paper; z: 0 }
        delegate: Item {
            id: row
            required property var modelData
            required property int index
            readonly property bool here: win.at === index
            readonly property color ink: here ? Look.ground : Look.paper
            width: ListView.view.width; height: Look.px(52); z: 1
            opacity: Math.max(0, Math.min(1, win.k * 2.4 - index * 0.09 - 0.3)); transform: Translate { x: (1 - row.opacity) * Look.px(70) }
            Accessible.role: Accessible.Button; Accessible.name: modelData.name; Accessible.onPressAction: win.launch(row.modelData, null)
            Say { id: no; x: Look.px(12); width: Look.px(34); anchors.verticalCenter: parent.verticalCenter; voice: "micro"; color: row.here ? Look.ground : Look.dim; text: String(row.index + 1).padStart(2, "0") }
            Etching { id: ic; x: Look.px(50); width: Look.px(30); height: width; anchors.verticalCenter: parent.verticalCenter; source: apps.icon(row.modelData); wide: 96; whole: true; light: row.here ? row.ink : Look.iconLight; dark: row.here ? Look.dim : Look.iconDark; colour: Prefs.prints === "colour" || row.here ? 1 : 0 }
            Say { id: nm; anchors { left: ic.right; leftMargin: Look.px(16) + (row.here ? Look.px(10) : 0); verticalCenter: parent.verticalCenter } width: Math.min(implicitWidth, row.width - gr.width - Look.px(126)); voice: "gothic"; size: 38; text: row.modelData.name; color: row.ink; Behavior on anchors.leftMargin { NumberAnimation { duration: Look.quick; easing.type: Easing.OutBack } } }
            Rectangle { anchors { left: nm.right; right: gr.left; margins: Look.px(14); verticalCenter: parent.verticalCenter } height: 1; color: row.here ? Look.dim : Look.line }
            Say { id: gr; anchors { right: parent.right; rightMargin: Look.px(14); verticalCenter: parent.verticalCenter } voice: "micro"; text: apps.groupOf(row.modelData).label; color: row.here ? Look.ground : Look.dim }
            Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: 1; color: Look.line; opacity: 0.6 }
            MouseArea { anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onPositionChanged: m => { const p = mapToItem(null, m.x, m.y); if (win.moved(p.x, p.y)) win.at = row.index } onClicked: win.launch(row.modelData, null) }
        }
    }
    // the list is as long as this line says
    Rectangle { visible: list.visible && list.contentHeight > list.height; x: list.x + list.width + Look.px(12); y: list.y; width: 1; height: list.height; color: Look.line; Rectangle { x: -Look.px(1); width: Look.px(3); color: Look.paper; y: list.visibleArea.yPosition * parent.height; height: list.visibleArea.heightRatio * parent.height } }

    // ---- a sum, a command or a web search
    Column {
        visible: win.verb !== ""
        x: win.leftW + win.m; width: parent.width - x - win.m; anchors.verticalCenter: parent.verticalCenter; spacing: Look.px(26)
        Say { width: parent.width; voice: win.verb === "sum" ? "gothic" : "serif"; size: win.verb === "sum" ? 170 : 64; minimumPixelSize: Look.px(28); fontSizeMode: Text.HorizontalFit; maximumLineCount: 1; text: win.verb === "sum" ? apps.answer || "…" : head.raw || "…" }
        Key { implicitHeight: Look.px(44); size: 14; on: true; icon: win.verb === "sum" ? "content_copy" : win.verb === "shell" ? "terminal" : "language"; text: win.verb === "sum" ? I18n.tr("Copy") : win.verb === "shell" ? I18n.tr("Run") : I18n.tr("Search"); onClicked: win.act() }
    }
}
