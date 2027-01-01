pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import "../common"
import "../services"

// The mixer page of the sound panel. Output: the general volume with the
// live sound of the speakers under it, and the devices (the chosen one is
// the default). Programs: each with its own volume, meter and device.
// Input: the microphone's volume with its live level, and the microphones.
Column {
    id: root

    spacing: 10

    Watching {
        panel: "media"
        onLooking: on => Mixer.use(on)
    }

    // ── Output
    SectionLabel {
        width: root.width
        text: I18n.t("output")
        order: 0
    }
    Reveal {
        width: root.width
        order: 1

        LevelRow {
            width: root.width
            node: Mixer.sink
            icon: Audio.muted ? "volumeMute" : "volume"
            muted: Audio.muted
            value: Audio.volume
            label: I18n.t("volume")
            onToggled: Audio.toggleMute()
            onMoved: v => Audio.setVolume(v)
        }
    }
    Repeater {
        model: Mixer.sinks

        delegate: Reveal {
            id: sinkItem
            required property var modelData
            required property int index
            width: root.width
            order: 2 + sinkItem.index

            DeviceRow {
                width: root.width
                node: sinkItem.modelData
                chosen: sinkItem.modelData === Mixer.sink
                onPick: Mixer.setDefaultSink(sinkItem.modelData)
            }
        }
    }

    // ── Programs
    SectionLabel {
        width: root.width
        text: I18n.t("programs") + (Mixer.programs.length > 0 ? " (" + Mixer.programs.length + ")" : "")
        order: 3 + Mixer.sinks.length
    }
    Repeater {
        model: ScriptModel {
            values: Mixer.programs
        }

        delegate: Reveal {
            id: streamItem
            required property string modelData
            required property int index
            width: root.width
            order: 4 + Mixer.sinks.length + streamItem.index

            StreamRow {
                width: root.width
                stream: Mixer.mainOf(streamItem.modelData)
            }
        }
    }
    Reveal {
        visible: Mixer.programs.length === 0
        width: root.width
        order: 4 + Mixer.sinks.length

        Item {
            width: root.width
            height: 64

            Star {
                anchors.horizontalCenter: parent.horizontalCenter
                y: 8
                size: 14
                color: Theme.text3
            }
            Txt {
                anchors.horizontalCenter: parent.horizontalCenter
                y: 32
                text: I18n.t("noPrograms")
                font.pixelSize: 12
                color: Theme.text3
            }
        }
    }

    // ── Input
    SectionLabel {
        width: root.width
        text: I18n.t("input")
        order: 5 + Mixer.sinks.length + Mixer.programs.length
    }
    Reveal {
        width: root.width
        order: 6 + Mixer.sinks.length + Mixer.programs.length

        LevelRow {
            width: root.width
            node: Mixer.source
            icon: Audio.micMuted ? "micOff" : "mic"
            muted: Audio.micMuted
            value: Audio.micVolume
            label: I18n.t("microphone")
            onToggled: Audio.toggleMic()
            onMoved: v => Audio.setMicVolume(v)
        }
    }
    Repeater {
        model: Mixer.sources

        delegate: Reveal {
            id: sourceItem
            required property var modelData
            required property int index
            width: root.width
            order: 7 + Mixer.sinks.length + Mixer.programs.length + sourceItem.index

            DeviceRow {
                width: root.width
                node: sourceItem.modelData
                chosen: sourceItem.modelData === Mixer.source
                onPick: Mixer.setDefaultSource(sourceItem.modelData)
            }
        }
    }

    // A volume with the node's live level under its fill.
    component LevelRow: Item {
        id: lr

        property var node: null
        property string icon: "volume"
        property bool muted: false
        property real value: 0
        property string label: ""

        signal toggled
        signal moved(real v)

        height: 34

        Loader {
            id: tap
            active: lr.node !== null && lr.visible && Mixer.metersOn
            source: Mixer.peakUrl
            onLoaded: item.node = Qt.binding(() => lr.node)
        }

        GlyphBtn {
            id: lrMute
            // The sign itself stands on the edge.
            x: -7
            anchors.verticalCenter: parent.verticalCenter
            icon: lr.icon
            alert: lr.muted
            label: I18n.t("mute")
            onClicked: lr.toggled()
        }
        Slider {
            x: lrMute.width + 1
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - x - 44
            from: 0
            to: 100
            wheelStep: 5
            unit: "%"
            label: lr.label
            value: Math.round(Math.min(1, lr.value) * 100)
            level: tap.item?.peak ?? -1
            muted: lr.muted
            onMoved: v => lr.moved(v / 100)
        }
        Txt {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            text: Math.round(lr.value * 100)
            font.pixelSize: 14
            weight: Font.Medium
            color: lr.muted ? Theme.text3 : Theme.text1
        }
    }

    // A device: its kind, its name, "default" in gold when it is; a press
    // makes it the default.
    component DeviceRow: ListRow {
        id: dr

        property var node: null
        property bool chosen: false

        signal pick

        implicitHeight: 48
        selected: dr.chosen
        onClicked: dr.pick()

        Icon {
            id: drIcon
            anchors.verticalCenter: parent.verticalCenter
            name: Mixer.kindIcon(dr.node)
            size: 18
            color: dr.chosen ? Theme.select : Theme.text2
        }
        Column {
            x: drIcon.width + 12
            width: parent.width - x - drPct.width - 8
            anchors.verticalCenter: parent.verticalCenter
            spacing: 1

            Txt {
                width: parent.width
                text: Mixer.deviceName(dr.node)
                font.pixelSize: 13
                weight: Font.Medium
                color: dr.chosen ? Theme.select : Theme.text1
            }
            Txt {
                visible: dr.chosen
                text: I18n.t("defaultDevice")
                font.pixelSize: 11
                color: Theme.gold
            }
        }
        Txt {
            id: drPct
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            text: dr.node?.audio?.muted ? "—" : Math.round((dr.node?.audio?.volume ?? 0) * 100) + "%"
            mono: true
            font.pixelSize: 12
            color: Theme.text3
        }
    }
}
