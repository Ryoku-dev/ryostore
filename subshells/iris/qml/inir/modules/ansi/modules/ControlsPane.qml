pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import inir.services
import inir.modules.common
import inir.modules.common.models.quickToggles
import inir.modules.ansi.style

// The switches of the machine, one to a row.
Pane {
    id: root
    readonly property var light: Brightness.getMonitorForScreen(root.QsWindow.window?.screen ?? Quickshell.screens[0])
    NetworkToggle { id: net }
    BluetoothToggle { id: blue }
    NotificationToggle { id: calls }
    DarkModeToggle { id: dark }
    NightLightToggle { id: night }
    IdleInhibitorToggle { id: awake }
    GameModeToggle { id: game }
    PowerProfilesToggle { id: profile }
    VpnToggle { id: vpn }
    MusicRecognitionToggle { id: song }
    ColorPickerToggle { id: picker }
    ScreenSnipToggle { id: snip }
    OnScreenKeyboardToggle { id: keyboard }
    readonly property var levels: [{ level: "volume" }, { level: "mic" }].concat(Number.isFinite(Number(root.light?.brightness)) ? [{ level: "light" }] : [])
    readonly property var lines: root.levels
        .concat([net, blue, calls, night, dark, awake, game, profile, vpn].filter(toggle => toggle.available).map(toggle => ({ toggle })))
        .concat([snip, picker, song, keyboard].filter(toggle => toggle.available).map(toggle => ({ toggle, act: true })))
    wants: root.lines.length
    hints: "␣ " + Translation.tr("Switch") + "  ←→ " + Translation.tr("Level")
    readonly property var here: root.lines[list.currentIndex] ?? null

    function valueOf(level: string): real { return level === "volume" ? Audio.value : level === "mic" ? Audio.micVolume : root.light?.brightness ?? 0 }
    function setValue(level: string, to: real): void {
        if (level === "volume") Audio.setSinkVolume(to)
        else if (level === "mic") Audio.setSourceVolume(to)
        else root.light?.setBrightness(to)
    }
    function use(line: var): void {
        if (!line) return
        if (line.level === "volume") Audio.toggleMute()
        else if (line.level === "mic") Audio.toggleMicMute()
        else if (line.toggle) {
            if (line.act) root.done()
            line.toggle.mainAction()
        }
    }
    function key(event: var): bool {
        const by = event.key === Qt.Key_Left || event.key === Qt.Key_H ? -0.05 : event.key === Qt.Key_Right || event.key === Qt.Key_L ? 0.05 : 0
        if (by !== 0 && root.here?.level) { root.setValue(root.here.level, Tui.clamp(root.valueOf(root.here.level) + by, 0, root.here.level === "volume" ? Audio.ceiling : 1)); return true }
        if (event.key === Qt.Key_Space) { root.use(root.here); return true }
        return list.key(event)
    }
    TList {
        id: list
        anchors.fill: parent
        active: root.active
        model: root.lines
        // Enter on the VPN opens its list; Space is its switch.
        onUsed: index => { if (root.lines[index]?.toggle === vpn) Vpn.openList(); else root.use(root.lines[index]) }
        delegate: TRow {
            id: row
            required property var modelData
            readonly property string level: modelData.level ?? ""
            readonly property var toggle: modelData.toggle ?? null
            readonly property bool on: toggle?.toggled ?? false
            // Somebody named it: a network, a device.
            readonly property bool named: toggle === net || toggle === vpn || toggle === blue && BluetoothStatus.firstActiveDevice !== null
            readonly property bool muted: level === "volume" ? Audio.sink?.audio?.muted ?? false : level === "mic" ? Audio.micMuted : false
            lead: level.length > 0 ? "" : modelData.act ? " > " : on ? "[x]" : "[ ]"
            leadTone: on ? Tui.accent : Tui.dim
            words: Tui.say(level === "volume" ? Translation.tr("Volume") : level === "mic" ? Translation.tr("Microphone") : level === "light" ? Translation.tr("Brightness") : toggle?.name ?? "")
            tone: muted ? Tui.dim : on || level.length > 0 ? Tui.fg : Tui.soft
            strong: on
            end: root.cols >= 30 && toggle && !modelData.act && toggle.hasStatusText && toggle.statusText ? (named ? toggle.statusText : Tui.say(Translation.tr(toggle.statusText))) : ""
            Row {
                visible: row.level.length > 0
                spacing: Tui.cw
                TSlider {
                    width: row.level.length > 0 ? Math.max(root.cols < 24 ? 0 : 4, root.cols - 20) * Tui.cw : 0
                    visible: width > 0
                    to: row.level === "volume" ? Math.max(1, Audio.ceiling) : 1
                    value: row.level.length > 0 ? root.valueOf(row.level) : 0
                    fillColor: row.muted ? Tui.dim : Tui.accent
                    activeFocusOnTab: false
                    name: row.words
                    onMoved: value => root.setValue(row.level, value)
                }
                TText { width: Tui.cw * 3; horizontalAlignment: Text.AlignRight; say: row.muted ? "off" : String(Math.round((row.level.length > 0 ? root.valueOf(row.level) : 0) * 100)) }
            }
        }
    }
}
