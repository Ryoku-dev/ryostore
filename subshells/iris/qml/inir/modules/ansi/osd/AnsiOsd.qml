pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import inir
import inir.services
import inir.modules.common
import inir.modules.ansi.style
import inir.modules.ansi.state
import inir.modules.ansi.bar

// What just moved, on one row: a level with its gauge and its number, what plays, or the keyboard's layout.
Scope {
    id: root
    readonly property string position: Tui.oneOf(Config.options?.ansi?.osd?.position ?? "bottom", ["bottom", "top", "center", "line", "off"])
    // On the status line, when this screen has one that is there to be read.
    readonly property bool inline: root.position === "line" && AnsiBars.keeps && AnsiBars.enabledEdges.some(edge => AnsiBars.on(edge, root.screen?.name ?? ""))
    readonly property string title: root.kind === "told" ? root.told.title : root.kind === "brightness" ? Translation.tr("Brightness") : root.kind === "mic" ? Translation.tr("Microphone")
        : root.kind === "media" ? (MprisController.isPlaying ? Translation.tr("Playing") : Translation.tr("Paused")) : root.kind === "layout" ? Translation.tr("Keyboard layout") : Translation.tr("Volume")
    readonly property var message: !root.inline || !root.shown ? null : { output: root.screen?.name ?? "", title: root.title, words: root.words, level: root.worded ? -1 : root.level, muted: root.muted }
    onMessageChanged: AnsiBars.said = root.message
    Component.onDestruction: AnsiBars.said = null
    readonly property int holdMs: Math.max(400, Number(Config.options?.ansi?.osd?.holdMs ?? 1300))
    property string kind: "volume"
    property bool shown: false
    property bool ready: false
    property bool held: false
    readonly property var screen: GlobalStates.focusedScreen ?? Quickshell.screens[0]
    readonly property var light: Brightness.getMonitorForScreen(root.screen) ?? null
    readonly property bool worded: root.kind === "media" || root.kind === "layout" || root.kind === "told"
    property var told: ({ title: "", words: "", value: -1 })
    readonly property real charge: root.kind === "told" ? root.told.value / 100 : -1
    readonly property string words: root.kind === "told" ? root.told.words : root.kind === "layout" ? String(NiriService.keyboardLayoutNames[NiriService.currentKeyboardLayoutIndex] ?? "")
        : [MprisController.titleOf(MprisController.activePlayer), MprisController.artistOf(MprisController.activePlayer)].filter(part => part).join(" - ")
    readonly property bool muted: root.kind === "volume" ? Audio.sink?.audio?.muted ?? false : root.kind === "mic" ? Audio.micMuted : false
    readonly property real level: root.kind === "brightness" ? Number(root.light?.brightness ?? 0) : root.kind === "mic" ? Audio.micVolume : Audio.value

    function show(kind: string): void {
        if (root.position === "off" || !root.ready || GlobalStates.screenLocked || GameMode.suppressNiriToast) return
        if (kind === "brightness" && !Number.isFinite(Number(root.light?.brightness))) return
        root.kind = kind
        root.held = !root.inline
        root.shown = true
        hide.restart()
    }
    // Levels settle while the shell starts; nothing shows for those.
    Timer { interval: 1500; running: true; onTriggered: root.ready = true }
    Timer { id: hide; interval: root.holdMs; onTriggered: root.shown = false }
    Connections {
        target: Audio.sink?.audio ?? null
        function onVolumeChanged(): void { if (Audio.ready) root.show("volume") }
        function onMutedChanged(): void { if (Audio.ready) root.show("volume") }
    }
    Connections { target: AnsiState; function onTold(title: string, words: string): void { root.told = { title, words, value: -1 }; root.show("told") } }
    // Something plugged in, paired or lost.
    Connections { target: DeviceEvents; function onHappened(event: var): void {
        if (GameMode.active) return
        // A name of a device is written as it is.
        root.told = event.detail ? { title: event.title, words: String(event.detail), raw: true, value: event.value ?? -1 } : { title: "", words: event.title, value: event.value ?? -1 }
        root.show("told")
    } }
    Connections { target: Brightness; function onBrightnessChanged(): void { root.show("brightness") } }
    Connections {
        target: GlobalStates
        function onOsdVolumeOpenChanged(): void { if (GlobalStates.osdVolumeOpen) { root.show("volume"); GlobalStates.osdVolumeOpen = false } }
        function onOsdBrightnessOpenChanged(): void { if (GlobalStates.osdBrightnessOpen) { root.show("brightness"); GlobalStates.osdBrightnessOpen = false } }
        function onOsdMediaOpenChanged(): void { if (GlobalStates.osdMediaOpen) { if (MprisController.activePlayer) root.show("media"); GlobalStates.osdMediaOpen = false } }
        function onOsdKeyboardLayoutOpenChanged(): void { if (GlobalStates.osdKeyboardLayoutOpen) { root.show("layout"); GlobalStates.osdKeyboardLayoutOpen = false } }
        function onOsdMicOpenChanged(): void { if (GlobalStates.osdMicOpen) { root.show("mic"); GlobalStates.osdMicOpen = false } }
    }
    LazyLoader {
        active: root.held
        component: PanelWindow {
            id: window
            screen: root.screen
            color: "transparent"
            exclusionMode: ExclusionMode.Ignore
            anchors { top: root.position === "top"; bottom: root.position === "bottom" || root.position === "line" }
            readonly property string output: window.screen?.name ?? ""
            margins { top: AnsiBars.kept("top", window.output) + Tui.ch; bottom: AnsiBars.foot(window.output) }
            implicitWidth: Tui.cw * Math.round(Tui.clamp(Number(Config.options?.ansi?.osd?.width ?? 44), 24, 90))
            implicitHeight: Tui.ch * 3
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "quickshell:ansi-osd"
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
            BackgroundEffect.blurRegion: CompositorService.blurRegions && Tui.nativeBlur && reveal.blurs ? reveal.region : null
            TReveal {
                id: reveal
                anchors.fill: parent
                open: root.shown
                upward: root.position === "bottom" || root.position === "line"
                onGone: root.held = false
                TFrame {
                    anchors.fill: parent
                    ground: true
                    padX: 1
                    title: root.title
                    raw: root.kind === "told" && root.told.raw === true
                    TText { visible: root.worded; width: parent.width - (charge.visible ? Tui.cw * 17 : 0); say: root.words; font.bold: true }
                    TGauge { id: charge; visible: root.charge >= 0; anchors.right: parent.right; anchors.rightMargin: Tui.cw * 6; width: Tui.cw * 10; value: root.charge }
                    TText { visible: charge.visible; anchors.right: parent.right; elide: Text.ElideNone; say: Math.round(root.charge * 100) + "%"; font.bold: true }
                    TSlider {
                        visible: !root.worded
                        width: parent.width - Tui.cw * 6
                        to: root.kind === "volume" ? Math.max(1, Audio.ceiling) : 1
                        value: root.level
                        fillColor: root.muted ? Tui.dim : Tui.accent
                        name: root.kind
                        onMoved: value => {
                            hide.restart()
                            if (root.kind === "brightness") root.light?.setBrightness(value)
                            else if (root.kind === "mic") Audio.setSourceVolume(value)
                            else Audio.setSinkVolume(value)
                        }
                    }
                    TText { visible: !root.worded; anchors.right: parent.right; elide: Text.ElideNone; say: root.muted ? "mute" : Math.round(root.level * 100) + "%"; font.bold: true; color: root.muted ? Tui.dim : Tui.fg }
                }
            }
        }
    }
}
