pragma ComponentBehavior: Bound
import QtQuick
import inir
import inir.services
import inir.modules.common
import inir.modules.iris.components
import inir.modules.iris.style
import inir.modules.iris.prism.core
import inir.modules.iris.prism.model
import inir.modules.iris.prism.controls

// Home is the person's: over it, their own wallpaper as the page's cover (FolioPanel); here what they change every day, as
// tracks, then the two levels people reach for most. A machine without a sound server or a dimmable screen shows no level.
Column {
    id: root
    signal reach(var row)
    readonly property real margin: root.width >= PrismTheme.dp(680) ? PrismTheme.groupMargin : 0
    // The screen Settings stands on, or the first one: its brightness is the one people mean.
    readonly property var monitor: Brightness.monitors.find(entry => entry.screen?.name === NiriService.currentOutput) ?? Brightness.monitors[0] ?? null
    // A screen that answers with a level (a nested or virtual output reads "ready" with none).
    readonly property bool dims: Boolean(root.monitor?.ready) && Number.isFinite(Number(root.monitor?.brightness))
    spacing: PrismTheme.dp(18)

    FolioHome {
        width: root.width
        margin: root.margin
        onReach: row => root.reach(row)
    }
    Column {
        x: root.margin
        width: root.width - x
        spacing: PrismTheme.dp(10)
            Row {
                visible: Audio.ready
                width: parent.width
                spacing: PrismTheme.dp(10)
                PrismRound {
                    id: mute
                    anchors.verticalCenter: parent.verticalCenter
                    implicitWidth: PrismTheme.dp(30)
                    ghost: !Boolean(Audio.sink?.audio?.muted)
                    lit: Boolean(Audio.sink?.audio?.muted)
                    glyph: Audio.sink?.audio?.muted ? "volume_off" : "volume_up"
                    glyphSize: PrismTheme.dp(16)
                    Accessible.name: Translation.tr("Mute")
                    onClicked: Audio.toggleMute()
                }
                PrismSlider {
                    id: volume
                    width: parent.width - mute.width - parent.spacing
                    anchors.verticalCenter: parent.verticalCenter
                    label: Math.round(volume.live) + "%"
                    Accessible.name: Translation.tr("Volume")
                    from: 0
                    to: 100
                    value: Math.round(Audio.value * 100)
                    onMoved: value => { Audio.lastUserChange = Date.now(); if (Audio.sink?.audio) Audio.sink.audio.volume = value / 100 }
                    onCommitted: value => { Audio.lastUserChange = Date.now(); if (Audio.sink?.audio) Audio.sink.audio.volume = value / 100 }
                }
            }
            Row {
                visible: root.dims
                width: parent.width
                spacing: PrismTheme.dp(10)
                Item {
                    width: PrismTheme.dp(30)
                    height: width
                    anchors.verticalCenter: parent.verticalCenter
                    PrismGlyph {
                        anchors.centerIn: parent
                        text: "light_mode"
                        iconSize: PrismTheme.dp(16)
                        filled: true
                        color: IrisTone.ink2
                    }
                }
                PrismSlider {
                    id: light
                    width: parent.width - PrismTheme.dp(30) - parent.spacing
                    anchors.verticalCenter: parent.verticalCenter
                    label: Math.round(light.live) + "%"
                    Accessible.name: Translation.tr("Brightness")
                    from: 1
                    to: 100
                    value: Math.round(Number(root.monitor?.brightness ?? 0) * 100)
                    onMoved: value => root.monitor?.setBrightness(value / 100)
                    onCommitted: value => root.monitor?.setBrightness(value / 100)
                }
            }
    }
}
