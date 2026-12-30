import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import Ryoku.Ui.Singletons
import shell.services as Ryoku
import "../../../kit"

// What you copied, as a mail list: rows on the left, the whole thing on the right.
PanelWindow {
    id: win
    property bool open: false
    signal closeAsked()
    signal gone()
    color: "transparent"
    anchors { left: true; right: true; top: true; bottom: true }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "eridu-clipboard"
    WlrLayershell.keyboardFocus: win.open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    mask: Region { item: win.open ? all : null }

    property int tab: 0            // all, text, pictures, starred
    property string query: ""
    property bool sure: false      // clear all was pressed once
    readonly property var list: Ryoku.Clipboard.entries.filter(e => e && (tab !== 1 || e.kind === "text") && (tab !== 2 || e.kind === "image") && (tab !== 3 || e.starred)
        && (query === "" || String(e.preview || e.mime).toLowerCase().includes(query.toLowerCase())))
    property int at: 0
    readonly property var chosen: list[at] ?? null
    readonly property int loose: Ryoku.Clipboard.entries.filter(e => e && !e.starred).length
    onListChanged: at = Math.max(0, Math.min(at, list.length - 1))
    onTabChanged: { at = 0; sure = false }
    onQueryChanged: at = 0
    function go(n) { if (list.length) at = Math.max(0, Math.min(list.length - 1, n)) }
    function copy() { if (!chosen) return; Ryoku.Clipboard.copy(chosen.id); flash.restart(); leave.start() }
    function star() { if (chosen) Ryoku.Clipboard.star(chosen.id, !chosen.starred) }
    function drop() { if (chosen) Ryoku.Clipboard.del(chosen.id) }
    function wipe() { if (!sure) { sure = true; calm.restart(); return } sure = false; Ryoku.Clipboard.clear() }
    Timer { id: leave; interval: 170; onTriggered: win.closeAsked() }
    Timer { id: calm; interval: 3000; onTriggered: win.sure = false }

    readonly property double now: clock.date.getTime()
    SystemClock { id: clock; precision: SystemClock.Minutes }
    function ago(ms) {
        if (!ms) return "";
        const m = Math.max(0, Math.floor((win.now - ms) / 60000));
        return m < 1 ? I18n.tr("now") : m < 60 ? I18n.tr("%1 min").arg(m) : m < 1440 ? I18n.tr("%1 h").arg(Math.floor(m / 60)) : I18n.tr("%1 d").arg(Math.floor(m / 1440));
    }
    function weight(n) { return n < 1024 ? n + " B" : n < 1048576 ? Math.round(n / 1024) + " KB" : (n / 1048576).toFixed(1) + " MB" }
    function isLink(e) { return e?.kind === "text" && /^https?:\/\/\S+$/.test(String(e.preview || "").trim()) }
    function glyph(e) { return !e ? "content_paste" : e.kind === "image" ? "image" : e.kind === "binary" ? "draft" : isLink(e) ? "link" : "notes" }
    function kind(e) { return !e ? "" : e.kind === "image" ? I18n.tr("Picture") : e.kind === "binary" ? I18n.tr("File data") : isLink(e) ? I18n.tr("Link") : I18n.tr("Text") }
    function headline(e) { return e.kind === "text" ? String(e.preview || "").replace(/\s+/g, " ").trim() || I18n.tr("Blank text") : e.kind === "image" ? I18n.tr("Picture %1 × %2").arg(e.w || 0).arg(e.h || 0) : e.mime }

    property bool born: false
    property real k: born && open ? 1 : 0
    Behavior on k { NumberAnimation { duration: win.open ? Look.ms(240) : Look.ms(150); easing.type: Easing.BezierSpline; easing.bezierCurve: win.open ? Look.enter : Look.leave; onRunningChanged: if (!running && !win.open) win.gone() } }
    onOpenChanged: if (open) { leave.stop(); sure = false; at = 0; search.clear(); search.forceActiveFocus() }
    Component.onCompleted: { born = true; search.forceActiveFocus() }

    Item {
        id: all
        anchors.fill: parent
        readonly property real stage: Stagehand.stageWidth(win.screen?.name ?? "")
        readonly property real u: Math.min(1, (width - Look.px(40)) / Look.px(1140), (height - Look.px(40)) / Look.px(760))
        Item {
            anchors.fill: parent; opacity: win.k
            Rectangle { anchors.fill: parent; color: "#000000"; opacity: 0.6 }
            Pattern { anchors.fill: parent; kind: "hatch"; strength: 0.06 }
        }
        MouseArea { anchors.fill: parent; onClicked: win.closeAsked() }

        Housing {
            id: box
            width: Look.px(1140); height: Look.px(760)
            // centred on the windows, clear of the stage when there is room
            x: Math.round(Math.max((all.width - width) / 2, Math.min(all.width - width + (width - width * all.u) / 2 - Look.px(20), all.stage + (all.width - all.stage - width) / 2)))
            y: (all.height - height) / 2 + (1 - win.k) * Look.px(46)
            scale: all.u * (0.96 + 0.04 * win.k)
            opacity: win.k
            pattern: ""
            MouseArea { anchors.fill: parent; onClicked: search.forceActiveFocus() }
            Backdrop { anchors { fill: parent; margins: Look.px(12) } word: "COPY LOG"; size: 260; running: win.open; tone: Look.blend(Look.ink, Look.paper, 0.035) }

            Column {
                x: Look.px(30); y: Look.px(20)
                Say { voice: "micro"; size: 13; text: I18n.tr("Clipboard") }
                Say { voice: "title"; size: 30; font.weight: Font.ExtraBold; text: I18n.tr("Copy log") }
            }
            Tabs {
                x: Look.px(212); y: Look.px(34); width: Look.px(460)
                model: [I18n.tr("All"), I18n.tr("Text"), I18n.tr("Pictures"), I18n.tr("Starred")]
                index: win.tab
                onChosen: i => { win.tab = i; search.forceActiveFocus() }
            }
            Capsule {
                x: Look.px(692); y: Look.px(34); width: Look.px(316); height: Look.px(44); dotted: true
                rimColor: search.text !== "" ? Look.volt : Look.rim
                Icon { x: Look.px(14); anchors.verticalCenter: parent.verticalCenter; name: "search"; size: 20; color: Look.steel }
                TextInput {
                    id: search
                    anchors { fill: parent; leftMargin: Look.px(42); rightMargin: Look.px(16) }
                    verticalAlignment: TextInput.AlignVCenter; clip: true
                    color: Look.paper; selectionColor: Look.voltA; selectedTextColor: Look.onVolt
                    font.family: "Poppins"; font.weight: Font.Bold; font.pixelSize: Look.px(15)
                    Accessible.name: I18n.tr("Search what you copied")
                    onTextChanged: win.query = text
                    onAccepted: win.copy()
                    Keys.onEscapePressed: win.closeAsked()
                    Keys.onUpPressed: win.go(win.at - 1)
                    Keys.onDownPressed: win.go(win.at + 1)
                    Keys.onTabPressed: win.tab = (win.tab + 1) % 4
                    Keys.onBacktabPressed: win.tab = (win.tab + 3) % 4
                    Keys.onPressed: e => {
                        if (e.key === Qt.Key_Delete && cursorPosition === text.length) { win.drop(); e.accepted = true }
                        else if (e.key === Qt.Key_S && (e.modifiers & Qt.ControlModifier)) { win.star(); e.accepted = true }
                        else if (e.key === Qt.Key_PageDown) { win.go(win.at + 5); e.accepted = true }
                        else if (e.key === Qt.Key_PageUp) { win.go(win.at - 5); e.accepted = true }
                    }
                    Say { visible: search.text === ""; anchors.verticalCenter: parent.verticalCenter; voice: "act"; size: 14; color: Look.mute; text: I18n.tr("Search") }
                }
            }
            Closer { solid: true; x: parent.width - width - Look.px(32); y: Look.px(22); onClicked: win.closeAsked() }

            // ---- the list
            ListView {
                id: rows
                x: Look.px(24); y: Look.px(106); width: Look.px(540); height: parent.height - y - Look.px(100)
                clip: true
                spacing: Look.px(8)
                model: win.list.length
                currentIndex: win.at
                boundsBehavior: Flickable.StopAtBounds
                highlightMoveDuration: Look.quick
                highlightRangeMode: ListView.ApplyRange
                preferredHighlightBegin: Look.px(94); preferredHighlightEnd: height - Look.px(188)
                delegate: Item {
                    id: row
                    required property int index
                    readonly property var e: win.list[index] ?? ({ id: 0, kind: "text" })
                    readonly property bool on: index === win.at
                    width: Look.px(528); height: Look.px(94)
                    scale: 1 - 0.015 * press.flash
                    Accessible.role: Accessible.ListItem; Accessible.name: win.headline(e); Accessible.selected: on
                    Rectangle {
                        anchors.fill: parent; radius: Look.px(20)
                        color: "transparent"
                        border.width: row.on ? Look.px(5) : 0; border.color: Look.volt
                    }
                    Rectangle {
                        anchors.fill: parent; anchors.margins: Look.px(6); radius: Look.px(15)
                        color: row.on || press.hot ? Look.blend(Look.shell, Look.paper, 0.05) : Look.panel
                    }
                    ClippingRectangle {
                        x: Look.px(14); anchors.verticalCenter: parent.verticalCenter
                        width: Look.px(66); height: width; radius: Look.px(12); color: Look.void_
                        Image { visible: !!row.e.thumb; anchors.fill: parent; source: row.e.thumb ? "file://" + row.e.thumb : ""; fillMode: Image.PreserveAspectCrop; asynchronous: true; sourceSize.height: Look.px(132) }
                        Icon { visible: !row.e.thumb; anchors.centerIn: parent; name: win.glyph(row.e); size: 30; color: row.on ? Look.voltA : Look.steel }
                    }
                    Say { x: Look.px(94); y: Look.px(18); width: parent.width - x - Look.px(row.e.starred ? 50 : 22); size: 17; font.weight: Font.Bold; text: win.headline(row.e) }
                    Say { x: Look.px(94); y: Look.px(52); size: 13; color: Look.steel; text: win.kind(row.e) + "  ·  " + win.weight(row.e.size || 0) }
                    Say { anchors { right: parent.right; rightMargin: Look.px(22) } y: Look.px(52); size: 13; color: Look.mute; text: win.ago(row.e.at) }
                    Icon { visible: row.e.starred === true; anchors { right: parent.right; rightMargin: Look.px(20) } y: Look.px(18); name: "star"; size: 20; color: Look.amber }
                    Press { id: press; anchors.fill: parent; onActed: { if (win.at === row.index) win.copy(); else win.at = row.index; search.forceActiveFocus() } }
                }
            }
            Rectangle {
                visible: rows.visibleArea.heightRatio < 1
                x: rows.x + rows.width - Look.px(2); width: Look.px(5); radius: width / 2; color: Look.rimHi
                y: rows.y + rows.height * rows.visibleArea.yPosition; height: rows.height * rows.visibleArea.heightRatio
            }
            Empty {
                visible: win.list.length === 0
                anchors.fill: rows; size: 56
                text: Ryoku.Clipboard.entries.length === 0 ? I18n.tr("EMPTY") : I18n.tr("NOTHING HERE")
            }

            // ---- the chosen one
            Rectangle {
                id: pane
                x: Look.px(580); y: Look.px(106); width: parent.width - x - Look.px(24); height: parent.height - y - Look.px(24)
                radius: Look.px(24); color: Look.void_
                border.width: Look.px(4); border.color: Look.rim
                Pattern { anchors { fill: parent; margins: Look.px(14) } }
                Empty { visible: !win.chosen; anchors { fill: parent; margins: Look.px(14) } size: 44; text: I18n.tr("NO PICK") }

                Item {
                    visible: win.chosen !== null
                    anchors { fill: parent; margins: Look.px(18) }
                    ClippingRectangle {
                        id: view
                        width: parent.width; height: parent.height - Look.px(176); radius: Look.px(14); color: Look.panel
                        Image {
                            visible: win.chosen?.kind === "image"
                            anchors { fill: parent; margins: Look.px(12) }
                            source: win.chosen?.thumb ? "file://" + win.chosen.thumb : ""
                            fillMode: Image.PreserveAspectFit; asynchronous: true; mipmap: true
                        }
                        Text {
                            visible: win.chosen?.kind === "text"
                            anchors { fill: parent; margins: Look.px(18) }
                            text: (win.chosen?.preview || "") + ((win.chosen?.size || 0) > (win.chosen?.preview || "").length + 3 ? " …" : "")
                            textFormat: Text.PlainText; wrapMode: Text.Wrap; elide: Text.ElideRight
                            color: win.isLink(win.chosen) ? Look.amber : Look.paper
                            font.family: "Share Tech Mono"; font.pixelSize: Look.px(18)
                        }
                        Icon { visible: win.chosen?.kind === "binary"; anchors.centerIn: parent; name: "draft"; size: 120; color: Look.rimHi }
                        Rectangle { id: lit; anchors.fill: parent; color: Look.voltA; opacity: 0; NumberAnimation on opacity { id: flash; running: false; from: 0.8; to: 0; duration: Look.ms(200) } }
                    }
                    Column {
                        y: view.height + Look.px(12); width: parent.width; spacing: Look.px(10)
                        Stat { width: parent.width; label: I18n.tr("Kind"); value: win.kind(win.chosen) + (win.chosen?.kind === "image" ? "  " + String(win.chosen.mime).replace("image/", "").toUpperCase() : "") }
                        Stat { width: parent.width; label: I18n.tr("Size"); value: win.weight(win.chosen?.size || 0) }
                        Item {
                            width: parent.width; height: Look.px(56)
                            Act { anchors.bottom: parent.bottom; width: parent.width - Look.px(120); height: Look.px(50); primary: true; icon: "content_copy"; text: I18n.tr("Copy again"); onClicked: win.copy() }
                            Row {
                                anchors { right: parent.right; bottom: parent.bottom } spacing: Look.px(8)
                                Dial { size: 50; icon: "star"; on: win.chosen?.starred === true; tone: Look.amber; tip: I18n.tr("Star"); onClicked: { win.star(); search.forceActiveFocus() } }
                                Dial { size: 50; icon: "delete"; tip: I18n.tr("Delete"); onClicked: { win.drop(); search.forceActiveFocus() } }
                            }
                        }
                    }
                }
            }

            // ---- clear all, asked once
            Act {
                x: Look.px(30); y: parent.height - height - Look.px(30)
                visible: win.loose > 0
                height: Look.px(46); icon: "delete_sweep"; disk: Look.danger; danger: win.sure
                text: win.sure ? I18n.tr("Yes, clear %1").arg(win.loose) : I18n.tr("Clear all")
                onClicked: { win.wipe(); search.forceActiveFocus() }
            }
            Say {
                anchors { right: rows.right; rightMargin: Look.px(10) }
                y: parent.height - Look.px(62)
                size: 13; color: Look.mute; text: I18n.tr("Starred ones are kept")
            }
        }
    }
}
