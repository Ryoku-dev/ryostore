pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import inir
import inir.services
import inir.modules.common
import inir.modules.common.models.quickToggles
import inir.modules.common.functions
import inir.modules.waffle.looks
import inir.modules.waffle.actionCenter
import inir.modules.waffle.actionCenter.volumeControl

ColumnLayout {
    id: root
    property var screen: root.QsWindow.window?.screen
    property var brightnessMonitor: Brightness.getMonitorForScreen(screen)
    Timer {
        interval: 3000
        repeat: true
        triggeredOnStart: true
        running: root.visible && root.brightnessMonitor !== null
        onTriggered: root.brightnessMonitor?.refresh()
    }
    spacing: Lattice.space4

    RowLayout {
        // a screen with no brightness control gets no bar that moves nothing
        visible: root.brightnessMonitor !== null
        spacing: Looks.dp(8)

        FillSlider {
            id: brightnessSlider
            iconName: "weather-sunny"
            iconRotation: brightnessSlider.value * 90
            label: Translation.tr("Brightness")
            enabled: Boolean(root.brightnessMonitor?.ready) && Number.isFinite(root.brightnessMonitor?.brightness)
            property real modelValue: root.brightnessMonitor?.brightness ?? 0

            Binding {
                restoreMode: Binding.RestoreNone
                target: brightnessSlider
                property: "value"
                value: brightnessSlider.modelValue
                when: !brightnessSlider.pressed && !brightnessSlider._userInteracting
            }
            onMoved: value => root.brightnessMonitor?.setBrightness(value)
        }

        NightLightToggle { id: nightLight }
        RoundButton {
            iconName: "weather-moon"
            checked: nightLight.toggled
            tip: Translation.tr("Night Light")
            onClicked: nightLight.mainAction()
        }
    }

    RowLayout {
        spacing: Looks.dp(8)

        FillSlider {
            id: volumeSlider
            iconName: WIcons.volumeIcon ?? "speaker"
            iconTip: volumeSlider.muted ? Translation.tr("Unmute") : Translation.tr("Mute")
            label: Translation.tr("Volume")
            muted: Audio.sink?.audio?.muted ?? false
            enabled: Audio.sink?.audio !== null && Audio.sink?.audio !== undefined
            onIconClicked: Audio.toggleMute()
            to: Math.min(Audio.hardMaxValue, (Config.options?.audio?.protection?.maxAllowed ?? 100) / 100)
            property real modelValue: Audio.sink?.audio?.volume ?? 0

            Binding {
                restoreMode: Binding.RestoreNone
                target: volumeSlider
                property: "value"
                value: volumeSlider.modelValue
                when: !volumeSlider.pressed && !volumeSlider._userInteracting
            }
            onMoved: value => Audio.setSinkVolume(value)
        }

        RoundButton {
            Component {
                id: volumeControlComp
                VolumeControl {}
            }
            iconName: "chevron-right"
            tip: Translation.tr("Volume mixer")
            onClicked: if (ActionCenterContext.stackView) ActionCenterContext.stackView.push(volumeControlComp)
        }
    }

    component FillSlider: ColumnLayout {
        id: fill
        property string iconName
        property real iconRotation: 0
        property string iconTip: ""
        property string label
        property bool muted: false
        property alias value: slider.value
        property alias to: slider.to
        readonly property bool pressed: slider.pressed
        readonly property bool _userInteracting: slider._userInteracting
        signal iconClicked()
        signal moved(real value)

        Layout.fillWidth: true
        spacing: Lattice.space1

        RowLayout {
            Layout.fillWidth: true
            spacing: Lattice.space3

            LButton {
                visible: fill.iconTip.length > 0
                kind: "subtle"
                icon: fill.iconName
                tip: fill.iconTip
                onClicked: fill.iconClicked()
            }
            LIcon {
                visible: fill.iconTip.length === 0
                name: fill.iconName
                size: Lattice.s(20)
                color: Lattice.textSecondary
                rotation: fill.iconRotation
            }
            WSlider {
                id: slider
                Layout.fillWidth: true
                trackWidth: Lattice.s(4)
                scrollable: true
                stepSize: 0.01
                Accessible.name: fill.label
                tooltipContent: Math.round(value * 100) + "%"
                onMoved: fill.moved(value)
            }
        }
    }

    component RoundButton: WButton {
        id: round
        property string iconName
        property string tip
        implicitWidth: Lattice.s(36)
        implicitHeight: Lattice.s(36)
        padding: 0
        radius: Lattice.radiusControl
        colBackground: "transparent"
        Accessible.name: tip
        colBackgroundHover: Qt.alpha(Looks.colors.fg, Looks.dark ? 0.12 : 0.1)
        colBackgroundActive: Qt.alpha(Looks.colors.fg, Looks.dark ? 0.16 : 0.14)
        contentItem: Item {
            FluentIcon {
                anchors.centerIn: parent
                icon: round.iconName
                implicitSize: Looks.dp(18)
                filled: round.checked
                color: round.checked ? Looks.colors.accentFg : Looks.colors.fg
            }
        }
        WToolTip { text: round.tip }
    }
}
