pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import inir.services
import inir.modules.common
import inir.modules.common.functions
import inir.modules.common.widgets
import inir.modules.waffle.looks
import inir.modules.waffle.settings

WSettingsPage {
    id: root
    settingsPageIndex: 27
    pageTitle: Translation.tr("Sound")
    pageIcon: "speaker-2"
    pageDescription: Translation.tr("Volume, sound pack and event sounds")

    WSettingsCard {
        section: Translation.tr("Audio")
        collapsible: true
        expanded: false
        title: Translation.tr("Volume protection")
        icon: "speaker-mute"
        description: Translation.tr("Limit volume to prevent hearing damage")
        toggle: true
        checked: Config.options?.audio?.protection?.enable ?? false
        onToggled: on => Config.setNestedValue("audio.protection.enable", on)

        WSettingsSpinBox {
            label: Translation.tr("Maximum volume")
            icon: "speaker-1"
            suffix: "%"
            from: 50; to: 150; stepSize: 5
            value: Config.options?.audio?.protection?.maxAllowed ?? 99
            onValueChanged: Config.setNestedValue("audio.protection.maxAllowed", value)
        }
        WSettingsSpinBox {
            label: Translation.tr("Max increase per step")
            icon: "speaker-settings"
            description: Translation.tr("Maximum volume increase per key press")
            suffix: "%"
            from: 1; to: 20; stepSize: 1
            value: Config.options?.audio?.protection?.maxAllowedIncrease ?? 10
            onValueChanged: Config.setNestedValue("audio.protection.maxAllowedIncrease", value)
        }
    }

    WSettingsCard {
        title: Translation.tr("Sounds")
        icon: "music-note-2"

        WSettingsDropdown {
            label: Translation.tr("Sound pack")
            icon: "music-note-2"
            description: Translation.tr("Add your own as a folder in ~/.local/share/inir/sounds, one file per event.")
            currentValue: Audio.selectedPack
            options: Audio.packChoices.map(pack => ({ value: pack, displayName: Audio.packLabel(pack) }))
            onSelected: newValue => Audio.choosePack(newValue)
        }

        WSettingsButton {
            label: Audio.packLabel(Audio.soundPack)
            description: Audio.packSource(Audio.soundPack)
            icon: "music-note-2"
            buttonText: Translation.tr("Preview")
            onButtonClicked: Audio.previewEvent("notification", Audio.soundPack)
        }

        WSettingsSwitch {
            label: Translation.tr("Startup and lock")
            icon: "power"
            description: Translation.tr("A chime when the desktop starts, locks and unlocks")
            checked: Config.options?.sounds?.session ?? false
            onToggled: checked => Config.setNestedValue("sounds.session", checked)
        }

        WSettingsSwitch {
            label: Translation.tr("Interface sounds")
            icon: "cursor-click"
            description: Translation.tr("Soft sounds as panels open, toggles flip and you move through lists")
            checked: Config.options?.sounds?.ui ?? false
            onToggled: checked => Config.setNestedValue("sounds.ui", checked)
        }

        WSettingsSpinBox {
            visible: Config.options?.sounds?.ui ?? false
            label: Translation.tr("Interface volume")
            icon: "speaker-1"
            suffix: "%"
            from: 0; to: 100; stepSize: 5
            value: Math.round((Config.options?.sounds?.uiVolume ?? 0.6) * 100)
            onValueChanged: Config.setNestedValue("sounds.uiVolume", value / 100)
        }

        WSettingsSwitch {
            label: Translation.tr("Battery sounds")
            icon: "speaker"
            checked: Config.options?.sounds?.battery ?? false
            onToggled: checked => Config.setNestedValue("sounds.battery", checked)
        }

        WSettingsSwitch {
            label: Translation.tr("Notification sounds")
            icon: "music-note-2"
            checked: Config.options?.sounds?.notifications ?? false
            onToggled: checked => Config.setNestedValue("sounds.notifications", checked)
        }

        WSettingsSpinBox {
            label: Translation.tr("Sound volume")
            icon: "speaker-1"
            suffix: "%"
            from: 0; to: 100; stepSize: 5
            value: Math.round((Config.options?.sounds?.volume ?? 0.5) * 100)
            onValueChanged: Config.setNestedValue("sounds.volume", value / 100)
        }
    }

    WSettingsCard {
        id: eventSoundsCard
        title: Translation.tr("Event sounds")
        description: Translation.tr("Pick the sound each event plays: one from any sound pack, or any audio file")
        icon: "music-note-2"
        // 23 rows: an expander, as Windows folds a long list under one card
        collapsible: true
        expanded: false

        // One row per shell sound event (keys match the files of a sound pack)
        readonly property var soundEventRows: Audio.eventRows.map(event => ({ key: event.key, label: Translation.tr(event.label) }))

        Repeater {
            model: eventSoundsCard.soundEventRows
            delegate: WSoundEventRow {
                required property var modelData
                label: modelData.label
                eventId: modelData.key
            }
        }
    }
}
