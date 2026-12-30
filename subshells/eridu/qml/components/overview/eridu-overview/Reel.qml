import QtQuick
import Quickshell
import Quickshell.Wayland
import Ryoku.Ui.Singletons
import shell.services as Ryoku
import "../../../kit"

// The overview screen: a film strip that rolls in, one frame per workspace.
PanelWindow {
    id: win
    property bool open: false
    signal closeAsked(var then)
    readonly property string output: screen?.name ?? ""
    color: "transparent"
    anchors { left: true; right: true; top: true; bottom: true }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "eridu-overview"
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    readonly property var spaces: Stagehand.spacesOn(output)
    property int at: Math.max(0, Stagehand.spacesOn(output).findIndex(w => w.active))
    property int pick: -1                  // the window under the keyboard cursor
    readonly property var monitor: Wm.outputByName(output)
    readonly property var area: ({ x: screen?.x ?? 0, y: screen?.y ?? 0, width: monitor?.width || width || 1920, height: monitor?.height || height || 1080 })
    readonly property real fw: Math.round(Math.min(width * 0.36, height * 0.46 * area.width / area.height))
    readonly property real fh: Math.round(fw * area.height / area.width)
    readonly property real step: fw + Look.px(64)

    onSpacesChanged: at = Math.max(0, Math.min(at, spaces.length - 1))
    onAtChanged: pick = -1
    function windowsOf(i) {
        const s = spaces[i];
        return s ? Wm.windowsOnWorkspace(s.id).slice().sort((a, b) => a.x - b.x || a.y - b.y || String(a.id).localeCompare(String(b.id))) : [];
    }
    function go(d) { if (spaces.length) win.at = (win.at + d + spaces.length) % spaces.length }
    function roll(d) { win.at = Math.max(0, Math.min(win.spaces.length - 1, win.at + d)) }     // by hand it stops at the ends
    function cyclePick(d) {
        const n = windowsOf(at).length;
        if (n) win.pick = win.pick < 0 ? (d > 0 ? 0 : n - 1) : (win.pick + d + n) % n;
    }
    function enter(i) {
        const s = spaces[i];
        if (s) win.closeAsked(() => Wm.focusWorkspace(s.id));
    }
    function focus(w) { win.closeAsked(() => Wm.focusWindow(w.id)) }
    function send(w, i) { const s = spaces[i]; if (w && s && w.workspace !== s.id) Wm.moveWindowToWorkspace(w.id, s.id) }
    function act() {
        const w = windowsOf(at)[pick];
        w ? focus(w) : enter(at);
    }

    property real k: 0
    Binding on k { value: win.open ? 1 : 0 }
    Behavior on k { NumberAnimation { duration: win.open ? Look.ms(300) : Look.ms(150); easing.type: Easing.BezierSpline; easing.bezierCurve: win.open ? Look.enter : Look.leave } }
    Component.onCompleted: { Look.beat(win, true); keys.forceActiveFocus() }
    Component.onDestruction: Look.beat(win, false)

    // ---- the drag in flight
    property var held: null
    property point hand
    property int landing: -1
    function track(w, x, y, from) {
        win.held = w;
        win.hand = all.mapFromItem(from, x, y);
        let hit = -1;
        for (let i = 0; i < frames.count; i++) {
            const f = frames.itemAt(i);
            if (f && f.contains(f.mapFromItem(all, win.hand.x, win.hand.y))) hit = i;
        }
        win.landing = hit;
    }
    function drop() {
        if (win.held && win.landing >= 0) send(win.held, win.landing);
        win.held = null; win.landing = -1;
    }

    Item {
        id: all
        anchors.fill: parent
        Roll { onRolled: by => win.roll(by) }
        DragHandler {
            id: pull
            target: null
            yAxis.enabled: false
            readonly property real by: active ? activeTranslation.x : 0
            property real last: 0
            onActiveTranslationChanged: if (active) last = activeTranslation.x
            onActiveChanged: if (active) last = 0; else if (Math.abs(last) > win.step * 0.2) win.roll(-Math.sign(last) * Math.max(1, Math.round(Math.abs(last) / win.step)))
        }
        Item {
            id: keys
            focus: true
            Keys.onPressed: e => {
                e.accepted = true;
                const shift = e.modifiers & Qt.ShiftModifier;
                const w = win.windowsOf(win.at)[win.pick];
                if (e.key === Qt.Key_Escape) win.closeAsked(null);
                else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter || e.key === Qt.Key_Space) win.act();
                else if ((e.key === Qt.Key_Left || e.key === Qt.Key_Right) && shift && w) {
                    const to = win.at + (e.key === Qt.Key_Left ? -1 : 1);
                    if (to >= 0 && to < win.spaces.length) { win.send(w, to); win.at = to }
                }
                else if (e.key === Qt.Key_Left || e.key === Qt.Key_Backtab) win.go(-1);
                else if (e.key === Qt.Key_Right || e.key === Qt.Key_Tab) win.go(1);
                else if (e.key === Qt.Key_Down) win.cyclePick(1);
                else if (e.key === Qt.Key_Up) win.cyclePick(-1);
                else if ((e.key === Qt.Key_Delete || e.key === Qt.Key_Backspace) && w) { Wm.closeWindow(w.id); win.pick = -1 }
                else if (e.key >= Qt.Key_1 && e.key <= Qt.Key_9) { const i = win.spaces.findIndex(s => s.index === e.key - Qt.Key_0); if (i >= 0) win.enter(i) }
                else e.accepted = false;
            }
        }

        // ---- the dimmed room
        Item {
            anchors.fill: parent
            opacity: Math.min(1, win.k * 1.8)
            Rectangle { anchors.fill: parent; color: Look.alpha(Look.void_, 0.95) }
            Pattern { anchors.fill: parent; kind: "hatch"; strength: Look.dark ? 0.035 : 0.05 }
            Backdrop { anchors.fill: parent; word: "WORKSPACES  NEW ERIDU"; rows: 4; size: 270; tilt: -7; running: win.open; tone: Look.blend(Look.void_, Look.paper, 0.04) }
            MouseArea { anchors.fill: parent; onClicked: win.closeAsked(null) }
        }

        // ---- the strip
        Item {
            id: strip
            width: parent.width * 1.2; height: win.fh + Look.px(300)
            x: -parent.width * 0.1 + (1 - win.k) * parent.width * (win.open ? 0.55 : -0.35)
            y: (parent.height - height) / 2 + Look.px(10)
            rotation: -4
            opacity: Math.min(1, win.k * 2)
            readonly property real run: win.spaces.length * win.step - (win.step - win.fw)
            // centre a short reel; a long one follows the choice without ever showing blank film at an end
            readonly property real edge: (width - win.width) / 2 + Look.px(90)
            readonly property real lead: run <= width - edge * 2 ? (width - run) / 2 : Math.max(width - edge - run, Math.min(edge, width / 2 - win.fw / 2 - win.at * win.step))
            property real slide: lead + pull.by
            Behavior on slide { enabled: win.k > 0.9 && !pull.active; NumberAnimation { duration: Look.swift; easing.type: Easing.BezierSpline; easing.bezierCurve: Look.enter } }

            Rectangle { anchors.fill: parent; color: Look.hair }
            Rectangle { width: parent.width; height: Look.px(4); color: Look.rim }
            Rectangle { width: parent.width; height: Look.px(4); color: Look.rim; anchors.bottom: parent.bottom }
            Repeater {
                model: 2
                Row {
                    required property int index
                    readonly property real pitch: Look.px(54)
                    y: index ? strip.height - height - Look.px(20) : Look.px(20)
                    x: ((strip.slide % pitch) + pitch) % pitch - pitch
                    spacing: Look.px(28)
                    Repeater {
                        model: Math.ceil(strip.width / Look.px(54)) + 2
                        Rectangle { width: Look.px(26); height: Look.px(34); radius: Look.px(7); color: Look.shell }
                    }
                }
            }

            Repeater {
                id: frames
                model: ScriptModel { values: win.spaces; objectProp: "id" }
                Frame {
                    id: frame
                    required property var modelData
                    required property int index
                    space: modelData
                    windows: win.windowsOf(index)
                    area: win.area
                    width: win.fw; height: win.fh
                    x: strip.slide + index * win.step + (1 - come) * Look.px(90)
                    y: (strip.height - height) / 2 + Look.px(26)
                    property real come: 0
                    opacity: come
                    SequentialAnimation on come { PauseAnimation { duration: Look.ms(60 + Math.min(Math.abs(frame.index - win.at), 6) * 22) } NumberAnimation { to: 1; duration: Look.ms(190); easing.type: Easing.BezierSpline; easing.bezierCurve: Look.enter } }
                    selected: index === win.at && !win.held
                    target: win.landing === index
                    chosenWindow: index === win.at ? win.pick : -1
                    dragging: win.held?.id ?? ""
                    live: win.open && index === win.at
                    onEntered: win.enter(index)
                    onPicked: w => win.focus(w)
                    onClosed: w => Wm.closeWindow(w.id)
                    onDragged: (w, x, y) => win.track(w, x, y, frame)
                    onDropped: win.drop()
                }
            }
        }

        // ---- the window in the hand
        Item {
            visible: win.held !== null
            width: win.fw * 0.42; height: win.fh * 0.42
            x: win.hand.x - width / 2; y: win.hand.y - height / 2
            rotation: -5
            Rectangle { anchors.fill: parent; anchors.margins: -Look.px(5); radius: Look.px(14); color: Look.volt }
            Rectangle { anchors.fill: parent; radius: Look.px(9); color: Look.shell }
            Image { anchors.centerIn: parent; width: Look.px(52); height: width; source: win.held ? Ryoku.Icons.appIcon(win.held.appId) : ""; sourceSize: Qt.size(104, 104); visible: !ghost.hasContent }
            Loader { id: ghost; readonly property bool hasContent: item?.hasContent ?? false; anchors.fill: parent; anchors.margins: 1; active: Wm.caps.windowGeometry; sourceComponent: ScreencopyView { captureSource: win.held?.toplevel ?? null } }
        }

        // ---- the key bar
        Rectangle {
            width: parent.width; height: Look.px(64)
            y: parent.height - height * win.k
            color: Look.void_
            Rectangle { width: parent.width; height: Look.px(3); color: Look.panel }
            Row {
                anchors { right: parent.right; rightMargin: Look.px(30); verticalCenter: parent.verticalCenter }
                spacing: Look.px(26)
                Repeater {
                    model: [["← →", I18n.tr("Choose")], ["↑ ↓", I18n.tr("Window")], ["Enter", I18n.tr("Go")], ["Shift ← →", I18n.tr("Move")], ["Del", I18n.tr("Close it")], ["Esc", I18n.tr("Back")]]
                    Row {
                        required property var modelData
                        spacing: Look.px(9)
                        Capsule {
                            width: cap.implicitWidth + Look.px(26); height: Look.px(32); rim: Look.px(3); fill: Look.shell
                            Say { id: cap; anchors.centerIn: parent; voice: "act"; size: 12; text: parent.parent.parent.modelData[0] }
                        }
                        Say { anchors.verticalCenter: parent.verticalCenter; voice: "act"; size: 15; text: parent.modelData[1] }
                    }
                }
            }
        }

        Closer { x: Look.px(26) - (1 - win.k) * Look.px(100); y: Look.px(24); opacity: win.k; onClicked: win.closeAsked(null) }
    }
}
