pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import inir
import inir.services
import inir.modules.common
import inir.modules.nihil.style

// Volume and brightness, on a tag pulled from the band when a level moves: the icon, the level and the number. The hand
// keeps it out and can set the level on it.
Item {
    id: root

    property var screen: null
    // This screen's sheet is the one that shows it.
    property bool here: false

    readonly property string position: Config.options?.nihil?.osd?.position ?? "bottom"
    readonly property bool enabled_: root.position !== "off"
    readonly property int holdMs: Config.options?.nihil?.osd?.holdMs ?? 1400

    property string kind: "volume"
    property bool shown: false
    property bool ready: false
    readonly property bool wanted: root.shown && root.here

    readonly property var monitor: Brightness.getMonitorForScreen?.(root.screen) ?? null
    readonly property bool muted: root.kind === "volume" && (Audio.sink?.audio?.muted ?? false)
    // A screen whose brightness cannot be read (no backlight, no DDC) has no level to show.
    readonly property bool lit: Number.isFinite(Number(root.monitor?.brightness))
    readonly property real level: root.kind === "volume" ? (root.muted ? 0 : Audio.value ?? 0) : (root.lit ? root.monitor.brightness : 0)
    readonly property string glyph: root.kind === "brightness" ? "light_mode"
        : (root.muted || root.level <= 0) ? "volume_off"
        : root.level < 0.5 ? "volume_down" : "volume_up"

    implicitWidth: NihilStyle.s(300)
    implicitHeight: NihilStyle.s(52)
    width: implicitWidth
    height: implicitHeight

    function show(kind: string): void {
        if (!root.enabled_ || !root.ready || !root.here || GameMode.suppressNiriToast || (kind === "brightness" && !root.lit))
            return
        root.kind = kind
        root.shown = true
        if (!hand.hovered) hide.restart()
    }

    // Levels settle while the shell starts; nothing shows for those.
    Timer { interval: 1500; running: true; onTriggered: root.ready = true }
    Timer { id: hide; interval: root.holdMs; onTriggered: root.shown = false }

    HoverHandler {
        id: hand
        onHoveredChanged: {
            if (hand.hovered) hide.stop()
            else if (root.shown) hide.restart()
        }
    }

    Connections {
        target: Audio.sink?.audio ?? null
        function onVolumeChanged(): void { if (Audio.ready) root.show("volume") }
        function onMutedChanged(): void { if (Audio.ready) root.show("volume") }
    }
    Connections {
        target: Brightness
        function onBrightnessChanged(): void { root.show("brightness") }
    }
    Connections {
        target: GlobalStates
        function onOsdVolumeOpenChanged(): void {
            if (!GlobalStates.osdVolumeOpen) return
            root.show("volume")
            GlobalStates.osdVolumeOpen = false
        }
        function onOsdBrightnessOpenChanged(): void {
            if (!GlobalStates.osdBrightnessOpen) return
            root.show("brightness")
            GlobalStates.osdBrightnessOpen = false
        }
    }

    NLevel {
        x: NihilStyle.s(10)
        width: parent.width - x - NihilStyle.s(18)
        anchors.verticalCenter: parent.verticalCenter
        keyed: root.kind === "volume"
        glyph: root.glyph
        off: root.muted
        figureSize: NihilStyle.s(18)
        name: root.kind === "volume" ? Translation.tr("Sound") : Translation.tr("Brightness")
        value: root.level
        onTapped: if (Audio.sink?.audio) Audio.sink.audio.muted = !root.muted
        onMoved: value => {
            if (root.kind === "volume") Audio.setSinkVolume(value)
            else root.monitor?.setBrightness(Math.max(0.01, value))
        }
    }
}
