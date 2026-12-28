pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import inir
import inir.services
import inir.modules.common
import inir.modules.iris.components
import inir.modules.iris.settings
import inir.modules.iris.style
import inir.modules.iris.prism.core
import inir.modules.iris.prism.model
import inir.modules.iris.prism.controls
import inir.modules.iris.preview

// What a page shows live before its groups: Sound's mixer, the charge, a scene, a switch of the moment. PrismModel.leads
// says what each page leads with.
Column {
    id: root
    property bool ready: false
    readonly property bool reading: root.visible || !root.ready
    Component.onCompleted: root.ready = true
    property string page: ""
    readonly property var lead: PrismModel.leads[root.page] ?? ({})
    readonly property string live: String(root.lead.live ?? "")
    // The switches of the moment (Game mode): no setting of theirs, so no group holds them.
    readonly property var switches: Array.from(root.lead.tiles ?? []).filter(([path]) => path.startsWith("live:"))
        .map(([path]) => IrisOptions.dailySwitches.find(entry => entry.id === path.slice(5))).filter(entry => entry !== undefined)
    spacing: PrismTheme.dp(18)

    Loader {
        width: root.width
        // A machine with no battery shows no charge.
        active: root.live.length > 0 && (root.live !== "battery" || Battery.available)
        visible: active
        sourceComponent: ({ sound: soundLive, battery: batteryLive })[root.live] ?? null
    }

    IrisGroupPreview {
        readonly property bool staged: String(root.lead.scene ?? "").length > 0
        visible: staged
        width: Math.min(root.width, PrismTheme.dp(560))
        height: Math.round(width / 2.4)
        radius: PrismTheme.rowRadius
        section: String(root.lead.scene ?? "")
        holdsStill: true
        framed: false
        captionOutside: true
        playing: staged && root.visible
    }
    // The switch of the moment stands as any group's own does: named in the margin, said beside, flipped at the end.
    Repeater {
        model: root.switches
        delegate: FolioBlock {
            id: line
            required property var modelData
            required property int index
            readonly property bool on: {
                const _ = PrismModel.revision
                return Boolean(line.modelData.state())
            }
            width: root.width
            first: line.index === 0
            title: Translation.tr(line.modelData.label)
            Item {
                width: parent.width
                height: Math.max(PrismTheme.dp(24), about.implicitHeight)
                PrismText {
                    id: about
                    width: parent.width - flip.width - PrismTheme.dp(20)
                    text: Translation.tr(String(line.modelData.description ?? ""))
                    color: PrismTheme.ink2
                    font.pixelSize: PrismTheme.row
                    wrapMode: Text.WordWrap
                    maximumLineCount: 3
                }
                PrismSwitch {
                    id: flip
                    anchors.right: parent.right
                    Accessible.name: line.title
                    checked: line.on
                    onToggled: value => line.modelData.set(value)
                }
            }
        }
    }

    // A name and its level on one line, as any row of the page.
    component Level: Item {
        id: level
        property string text: ""
        property real value: 0
        property string glyph: ""
        property bool muted: false
        signal moved(real value)
        signal muteAsked()
        width: parent?.width ?? 0
        height: PrismTheme.dp(44)
        PrismRound {
            id: mute
            visible: level.glyph.length > 0
            x: -PrismTheme.dp(8)
            anchors.verticalCenter: parent.verticalCenter
            ghost: !level.muted
            lit: level.muted
            glyph: level.glyph
            Accessible.name: Translation.tr("Mute")
            onClicked: level.muteAsked()
        }
        PrismText {
            id: called
            visible: level.text.length > 0
            width: Math.round(parent.width * 0.32)
            anchors.verticalCenter: parent.verticalCenter
            text: level.text
            font.pixelSize: PrismTheme.row
            font.weight: Font.Medium
        }
        PrismSlider {
            id: slide
            x: called.visible ? called.width + PrismTheme.dp(16) : mute.visible ? mute.width : 0
            width: parent.width - x
            anchors.verticalCenter: parent.verticalCenter
            from: 0
            to: 100
            value: Math.round(level.value * 100)
            label: Math.round(slide.live) + "%"
            Accessible.name: level.text.length > 0 ? level.text : Translation.tr("Volume")
            onMoved: value => level.moved(value / 100)
            onCommitted: value => level.moved(value / 100)
        }
    }

    // ── Sound: the mixer. Where it plays and how loud, the microphone, and every app playing now.
    component DeviceBlock: FolioBlock {
        id: device
        property bool isSink: true
        readonly property var node: device.isSink ? Audio.sink : Audio.source
        readonly property var devices: device.isSink ? Audio.outputDevices : Audio.inputDevices
        readonly property bool muted: device.isSink ? Boolean(Audio.sink?.audio?.muted) : Audio.micMuted
        title: Translation.tr(device.isSink ? "Output" : "Input")
        PrismText {
            width: parent.width
            text: device.node ? Audio.friendlyDeviceName(device.node)
                : Translation.tr(device.isSink ? "No speakers or headphones found." : "No microphone found.")
            color: device.node ? PrismTheme.ink : PrismTheme.ink2
            font.pixelSize: device.node ? PrismTheme.head : PrismTheme.row
            font.weight: device.node ? Font.Bold : Font.Normal
            wrapMode: Text.WordWrap
            maximumLineCount: 2
            visible: device.devices.length < 2
        }
        // Where it can play, the one in use underlined: one press moves the sound there.
        PrismChips {
            visible: device.devices.length > 1
            width: parent.width
            bare: true
            choices: device.devices.map((node, index) => ({ value: index, label: Audio.friendlyDeviceName(node) }))
            current: device.devices.indexOf(device.isSink ? Audio.defaultSink : Audio.source)
            onPicked: index => device.isSink ? Audio.setDefaultSink(device.devices[index]) : Audio.setDefaultSource(device.devices[index])
        }
        Level {
            visible: Boolean(device.node)
            glyph: device.isSink ? (device.muted ? "volume_off" : "volume_up") : (device.muted ? "mic_off" : "mic")
            muted: device.muted
            value: device.isSink ? Audio.value : Audio.micVolume
            onMuteAsked: device.isSink ? Audio.toggleMute() : Audio.toggleMicMute()
            onMoved: value => {
                if (device.isSink) { Audio.lastUserChange = Date.now(); if (Audio.sink?.audio) Audio.sink.audio.volume = value }
                else Audio.setSourceVolume(value)
            }
        }
    }
    Component {
        id: soundLive
        Column {
            id: mixer
            DeviceBlock { first: true; isSink: true; width: mixer.width }
            DeviceBlock { isSink: false; width: mixer.width }
            FolioBlock {
                visible: Audio.outputAppNodes.length > 0
                width: mixer.width
                title: Translation.tr("Apps playing")
                Repeater {
                    model: Audio.outputAppNodes
                    delegate: Level {
                        id: app
                        required property var modelData
                        height: PrismTheme.dp(32)
                        text: Audio.appNodeDisplayName(app.modelData)
                        value: Number(app.modelData?.audio?.volume ?? 0)
                        onMoved: value => { if (app.modelData?.audio) app.modelData.audio.volume = value }
                    }
                }
            }
        }
    }

    // ── Battery: the charge itself, large, its state, and the bar it fills (the charge limit marked on it).
    Component {
        id: batteryLive
        Item {
            id: charge
            readonly property real share: Math.max(0, Math.min(1, Battery.percentage))
            implicitHeight: bar.y + bar.height + PrismTheme.dp(8)
            PrismText {
                id: big
                text: Math.round(charge.share * 100) + "%"
                figures: true
                font.pixelSize: PrismTheme.dp(56)
                font.weight: Font.Bold
                font.letterSpacing: -PrismTheme.dp(56) * 0.03
            }
            PrismText {
                anchors.left: big.right
                anchors.leftMargin: PrismTheme.dp(14)
                anchors.baseline: big.baseline
                width: charge.width - x
                text: Battery.isCharging ? Translation.tr("Charging") : Battery.onBattery ? Translation.tr("On battery") : Translation.tr("Plugged in")
                color: PrismTheme.ink2
                font.pixelSize: PrismTheme.head
                font.weight: Font.DemiBold
            }
            // The page's own rail, its filled part the charge.
            Rectangle {
                id: bar
                y: big.height + PrismTheme.dp(10)
                width: charge.width
                height: PrismTheme.dp(4)
                radius: height / 2
                color: PrismTheme.track
                Rectangle {
                    width: Math.max(parent.height, parent.width * charge.share)
                    height: parent.height
                    radius: height / 2
                    color: Battery.isLowAndNotCharging ? PrismTheme.tint("red") : PrismTheme.ink
                }
                // Where charging stops when the limit is on.
                Rectangle {
                    visible: Battery.chargeLimitEnabled
                    x: Math.round(parent.width * Battery.chargeLimitThreshold / 100) - 1
                    y: -PrismTheme.dp(4)
                    width: PrismTheme.dp(2)
                    height: parent.height + PrismTheme.dp(8)
                    radius: 1
                    color: PrismTheme.ink
                }
            }
        }
    }
}
