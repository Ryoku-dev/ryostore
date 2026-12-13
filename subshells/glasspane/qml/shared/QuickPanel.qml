pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import shell.services as R

Rectangle {
    id: root
    required property var colors
    required property var prefs
    property string output: ""
    signal closeRequested()
    signal settingsRequested()
    radius: 9; color: colors.panel; border.color: colors.border
    implicitWidth: 360; implicitHeight: body.implicitHeight+36
    readonly property var audio: R.Audio.sink ? R.Audio.sink.audio : null
    MouseArea { anchors.fill: parent }
    component ToggleTile: Item {
        id: btn
        property string glyph: ""
        property string title: ""
        property bool on: false
        signal clicked()
        Layout.fillWidth: true
        Layout.preferredHeight: 73
        Column {
            anchors.fill: parent; spacing: 6
            Button {
                id: action
                width: parent.width; height: 47; hoverEnabled: true; enabled: btn.enabled
                Accessible.name: btn.title
                background: Rectangle { radius: 5; color: btn.on && btn.enabled ? root.colors.accent : action.hovered ? root.colors.hover : root.colors.field; border.color: btn.on && btn.enabled ? "transparent" : root.colors.border; opacity: btn.enabled ? 1 : 0.5 }
                contentItem: Item { Glyph { anchors.centerIn: parent; text: btn.glyph; color: btn.on && btn.enabled ? root.colors.accentText : root.colors.ink; font.pixelSize: 22 } }
                onClicked: btn.clicked()
            }
            Text { width: parent.width; text: btn.title; horizontalAlignment: Text.AlignHCenter; elide: Text.ElideRight; color: btn.enabled ? root.colors.ink : root.colors.muted; font.pixelSize: 11; font.family: root.colors.font }
        }
    }
    ColumnLayout {
        id: body
        anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top; anchors.margins: 18
        spacing: 15
        GridLayout {
            Layout.fillWidth: true; columns: 3; columnSpacing: 9; rowSpacing: 9
            ToggleTile { glyph: "wifi"; title: "Wi-Fi"; on: R.Network.wifiRadio; enabled: R.Network.wifiPresent; onClicked: R.Network.setWifiEnabled(!on) }
            ToggleTile { glyph: "bluetooth"; title: "Bluetooth"; on: R.BluetoothPower.enabled; enabled: R.BluetoothPower.available; onClicked: R.BluetoothPower.toggle() }
            ToggleTile { glyph: "nightlight"; title: "Night light"; on: R.Nightlight.on; onClicked: R.Nightlight.toggle() }
            ToggleTile { glyph: "do_not_disturb_on"; title: "Do not disturb"; on: R.Flags.dnd; onClicked: R.Flags.dnd=!on }
            ToggleTile { glyph: "notifications_paused"; title: "Keep awake"; on: R.Flags.keepAwake; onClicked: R.Flags.keepAwake=!on }
            ToggleTile { glyph: root.colors.dark ? "dark_mode" : "light_mode"; title: "Dark mode"; on: root.colors.dark; onClicked: root.prefs.set("appearance",root.colors.dark ? "light" : "dark") }
        }
        RowLayout {
            Layout.fillWidth: true
            Tile { colors: root.colors; glyph: root.audio?.muted ? "volume_off" : "volume_up"; enabled: !!root.audio; hint: "Mute"; onClicked: if(root.audio) root.audio.muted=!root.audio.muted }
            FluentSlider { colors: root.colors; Layout.fillWidth: true; from: 0; to: 1.5; value: Math.min(1.5,root.audio?.volume || 0); enabled: !!root.audio; onMoved: if(root.audio) root.audio.volume=value }
            Text { text: Math.round((root.audio?.volume || 0)*100)+"%"; color: root.colors.ink; font.pixelSize: 11 }
        }
        RowLayout {
            Layout.fillWidth: true; visible: R.Devices.backlightAvailable
            Glyph { text: "brightness_6"; color: root.colors.ink; font.pixelSize: 23 }
            FluentSlider { colors: root.colors; Layout.fillWidth: true; from: 1; to: 100; value: Math.max(1,R.Devices.backlightPct); onMoved: R.Devices.setBacklight(value) }
        }
        Rectangle { Layout.fillWidth: true; height: 1; color: root.colors.border }
        RowLayout {
            Layout.fillWidth: true
            Text { Layout.fillWidth: true; text: R.Battery.present ? R.Battery.pct+"% battery" : R.Network.activeSsid || ((R.Network.kind==="wired" || R.Network.kind==="ethernet") ? "Ethernet" : "Network"); color: root.colors.muted; font.pixelSize: 12 }
            Tile { colors: root.colors; glyph: "settings"; hint: "Glasspane Settings"; onClicked: root.settingsRequested() }
            Tile { colors: root.colors; glyph: "arrow_forward"; hint: "Ryoku quick settings"; onClicked: { root.closeRequested(); R.ShellState.requestSurface("sidebar-left",root.output) } }
        }
    }
}
