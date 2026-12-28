import QtQuick
import inir.services
import inir.modules.common
import inir.modules.waffle.looks

OSDValue {
    id: root
    iconName: WIcons.volumeIcon ?? "speaker"
    label: Translation.tr("Volume")
    value: Audio.sink?.audio.volume ?? 0
    muted: Audio.sink?.audio.muted ?? false

    canMute: true
    adjustable: !!Audio.sink?.audio
    onMuteRequested: Audio.toggleMute()
    onSetLevel: level => Audio.setSinkVolume(level)

    Connections {
        // Listen to volume changes
        target: Audio.sink?.audio ?? null
        function onVolumeChanged() {
            if (Audio.ready)
                root.timer.restart();
        }
        function onMutedChanged() {
            if (Audio.ready)
                root.timer.restart();
        }
    }
}
