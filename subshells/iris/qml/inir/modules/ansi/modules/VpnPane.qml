pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.modules.ansi.style

// The VPNs there are: Enter connects one, leaves it, or gives up while it connects.
Pane {
    id: root
    readonly property var choices: Vpn.choices
    readonly property bool wanted: root.live && root.visible
    readonly property bool secret: Vpn.needsSecrets && Vpn.failed.length > 0
    property bool holding: false
    function hold(on: bool): void {
        if (on === root.holding) return
        root.holding = on
        if (on) Vpn.keepAlive()
        else Vpn.releaseKeepAlive()
    }
    drawing: "key"
    empty: root.choices.length === 0 ? Translation.tr("No VPN yet. Import the .conf or .ovpn file your provider gives you, or install Tailscale.") : ""
    cure: Vpn.hasNmcli ? Translation.tr("Import a file…") : ""
    onCured: Vpn.chooseProfileFile()
    rawStatus: Vpn.moving === null && Vpn.connected
    status: Vpn.available ? Vpn.summary : ""
    wants: Math.max(4, root.choices.length) + (note.visible ? note.lines + 1 : 0)
    hints: root.choices.length === 0 ? "" : "⏎ " + Translation.tr("Connect") + (root.secret ? "  p " + Translation.tr("Password") : "") + (Vpn.hasNmcli ? "  i " + Translation.tr("Import") : "")
    onWantedChanged: root.hold(root.wanted)
    Component.onCompleted: root.hold(root.wanted)
    Component.onDestruction: root.hold(false)
    // A file chooser, NetworkManager's editor or a terminal opens with nothing over it.
    Connections {
        target: Vpn
        enabled: root.holding && !root.desk
        function onHandOff(): void { root.done() }
    }
    function key(event: var): bool {
        if (event.key === Qt.Key_P && root.secret) { Vpn.askSecrets(Vpn.failed); return true }
        if (event.key === Qt.Key_I && Vpn.hasNmcli) { Vpn.chooseProfileFile(); return true }
        return list.key(event)
    }
    TList {
        id: list
        width: parent.width
        height: parent.height - (note.visible ? (note.lines + 1) * Tui.ch : 0)
        active: root.active
        model: root.choices.length
        onUsed: index => Vpn.choose(root.choices[index]?.id ?? "")
        delegate: TRow {
            readonly property var choice: root.choices[index] ?? null
            readonly property string how: choice?.state ?? "off"
            words: choice?.name ?? ""
            lead: how === "busy" ? " ~ " : how === "on" ? "[x]" : "[ ]"
            leadTone: how === "failed" ? Tui.red : how === "off" ? Tui.dim : Tui.accent
            strong: how === "on"
            tone: how === "on" ? Tui.accent : Tui.fg
            // The type of a profile is written as its people write it; the rest are the shell's own words.
            end: how === "off" && choice?.kind ? choice.note : Tui.say(choice?.note ?? "")
            endTone: how === "failed" ? Tui.red : Tui.dim
        }
    }
    TText {
        id: note
        readonly property int lines: Math.min(3, Math.ceil(say.length / Math.max(1, root.cols - 2)))
        visible: Vpn.errorText.length > 0 && root.choices.length > 0
        anchors.bottom: parent.bottom
        x: Tui.cw
        width: parent.width - Tui.cw * 2
        height: note.lines * Tui.ch
        wrapMode: Text.Wrap
        maximumLineCount: 3
        say: Vpn.errorText
        color: Tui.red
    }
}
