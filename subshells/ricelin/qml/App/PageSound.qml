import QtQuick
import shell.services as Services

AppPage {
    id: page
    pageId: "sound"

    AppGroup {
        title: "Equalizer"
        hint: "Uses Ryoku's shared output equalizer"
        AppRow {
            label: "Equalizer"
            sub: Services.Equalizer.on && !Services.Equalizer.running ? "Starting or unavailable" : "Adjust the sound of the default output"
            key: "sound.enabled"
            AppToggle {
                checked: Services.Equalizer.on
                onToggled: enabled => Services.Equalizer.setOn(enabled)
            }
        }
        AppRow {
            label: "Preset"
            key: "sound.preset"
            AppSelect {
                options: Services.Equalizer.presets
                enabled: Services.Equalizer.on
                value: Services.Equalizer.preset
                placeholder: Services.Equalizer.preset
                onPicked: preset => Services.Equalizer.applyPreset(preset)
            }
        }
        Repeater {
            model: Services.Equalizer.bandLabels
            AppRow {
                id: band
                required property int index
                required property string modelData
                label: modelData + " Hz"
                AppSlider {
                    enabled: Services.Equalizer.on
                    from: -Services.Equalizer.range
                    to: Services.Equalizer.range
                    step: 1
                    unit: "dB"
                    value: Services.Equalizer.gainAt(band.index)
                    onCommitted: gain => Services.Equalizer.setBand(band.index, gain)
                }
            }
        }
    }
}
