import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Ryoku.Ui.Singletons
import "../../../kit"

// The handbook: chapters down the left, shortcuts in two columns, key caps at the right.
PanelWindow {
    id: win
    property bool open: false
    signal closeAsked()
    signal gone()
    color: "transparent"
    anchors { left: true; right: true; top: true; bottom: true }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "eridu-cheatsheet"
    WlrLayershell.keyboardFocus: win.open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    mask: Region { item: win.open ? all : null }

    property var chapters: []
    property bool read: false
    property int at: 0
    property string query: ""
    readonly property var rows: {
        const q = win.query.trim().toLowerCase();
        if (!q) return win.chapters[win.at]?.binds ?? [];
        const out = [];
        for (const c of win.chapters)
            for (const b of c.binds)
                if ((I18n.tr(b.desc || b.label || "") + " " + (b.hint || "") + " " + (b.keys || []).join(" ")).toLowerCase().includes(q))
                    out.push(Object.assign({ chapter: c.name }, b));
        return out;
    }
    function turn(n) { search.clear(); if (chapters.length) at = (n + chapters.length) % chapters.length; chapterList.positionViewAtIndex(at, ListView.Contain) }
    onRowsChanged: grid.contentY = 0
    Process {
        running: true
        command: ["ryoku-hub", "keybinds"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    win.chapters = (JSON.parse(text).categories || []).map(c => ({ name: c.name, binds: (c.binds || []).filter(b => !b.disabled) })).filter(c => c.binds.length);
                } catch (e) { win.chapters = [] }
                win.read = true;
            }
        }
    }

    // the matched letters in amber
    function lit(s) {
        const esc = t => t.replace(/&/g, "&amp;").replace(/</g, "&lt;");
        const q = win.query.trim().toLowerCase(), i = q ? s.toLowerCase().indexOf(q) : -1;
        return i < 0 ? esc(s) : esc(s.slice(0, i)) + "<font color='" + Look.amber + "'>" + esc(s.slice(i, i + q.length)) + "</font>" + esc(s.slice(i + q.length));
    }
    readonly property var short_: ({ Left: "←", Right: "→", Up: "↑", Down: "↓", Return: "Enter", Escape: "Esc", Page_Up: "PgUp", Page_Down: "PgDn", BracketLeft: "[", BracketRight: "]", Comma: ",", Period: ".", Slash: "/", Minus: "−", Equal: "=" })

    property bool born: false
    property real k: born && open ? 1 : 0
    Behavior on k { NumberAnimation { duration: win.open ? Look.ms(240) : Look.ms(150); easing.type: Easing.BezierSpline; easing.bezierCurve: win.open ? Look.enter : Look.leave; onRunningChanged: if (!running && !win.open) win.gone() } }
    onOpenChanged: if (open) { search.clear(); search.forceActiveFocus() }
    Component.onCompleted: { born = true; search.forceActiveFocus() }

    Item {
        id: all
        anchors.fill: parent
        readonly property real stage: Stagehand.stageWidth(win.screen?.name ?? "")
        readonly property real u: Math.min(1, (width - Look.px(40)) / Look.px(1240), (height - Look.px(40)) / Look.px(780))
        Item {
            anchors.fill: parent; opacity: win.k
            Rectangle { anchors.fill: parent; color: "#000000"; opacity: 0.6 }
            Pattern { anchors.fill: parent; kind: "hatch"; strength: 0.06 }
        }
        MouseArea { anchors.fill: parent; onClicked: win.closeAsked() }

        Housing {
            id: box
            width: Look.px(1240); height: Look.px(780)
            x: Math.round(Math.max((all.width - width) / 2, Math.min(all.width - width + (width - width * all.u) / 2 - Look.px(20), all.stage + (all.width - all.stage - width) / 2)))
            y: (all.height - height) / 2 + (1 - win.k) * Look.px(46)
            scale: all.u * (0.96 + 0.04 * win.k)
            opacity: win.k
            pattern: ""
            MouseArea { anchors.fill: parent; onClicked: search.forceActiveFocus() }
            Backdrop { anchors { fill: parent; margins: Look.px(12) } word: "HANDBOOK"; size: 260; running: win.open; tone: Look.blend(Look.ink, Look.paper, 0.035) }

            Column {
                x: Look.px(34); y: Look.px(22)
                Say { voice: "micro"; size: 13; text: I18n.tr("Shortcuts") }
                Say { voice: "title"; size: 30; font.weight: Font.ExtraBold; text: I18n.tr("Handbook") }
            }
            Capsule {
                x: parent.width - width - Look.px(132); y: Look.px(34); width: Look.px(420); height: Look.px(46); dotted: true
                rimColor: search.text !== "" ? Look.volt : Look.rim
                Icon { x: Look.px(14); anchors.verticalCenter: parent.verticalCenter; name: "search"; size: 20; color: Look.steel }
                TextInput {
                    id: search
                    anchors { fill: parent; leftMargin: Look.px(42); rightMargin: Look.px(16) }
                    verticalAlignment: TextInput.AlignVCenter; clip: true
                    color: Look.paper; selectionColor: Look.voltA; selectedTextColor: Look.onVolt
                    font.family: "Poppins"; font.weight: Font.Bold; font.pixelSize: Look.px(15)
                    Accessible.name: I18n.tr("Search shortcuts")
                    onTextChanged: win.query = text
                    Keys.onEscapePressed: text !== "" ? clear() : win.closeAsked()
                    Keys.onUpPressed: win.turn(win.at - 1)
                    Keys.onDownPressed: win.turn(win.at + 1)
                    Keys.onTabPressed: win.turn(win.at + 1)
                    Keys.onBacktabPressed: win.turn(win.at - 1)
                    Keys.onPressed: e => {
                        const d = e.key === Qt.Key_PageDown ? 1 : e.key === Qt.Key_PageUp ? -1 : 0;
                        if (d) { grid.contentY = Math.max(0, Math.min(Math.max(0, grid.contentHeight - grid.height), grid.contentY + d * grid.height * 0.8)); e.accepted = true }
                    }
                    Say { visible: search.text === ""; anchors.verticalCenter: parent.verticalCenter; voice: "act"; size: 14; color: Look.mute; text: I18n.tr("Find a shortcut") }
                }
            }
            Closer { solid: true; x: parent.width - width - Look.px(32); y: Look.px(22); onClicked: win.closeAsked() }

            // ---- chapters
            Rectangle {
                x: Look.px(20); y: Look.px(108); width: Look.px(280); height: parent.height - y - Look.px(20)
                radius: Look.px(24); color: Look.void_
                border.width: Look.px(4); border.color: Look.rim
                ListView {
                    id: chapterList
                    anchors { fill: parent; margins: Look.px(12) }
                    clip: true
                    model: win.chapters.length
                    boundsBehavior: Flickable.StopAtBounds
                    delegate: Item {
                        id: tab
                        required property int index
                        readonly property var c: win.chapters[index] ?? ({ name: "", binds: [] })
                        readonly property bool on: index === win.at && win.query === ""
                        width: chapterList.width; height: Look.px(56)
                        Accessible.role: Accessible.PageTab; Accessible.name: I18n.tr(c.name); Accessible.selected: on
                        Rectangle {
                            anchors { fill: parent; margins: Look.px(2) } radius: height / 2
                            color: tab.on ? Look.voltA : press.hot ? Look.shell : "transparent"
                        }
                        Rectangle { visible: !tab.on; x: Look.px(20); width: parent.width - x * 2; height: 1; anchors.bottom: parent.bottom; color: Look.panel }
                        Say { x: Look.px(22); anchors.verticalCenter: parent.verticalCenter; width: parent.width - x - Look.px(56); voice: "act"; size: 17; text: I18n.tr(tab.c.name); color: tab.on ? Look.onVolt : Look.paper }
                        Say { anchors { right: parent.right; rightMargin: Look.px(22); verticalCenter: parent.verticalCenter } voice: "digits"; size: 15; text: String(tab.c.binds.length).padStart(2, "0"); color: tab.on ? Look.onVolt : Look.mute }
                        Press { id: press; anchors.fill: parent; onActed: { win.turn(tab.index); search.forceActiveFocus() } }
                    }
                }
            }

            // ---- the page
            GridView {
                id: grid
                x: Look.px(316); y: Look.px(108); width: parent.width - x - Look.px(16); height: parent.height - y - Look.px(20)
                clip: true
                cellWidth: Math.floor(width / 2); cellHeight: Look.px(70)
                model: win.rows.length
                boundsBehavior: Flickable.StopAtBounds
                Behavior on contentY { enabled: !grid.moving; NumberAnimation { duration: Look.quick; easing.type: Easing.OutCubic } }
                delegate: Item {
                    id: cell
                    required property int index
                    readonly property var b: win.rows[index] ?? ({ keys: [] })
                    readonly property string name: I18n.tr(b.desc || b.label || "")
                    width: grid.cellWidth; height: grid.cellHeight
                    Accessible.role: Accessible.ListItem; Accessible.name: name + ": " + (b.keys || []).join(" + ")
                    // each page arrives row by row
                    opacity: 0
                    SequentialAnimation on opacity { PauseAnimation { duration: Look.ms(Math.min(cell.index, 18) * 14) } NumberAnimation { to: 1; duration: Look.ms(90) } }
                    Rectangle {
                        anchors { fill: parent; margins: Look.px(4) } radius: height / 2
                        color: hov.hovered ? Look.blend(Look.shell, Look.paper, 0.05) : Look.shell
                    }
                    HoverHandler { id: hov }
                    Column {
                        x: Look.px(26); width: parent.width - x - caps.width - Look.px(24); anchors.verticalCenter: parent.verticalCenter
                        Say { width: parent.width; size: 15; font.weight: Font.Bold; textFormat: Text.StyledText; text: win.lit(cell.name) }
                        Say { width: parent.width; size: 11; color: Look.steel; text: cell.b.chapter ? I18n.tr(cell.b.chapter) : I18n.tr(cell.b.unhonored || cell.b.hint || "") }
                    }
                    Row {
                        id: caps
                        anchors { right: parent.right; rightMargin: Look.px(14); verticalCenter: parent.verticalCenter }
                        spacing: Look.px(4)
                        Repeater {
                            model: cell.b.keys || []
                            Rectangle {
                                id: cap
                                required property string modelData
                                readonly property string word: win.short_[modelData] || modelData
                                width: Math.max(Look.px(32), legend.implicitWidth + Look.px(18)); height: Look.px(32)
                                radius: Look.px(9); color: "#000000"
                                Rectangle {
                                    anchors { fill: parent; margins: Look.px(2); bottomMargin: Look.px(5) }
                                    radius: Look.px(7); color: Look.rim
                                    Say { id: legend; anchors.centerIn: parent; size: 12; font.weight: Font.Bold; textFormat: Text.StyledText; text: win.lit(cap.word); elide: Text.ElideNone }
                                }
                            }
                        }
                    }
                }
            }
            Rectangle {
                visible: grid.visibleArea.heightRatio < 1
                x: parent.width - Look.px(16); width: Look.px(5); radius: width / 2; color: Look.rimHi
                y: grid.y + grid.height * grid.visibleArea.yPosition; height: grid.height * grid.visibleArea.heightRatio
            }
            Empty {
                visible: win.read && win.rows.length === 0
                anchors.fill: grid; size: 60
                text: win.chapters.length ? I18n.tr("NOTHING HERE") : I18n.tr("NO SHORTCUTS")
            }
        }
    }
}
