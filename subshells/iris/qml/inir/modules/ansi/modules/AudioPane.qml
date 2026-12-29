pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Services.Pipewire
import inir.services
import inir.modules.ansi.style

// The mixer: what comes out, what goes in, each app, and where each goes.
Pane {
    id: root
    readonly property var lines: [{ kind: "out" }, { kind: "in" }]
        .concat(Audio.outputAppNodes.filter(node => node?.audio).map(node => ({ kind: "app", node })))
        .concat(Audio.outputDevices.length > 0 ? [{ kind: "head", text: "Output" }] : [])
        .concat(Audio.outputDevices.map(node => ({ kind: "sink", node })))
        .concat(Audio.inputDevices.length > 0 ? [{ kind: "head", text: "Input" }] : [])
        .concat(Audio.inputDevices.map(node => ({ kind: "source", node })))
    wants: root.lines.length
    status: (Audio.sink?.audio?.muted ?? false) ? Translation.tr("Muted") : Math.round(Audio.value * 100) + "%"
    hints: "←→ " + Translation.tr("Level") + "  m " + Translation.tr("Mute") + "  ⏎ " + Translation.tr("Use")

    function levelOf(line: var): real { return line.kind === "out" ? Audio.value : line.kind === "in" ? Audio.micVolume : line.node?.audio?.volume ?? 0 }
    function mutedOf(line: var): bool { return line.kind === "out" ? Audio.sink?.audio?.muted ?? false : line.kind === "in" ? Audio.micMuted : line.node?.audio?.muted ?? false }
    function setLevel(line: var, to: real): void {
        if (line.kind === "out") Audio.setSinkVolume(to)
        else if (line.kind === "in") Audio.setSourceVolume(to)
        else if (line.node?.audio) line.node.audio.volume = to
    }
    function mute(line: var): void {
        if (line.kind === "out") Audio.toggleMute()
        else if (line.kind === "in") Audio.toggleMicMute()
        else if (line.node?.audio) line.node.audio.muted = !line.node.audio.muted
    }
    function use(line: var): void {
        if (line.kind === "sink") Audio.setDefaultSink(line.node)
        else if (line.kind === "source") Audio.setDefaultSource(line.node)
        else root.mute(line)
    }
    // The volume and the microphone always fit whole, however narrow the pane.
    readonly property int names: Math.min(Math.floor(root.cols * 0.5), Math.max(Math.min(16, Math.floor(root.cols * 0.32)),
        Translation.tr("Volume").length + 1, Translation.tr("Microphone").length + 1))
    readonly property var here: root.lines[list.currentIndex] ?? null
    readonly property bool levelled: ["out", "in", "app"].includes(root.here?.kind ?? "")
    function key(event: var): bool {
        const by = event.key === Qt.Key_Left || event.key === Qt.Key_H ? -0.05 : event.key === Qt.Key_Right || event.key === Qt.Key_L ? 0.05 : 0
        if (by !== 0 && root.levelled) { root.setLevel(root.here, Tui.clamp(root.levelOf(root.here) + by, 0, root.here.kind === "out" ? Audio.ceiling : 1)); return true }
        if (event.key === Qt.Key_M && root.levelled) { root.mute(root.here); return true }
        return list.key(event)
    }
    PwObjectTracker { objects: Audio.outputAppNodes }

    TList {
        id: list
        anchors.fill: parent
        active: root.active
        model: root.lines
        passes: index => root.lines[index]?.kind === "head"
        onUsed: index => root.use(root.lines[index])
        delegate: TRow {
            id: row
            required property var modelData
            readonly property bool level: ["out", "in", "app"].includes(modelData.kind)
            readonly property bool muted: level && root.mutedOf(modelData)
            readonly property bool chosen: modelData.kind === "sink" ? modelData.node === Audio.sink : modelData.kind === "source" ? modelData.node === Audio.source : false
            readonly property string called: modelData.kind === "out" ? Tui.say(Translation.tr("Volume")) : modelData.kind === "in" ? Tui.say(Translation.tr("Microphone"))
                : modelData.kind === "app" ? Audio.appNodeDisplayName(modelData.node) : modelData.kind === "head" ? Tui.say(Translation.tr(modelData.text)) : Audio.friendlyDeviceName(modelData.node)
            enabled: modelData.kind !== "head"
            words: level ? Tui.pad(called, root.names) : called
            strong: modelData.kind === "head"
            tone: modelData.kind === "head" ? Tui.accent : muted ? Tui.dim : Tui.fg
            lead: level || modelData.kind === "head" ? "" : chosen ? "(x)" : "( )"
            leadTone: chosen ? Tui.accent : Tui.dim
            Row {
                visible: row.level
                spacing: Tui.cw
                TSlider {
                    width: row.level ? Math.max(4, root.cols - root.names - 10) * Tui.cw : 0
                    to: row.modelData.kind === "out" ? Math.max(1, Audio.ceiling) : 1
                    value: row.level ? root.levelOf(row.modelData) : 0
                    fillColor: row.muted ? Tui.dim : Tui.accent
                    activeFocusOnTab: false
                    name: row.called
                    onMoved: value => root.setLevel(row.modelData, value)
                }
                TButton {
                    plain: true
                    raw: true
                    focusable: false
                    implicitWidth: Tui.cw * 5
                    label: row.muted ? "off" : Tui.padLeft(Math.round((row.level ? root.levelOf(row.modelData) : 0) * 100), 3)
                    name: Translation.tr("Mute")
                    onClicked: root.mute(row.modelData)
                }
            }
        }
    }
}
