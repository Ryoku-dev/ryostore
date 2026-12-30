import QtQuick
import Ryoku.Ui.Singletons
import shell.services as Ryoku
import "../../../kit"

// Volume, microphone and screen brightness, each in a well; the chevron lists the devices.
Column {
    id: root
    spacing: Look.px(8)
    property string list: ""      // "out" or "in" while a chooser is open

    Caption { width: root.width; text: I18n.tr("Levels") }

    component Sound: Column {
        id: sound
        property string kind: "out"
        property var node: null
        property var devices: []
        property string icon: ""
        property string label: ""
        readonly property bool open: root.list === kind
        width: root.width; spacing: Look.px(6)
        visible: !!node?.audio
        Row {
            width: parent.width; spacing: Look.px(8)
            Slide {
                width: parent.width - pick.width - parent.spacing
                label: sound.label; icon: sound.icon
                value: sound.node?.audio?.volume ?? 0
                tone: sound.node?.audio?.muted ? Look.mute : Look.steel
                step: 0.01
                onMoved: v => Ryoku.Audio.setNodeVolume(sound.node, v)
                onIconClicked: if (sound.node?.audio) sound.node.audio.muted = !sound.node.audio.muted
                Keys.onSpacePressed: if (sound.node?.audio) sound.node.audio.muted = !sound.node.audio.muted
            }
            Dial {
                id: pick
                size: 46; icon: sound.open ? "expand_less" : "expand_more"
                tip: I18n.tr("Choose device"); press.activeFocusOnTab: true
                visible: sound.devices.length > 0
                onClicked: root.list = sound.open ? "" : sound.kind
                FocusRing { on: pick.press.activeFocus }
            }
        }
        Column {
            width: parent.width; spacing: Look.px(4)
            visible: sound.open
            Repeater {
                model: sound.open ? sound.devices.filter(Ryoku.Audio.alive) : []
                Line {
                    required property var modelData
                    width: sound.width
                    icon: sound.kind === "in" ? "mic" : Ryoku.Audio.isBluez(modelData) ? "headphones" : "speaker"
                    text: Ryoku.Audio.nodeLabel(modelData)
                    current: modelData === sound.node
                    onClicked: { sound.kind === "in" ? Ryoku.Audio.setInput(modelData) : Ryoku.Audio.setOutput(modelData); root.list = "" }
                }
            }
        }
    }

    Sound { kind: "out"; node: Ryoku.Audio.sink; devices: Ryoku.Audio.outputs; label: I18n.tr("Volume"); icon: node?.audio?.muted ? "volume_off" : "volume_up" }
    Sound { kind: "in"; node: Ryoku.Audio.source; devices: Ryoku.Audio.inputs; label: I18n.tr("Microphone"); icon: node?.audio?.muted ? "mic_off" : "mic" }
    Slide {
        width: parent.width
        visible: Ryoku.Devices.backlightAvailable
        label: I18n.tr("Brightness"); icon: "light_mode"
        value: Math.max(0, Ryoku.Devices.backlightPct) / 100
        step: 0.01
        onMoved: v => Ryoku.Devices.setBacklight(v * 100)
    }
    Repeater {
        model: Ryoku.Devices.ddcMonitors
        Slide {
            required property var modelData
            readonly property var level: Ryoku.Devices.ddcLevels[String(modelData.bus)]
            width: root.width
            visible: level !== undefined
            label: modelData.label; icon: "monitor"
            value: (level ?? 0) / 100
            step: 0.05
            onDone: v => Ryoku.Devices.setBrightness(modelData.bus, v * 100)
            Component.onCompleted: Ryoku.Devices.readBrightness(modelData.bus)
        }
    }
}
