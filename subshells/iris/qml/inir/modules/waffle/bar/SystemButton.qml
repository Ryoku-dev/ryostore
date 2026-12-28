import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Pipewire
import inir.services
import inir.modules.waffle.looks
import inir.modules.waffle.state

RowLayout {
    id: root

    readonly property bool sharing: (Pipewire.links?.values ?? []).some(link => {
        const ends = [link?.source?.name ?? "", link?.target?.name ?? ""]
        return ends.includes("niri") || ends.includes("umbriel")
    })
    readonly property bool micInUse: Privacy.micActive || (Audio?.micBeingAccessed ?? false)

    Layout.fillHeight: true
    spacing: 0

    BarButton {
        visible: RecorderStatus.isRecording
        tip: Translation.tr("Screen recording: Active")
        onClicked: GlobalActions.runById("screen-record", "")
        LIcon {
            anchors.centerIn: parent
            name: "record"
            filled: true
            color: Lattice.critical
            Pulse { tone: Lattice.critical; running: RecorderStatus.isRecording }
        }
    }

    BarButton {
        visible: root.micInUse
        tip: Translation.tr("Microphone: %1").arg(Audio.micMuted ? Translation.tr("Muted") : Translation.tr("In use"))
        onClicked: Audio.toggleMicMute()
        LIcon {
            anchors.centerIn: parent
            name: Audio.micMuted ? "mic-off" : "mic-on"
            Pulse { tone: Lattice.accent; running: root.micInUse && !Audio.micMuted }
        }
    }

    BarButton {
        visible: root.sharing
        tip: Translation.tr("Screen sharing: Active")
        onClicked: WaffleState.actionCenterOpen = !WaffleState.actionCenterOpen
        LIcon {
            anchors.centerIn: parent
            name: "eye"
            filled: true
            color: Lattice.accentText
        }
    }

    BarButton {
        id: cluster
        checked: WaffleState.actionCenterOpen
        contentWidth: marks.implicitWidth
        onClicked: WaffleState.actionCenterOpen = !WaffleState.actionCenterOpen

        Row {
            id: marks
            anchors.centerIn: parent
            spacing: Lattice.space3

            Mark {
                visible: KeyboardIndicators.capsLockVisible
                tipText: Translation.tr("Caps Lock: On")
                LIcon { name: KeyboardIndicators.capsFluentIcon }
            }
            Mark {
                visible: KeyboardIndicators.numLockVisible
                tipText: Translation.tr("Num Lock: On")
                LIcon { name: KeyboardIndicators.numFluentIcon }
            }
            Mark {
                visible: KeyboardIndicators.layoutVisible
                tipText: Translation.tr("Keyboard layout: %1").arg(KeyboardIndicators.currentLayoutName || KeyboardIndicators.currentLayoutCodeInline)
                LText {
                    height: Lattice.iconSize
                    text: KeyboardIndicators.currentLayoutCodeInline
                    kind: "caption"
                    strong: true
                }
            }
            Mark {
                tipText: Translation.tr("%1\nInternet access").arg(Network.ethernet ? Translation.tr("Network") : Network.networkName)
                LIcon { name: LIcons.network; filled: true }
            }
            Mark {
                tipText: Translation.tr("Speakers (%1): %2")
                    .arg(Audio.sink?.nickname || Audio.sink?.description || Translation.tr("Unknown"))
                    .arg(Audio.sink?.audio.muted ? Translation.tr("Muted") : `${Math.round(Audio.sink?.audio.volume * 100) || 0}%`)
                LIcon { name: LIcons.volume }
                WheelHandler {
                    acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                    onWheel: event => event.angleDelta.y > 0 ? Audio.incrementVolume() : Audio.decrementVolume()
                }
            }
            Mark {
                visible: Battery?.available ?? false
                tipText: Translation.tr("Battery: %1%2")
                    .arg(`${Math.round(Battery.percentage * 100) || 0}%`)
                    .arg(Battery.isPluggedIn ? (" " + Translation.tr("(Plugged in)")) : "")
                Row {
                    spacing: Lattice.space1
                    LIcon { name: LIcons.battery }
                    LText {
                        height: Lattice.iconSize
                        text: `${Math.round((Battery?.percentage ?? 0) * 100)}%`
                        kind: "caption"
                        tabular: true
                    }
                }
            }
        }
    }

    component Mark: Item {
        id: mark

        property string tipText: ""
        readonly property bool hovered: hover.hovered

        anchors.verticalCenter: parent?.verticalCenter
        implicitWidth: childrenRect.width
        implicitHeight: Lattice.iconSize

        HoverHandler { id: hover }
        BarToolTip {
            text: mark.tipText
            when: !cluster.held
        }
    }

    component Pulse: Rectangle {
        id: pulse

        property color tone
        property bool running: false

        anchors.top: parent.top
        anchors.right: parent.right
        anchors.margins: -Lattice.space1
        width: Lattice.s(5)
        height: width
        radius: width / 2
        color: pulse.tone
        border.width: 1
        border.color: Lattice.canvas

        SequentialAnimation on opacity {
            running: pulse.running && pulse.visible && Lattice.motion
            loops: Animation.Infinite
            onStopped: pulse.opacity = 1
            NumberAnimation { to: 0.45; duration: 1200; easing.type: Easing.InOutSine }
            NumberAnimation { to: 1; duration: 1200; easing.type: Easing.InOutSine }
        }
    }
}
