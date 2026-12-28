pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import inir
import inir.services
import inir.modules.common
import inir.modules.ansi.style
import inir.modules.ansi.state
import inir.modules.ansi.bar

// Alt+Tab: the windows, last used first, while the key is held. Letting go takes the one chosen, and a press too short to
// draw anything takes the last window at once.
Scope {
    id: root

    readonly property string look: AnsiState.switcher
    property var windows: []        // as they were when it opened: { id, appId, title, workspaceId, workspaceIndex }
    property int at: 0
    readonly property var here: root.windows[root.at] ?? null
    property bool open: false
    property bool drawn: false      // the key is known to be held
    property bool stays: false      // opened to be looked at, with no key to let go of
    property bool held: false       // on screen until it has left
    readonly property bool knows: Quickshell.hasVersion(0, 3, ["held-modifiers"])
    readonly property var options: Config.options?.ansi?.switcher
    readonly property real size: Tui.clamp(Number(root.options?.size ?? 1), 0.5, 1.4)
    readonly property bool plain: root.options?.pictures === "picture"
    // The keys, said by the pane that has room for them and under the rest.
    readonly property bool taught: Config.options?.ansi?.board?.hints ?? true
    readonly property string signs: root.taught ? "x " + Tui.say(Translation.tr("Close")) + "  s " + Tui.say(Translation.tr("Style")) + "  esc " + Tui.say(Translation.tr("Cancel")) : ""
    function pressed(sign: string): void { if (sign === "x") root.shut(root.at); else if (sign === "s") root.restyle(1); else root.finish() }
    // Another of its looks, there and then; it stays.
    function restyle(by: int): void {
        const all = AnsiState.switchers.filter(name => name !== "none")
        root.drawn = true
        Config.setNestedValue("ansi.switcher.look", all[(all.indexOf(root.look) + by + all.length) % all.length])
    }
    readonly property int modifiers: Qt.AltModifier | Qt.MetaModifier | Qt.ControlModifier

    Connections {
        target: AnsiState
        function onSwitcherAsked(name: string, list: var): void { root.ask(name, list) }
    }
    function ask(name: string, list: var): void {
        if (name === "close" || (name === "toggle" && root.open)) { root.finish(); return }
        const by = name === "previous" ? -1 : 1
        if (root.open) { root.step(by); return }
        const focused = (NiriService.windows ?? []).find(win => win.is_focused)
        const space = focused?.workspace_id ?? (NiriService.allWorkspaces ?? []).find(item => item.is_focused)?.id
        const all = list()
        const some = root.options?.scope === "workspace" ? all.filter(win => win.workspaceId === space) : all
        if (some.length === 0) return
        const now = some.findIndex(win => win.id === focused?.id)
        AnsiState.close()
        root.windows = some
        root.at = now < 0 ? (by > 0 ? 0 : some.length - 1) : (now + by + some.length) % some.length
        root.stays = name === "open" || name === "toggle"
        root.drawn = root.stays
        root.held = true
        root.open = true
        late.restart()
    }
    function step(by: int): void {
        if (root.windows.length === 0) return
        root.at = (root.at + by + root.windows.length) % root.windows.length
        root.drawn = true
        if (!root.knows) late.restart()
    }
    function take(at: int): void {
        const win = root.windows[at]
        root.finish()
        if (win) MinimizedWindows.reach(win.id)
    }
    function finish(): void {
        root.open = false
        late.stop()
        soon.stop()
        away.restart()
    }
    function shut(at: int): void { const win = root.windows[at]; if (win) NiriService.closeWindow(win.id) }
    onOpenChanged: GlobalStates.altSwitcherOpen = root.open
    onDrawnChanged: if (root.drawn && root.look !== "line") WindowPreviewService.captureForTaskView(root.windows.map(win => win.id), 15000)
    Connections {
        target: NiriService
        enabled: root.open
        function onWindowsChanged(): void {
            const left = root.windows.filter(win => NiriService.windows.some(now => now.id === win.id))
            if (left.length === root.windows.length) return
            const here = root.here?.id
            root.windows = left
            const same = left.findIndex(win => win.id === here)
            root.at = same >= 0 ? same : Math.max(0, Math.min(root.at, left.length - 1))
            if (left.length === 0) root.finish()
        }
    }

    // The keys are here: whatever was held when they came is known now, and one already let go of will send no event.
    function arrived(): void {
        if (root.stays || root.drawn || !root.open) return
        if (root.knows && (Quickshell.heldModifiers() & root.modifiers) === 0) root.take(root.at)
        else soon.restart()
    }
    Timer { id: soon; interval: 70; onTriggered: root.drawn = true }
    // Without that knowledge, or if the keys never came: what was chosen and left alone is taken.
    Timer { id: late; interval: 700; onTriggered: if (!root.drawn) root.drawn = true; else if (!root.knows && !root.stays) root.take(root.at) }
    Timer { id: away; interval: Tui.ms(160) + 60; onTriggered: root.held = root.open }

    LazyLoader {
        active: root.held
        component: TWindow {
            id: window
            open: root.open
            shown: root.held
            namespace: "ansi-switcher"
            screen: GlobalStates.focusedScreen ?? Quickshell.screens[0]
            veil: !root.drawn || root.look === "line" ? 0 : Tui.clamp(Number((root.options?.veil ?? -1) >= 0 ? root.options.veil : Config.options?.ansi?.board?.veil ?? 0.3), 0, 0.9)
            blurs: face.item?.regions ?? []
            onDismissed: root.finish()
            readonly property string output: window.screen?.name ?? ""
            FocusScope {
                id: keys
                anchors.fill: parent
                focus: true
                onActiveFocusChanged: if (keys.activeFocus) settle.restart()
                Timer { id: settle; interval: 20; onTriggered: root.arrived() }
                Keys.onReleased: event => {
                    if (event.isAutoRepeat || root.stays || ![Qt.Key_Alt, Qt.Key_Meta, Qt.Key_Super_L, Qt.Key_Super_R, Qt.Key_Control].includes(event.key)) return
                    event.accepted = true
                    if (root.open) root.take(root.at)
                }
                Keys.onPressed: event => {
                    const down = face.item?.across ?? 1
                    event.accepted = true
                    switch (event.key) {
                    case Qt.Key_Escape: case Qt.Key_Q: root.finish(); return
                    case Qt.Key_Return: case Qt.Key_Enter: case Qt.Key_Space: root.take(root.at); return
                    case Qt.Key_Tab: root.step(event.modifiers & Qt.ShiftModifier ? -1 : 1); return
                    case Qt.Key_Backtab: case Qt.Key_Left: case Qt.Key_H: root.step(-1); return
                    case Qt.Key_Right: case Qt.Key_L: root.step(1); return
                    case Qt.Key_Up: case Qt.Key_K: if (face.item?.move) face.item.move(-1); else if (root.at - down >= 0) root.step(-down); return
                    case Qt.Key_Down: case Qt.Key_J: if (face.item?.move) face.item.move(1); else if (root.at + down < root.windows.length) root.step(down); return
                    case Qt.Key_Home: root.step(-root.at); return
                    case Qt.Key_End: root.step(root.windows.length - 1 - root.at); return
                    case Qt.Key_S: root.restyle(event.modifiers & Qt.ShiftModifier ? -1 : 1); return
                    case Qt.Key_X: case Qt.Key_Delete: root.shut(root.at); return
                    }
                    if (event.key >= Qt.Key_1 && event.key <= Qt.Key_9 && root.windows[event.key - Qt.Key_1]) { root.take(event.key - Qt.Key_1); return }
                    event.accepted = false
                }
                WheelHandler { acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad; onWheel: event => { const by = event.angleDelta.y || event.angleDelta.x; if (by !== 0) root.step(by > 0 ? -1 : 1) } }
                Loader {
                    id: face
                    anchors.fill: parent
                    anchors.topMargin: root.look === "line" ? 0 : AnsiBars.kept("top", window.output)
                    anchors.bottomMargin: root.look === "line" ? 0 : AnsiBars.kept("bottom", window.output)
                    sourceComponent: ({ list: list, panes: panes, stack: stack, line: line, icons: icons, tree: tree, reel: reel })[root.look] ?? null
                }
                Component { id: list; SwitcherList { host: root; open: root.open && root.drawn } }
                Component { id: panes; SwitcherPanes { host: root; open: root.open && root.drawn } }
                Component { id: stack; SwitcherStack { host: root; open: root.open && root.drawn } }
                Component { id: icons; SwitcherIcons { host: root; open: root.open && root.drawn } }
                Component { id: tree; SwitcherTree { host: root; open: root.open && root.drawn } }
                Component { id: reel; SwitcherReel { host: root; open: root.open && root.drawn } }
                Rectangle {
                    readonly property var wear: Tui.dress("switcher")
                    visible: root.open && root.drawn && root.taught && root.look !== "line" && root.look !== "list"
                    x: Math.round((parent.width - width) / 2)
                    y: parent.height - AnsiBars.foot(window.output) - Tui.ch
                    width: keysLine.implicitWidth + Tui.cw * 2
                    height: Tui.ch
                    color: wear.solid
                    TText { id: keysLine; x: Tui.cw; elide: Text.ElideNone; say: root.signs; color: Tui.soft }
                    THints { anchors.fill: parent; lead: 1; words: root.signs; onHinted: (words, sign) => root.pressed(sign) }
                }
                Component { id: line; SwitcherLine { host: root; open: root.open && root.drawn; output: window.output } }
            }
        }
    }
}
