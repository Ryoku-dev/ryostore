import QtQuick
import Quickshell
import Ryoku.Ui.Singletons
import shell.services as Ryoku
import "../../../kit"

// The contact sheet: all workspaces of this screen in rows, windows can be carried from one to another.
Leaf {
    id: win
    name: "overview"
    veil: 0.97
    readonly property string output: screen?.name ?? ""
    readonly property var spaces: Stagehand.spacesOn(output)
    property int at: Math.max(0, Stagehand.spacesOn(output).findIndex(w => w.active))
    property int pick: -1                  // the window under the keyboard cursor
    readonly property var monitor: Wm.outputByName(output)
    readonly property var area: ({ x: screen?.x ?? 0, y: screen?.y ?? 0, width: monitor?.width || width || 1920, height: monitor?.height || height || 1080 })
    readonly property int cols: spaces.length <= 1 ? 1 : spaces.length <= 4 ? 2 : 3
    readonly property int rows: Math.ceil(spaces.length / cols)
    readonly property real gapX: Look.px(64)
    readonly property real gapY: Look.px(70)
    readonly property real fw: Math.min((width - Look.px(200) - (cols - 1) * gapX) / cols, ((height - Look.px(220) - (Math.min(3, rows) - 1) * gapY) / Math.min(3, rows)) * area.width / area.height, width * 0.5)
    readonly property real fh: fw * area.height / area.width
    onSpacesChanged: at = Math.max(0, Math.min(at, spaces.length - 1))
    onAtChanged: { pick = -1; flick.show(at) }
    function windowsOf(i) { const s = spaces[i]; return s ? Wm.windowsOnWorkspace(s.id).slice().sort((a, b) => a.x - b.x || a.y - b.y || String(a.id).localeCompare(String(b.id))) : [] }
    function go(d) { if (spaces.length) win.at = (win.at + d + spaces.length) % spaces.length }
    function jump(d) { const n = win.at + d; if (n >= 0 && n < spaces.length) win.at = n }
    function cyclePick(d) { const n = windowsOf(at).length; if (n) win.pick = win.pick < 0 ? (d > 0 ? 0 : n - 1) : (win.pick + d + n) % n }
    // Switching runs after the window has let go of the keyboard, or the grab puts the old focus back.
    function enter(i) { const s = spaces[i]; if (s) win.ctl.leave(() => Wm.focusWorkspace(s.id)) }
    function focus_(w) { win.ctl.leave(() => Wm.focusWindow(w.id)) }
    function send(w, i) { const s = spaces[i]; if (w && s && w.workspace !== s.id) Wm.moveWindowToWorkspace(w.id, s.id) }
    onOpenChanged: if (open) { at = Math.max(0, spaces.findIndex(w => w.active)); keys.forceActiveFocus() }

    property var held: null
    property point hand
    property int landing: -1
    function track(w, x, y, from) {
        win.held = w; win.hand = win.room.mapFromItem(from, x, y);
        let hit = -1;
        for (let i = 0; i < frames.count; i++) { const f = frames.itemAt(i); if (f && f.contains(f.mapFromItem(win.room, win.hand.x, win.hand.y))) hit = i }
        win.landing = hit;
    }
    function drop() { if (win.held && win.landing >= 0) send(win.held, win.landing); win.held = null; win.landing = -1 }

    Item {
        id: keys
        focus: true
        Component.onCompleted: forceActiveFocus()
        Keys.onPressed: e => {
            e.accepted = true;
            const shift = e.modifiers & Qt.ShiftModifier, w = win.windowsOf(win.at)[win.pick];
            if (e.key === Qt.Key_Escape) win.ctl.hide();
            else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter || e.key === Qt.Key_Space) w ? win.focus_(w) : win.enter(win.at);
            else if ((e.key === Qt.Key_Left || e.key === Qt.Key_Right) && shift && w) { const to = win.at + (e.key === Qt.Key_Left ? -1 : 1); if (to >= 0 && to < win.spaces.length) { win.send(w, to); win.at = to } }
            else if (e.key === Qt.Key_Left) win.go(-1);
            else if (e.key === Qt.Key_Right) win.go(1);
            else if (e.key === Qt.Key_Down) win.jump(win.cols);
            else if (e.key === Qt.Key_Up) win.jump(-win.cols);
            else if (e.key === Qt.Key_Tab) win.cyclePick(1);
            else if (e.key === Qt.Key_Backtab) win.cyclePick(-1);
            else if ((e.key === Qt.Key_Delete || e.key === Qt.Key_Backspace) && w) { Wm.closeWindow(w.id); win.pick = -1 }
            else if (e.key >= Qt.Key_1 && e.key <= Qt.Key_9) { const i = win.spaces.findIndex(s => s.index === e.key - Qt.Key_0); if (i >= 0) win.enter(i) }
            else e.accepted = false;
        }
    }
    Item {
        x: Look.px(60); y: Look.px(36); width: parent.width - 2 * x; height: Look.px(46)
        Worn { id: name_; height: parent.height; width: height * aspect; text: I18n.tr("Workspaces"); shown: win.step(1) }
        Say { visible: implicitWidth < parent.width - name_.width - Look.px(30); anchors { right: parent.right; bottom: parent.bottom } voice: "micro"; text: I18n.tr("Arrows choose, Tab picks a window, Shift and arrows carry it, Delete closes it") }
    }
    Flickable {
        id: flick
        y: Look.px(96); width: parent.width; height: parent.height - y; contentHeight: Math.max(height, sheet.height + Look.px(140)); clip: true; boundsBehavior: Flickable.StopAtBounds; interactive: contentHeight > height && !win.held
        function show(i) { const top = Math.floor(i / win.cols) * (win.fh + win.gapY); contentY = Math.max(0, Math.min(contentHeight - height, top - (height - win.fh) / 2 + sheet.y)) }
        Behavior on contentY { enabled: !flick.moving; NumberAnimation { duration: Look.swift; easing.type: Easing.OutCubic } }
        MouseArea { width: flick.contentWidth || flick.width; height: flick.contentHeight; onClicked: win.ctl.hide() }
        Item {
            id: sheet
            width: win.cols * win.fw + (win.cols - 1) * win.gapX; height: win.rows * win.fh + (win.rows - 1) * win.gapY
            x: (flick.width - width) / 2; y: Math.max(Look.px(50), (flick.height - height) / 2 - Look.px(6))
            Repeater {
                id: frames
                model: ScriptModel { values: win.spaces; objectProp: "id" }
                Frame {
                    id: frame
                    required property var modelData
                    required property int index
                    space: modelData; windows: win.windowsOf(index); area: win.area; order: index
                    width: win.fw; height: win.fh; z: selected ? 2 : 0
                    x: (index % win.cols) * (win.fw + win.gapX); y: Math.floor(index / win.cols) * (win.fh + win.gapY) + (1 - win.step(index)) * Look.px(60); opacity: win.step(index)
                    selected: index === win.at && !win.held; target: win.landing === index; chosenWindow: index === win.at ? win.pick : -1
                    dragging: win.held?.id ?? ""; live: win.open && index === win.at
                    onEntered: win.enter(index)
                    onPicked: w => win.focus_(w)
                    onClosed: w => Wm.closeWindow(w.id)
                    onDragged: (w, x, y) => win.track(w, x, y, frame)
                    onDropped: win.drop()
                }
            }
        }
    }
    Item {
        visible: win.held !== null
        width: Look.px(150); height: Look.px(96); x: win.hand.x - width / 2; y: win.hand.y - height / 2; rotation: -4
        Slip { anchors.fill: parent; edge: Look.paper; Etching { anchors.centerIn: parent; width: Look.px(48); height: width; source: win.held ? Ryoku.Icons.appIcon(win.held.appId) : ""; wide: 128; whole: true; colour: 1 } }
    }
}
