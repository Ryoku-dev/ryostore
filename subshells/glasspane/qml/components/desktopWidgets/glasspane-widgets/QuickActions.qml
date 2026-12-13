pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import shell.services as R
import "../../../shared" as S

ColumnLayout {
    id: root
    required property var colors
    property bool compact: false
    property string output: ""
    readonly property var audio: R.Audio.sink?.audio || null
    spacing: 8
    component Toggle: Button {
        id: tile
        property string glyph: ""
        property string title: ""
        property bool checkedState: false
        Layout.fillWidth: true
        Layout.preferredHeight: 54
        padding: 0
        hoverEnabled: true
        Accessible.name: title
        opacity: enabled ? 1 : 0.45
        background: Rectangle {
            radius: 6
            color: tile.checkedState && tile.enabled ? root.colors.accent : tile.hovered ? root.colors.hover : root.colors.field
            border.color: tile.checkedState && tile.enabled ? "transparent" : root.colors.border
        }
        contentItem: Item {
            Column {
                anchors.centerIn: parent; spacing: 3
                S.Glyph { anchors.horizontalCenter: parent.horizontalCenter; text: tile.glyph; font.pixelSize: 20; color: tile.checkedState && tile.enabled ? root.colors.accentText : root.colors.ink }
                Text { anchors.horizontalCenter: parent.horizontalCenter; text: tile.title; font.pixelSize: 10; color: tile.checkedState && tile.enabled ? root.colors.accentText : root.colors.ink }
            }
        }
    }
    RowLayout {
        Layout.fillWidth: true
        Text { text: "Quick actions"; color: root.colors.muted; font.pixelSize: 12; font.weight: Font.Medium }
        Item { Layout.fillWidth: true }
        S.Tile {
            colors: root.colors; glyph: "settings"; hint: "Ryoku Settings"; implicitWidth: 28; implicitHeight: 24
            onClicked: Quickshell.execDetached(["ryoku-shell","hub","open"])
        }
    }
    GridLayout {
        Layout.fillWidth: true; columns: 3; columnSpacing: 6; rowSpacing: 6
        Toggle { glyph: "wifi"; title: "Wi-Fi"; checkedState: R.Network.wifiRadio; enabled: R.Network.wifiPresent; onClicked: R.Network.setWifiEnabled(!checkedState) }
        Toggle { glyph: "bluetooth"; title: "Bluetooth"; checkedState: R.BluetoothPower.enabled; enabled: R.BluetoothPower.available; onClicked: R.BluetoothPower.toggle() }
        Toggle { glyph: "nightlight"; title: "Night light"; checkedState: R.Nightlight.on; onClicked: R.Nightlight.toggle() }
        Toggle { glyph: "do_not_disturb_on"; title: "Quiet"; checkedState: R.Flags.dnd; onClicked: R.Flags.dnd=!checkedState }
        Toggle { glyph: "coffee"; title: "Awake"; checkedState: R.Flags.keepAwake; onClicked: R.Flags.keepAwake=!checkedState }
        Toggle { glyph: root.audio?.muted ? "volume_off" : "volume_up"; title: "Mute"; checkedState: root.audio?.muted || false; enabled: !!root.audio; onClicked: if(root.audio) root.audio.muted=!root.audio.muted }
    }
    RowLayout {
        Layout.fillWidth: true
        S.SystemIcon { name: root.audio?.muted ? "muted" : "volume"; dark: root.colors.dark; Layout.preferredWidth: 16; Layout.preferredHeight: 16 }
        S.FluentSlider { colors: root.colors; Layout.fillWidth: true; from: 0; to: 1.5; value: Math.min(to,root.audio?.volume || 0); enabled: !!root.audio; onMoved: if(root.audio) root.audio.volume=value }
        Text { text: Math.round((root.audio?.volume || 0)*100)+"%"; color: root.colors.muted; font.pixelSize: 11 }
    }
    RowLayout {
        Layout.fillWidth: true; visible: R.Devices.backlightAvailable
        S.Glyph { text: "brightness_6"; font.pixelSize: 18; color: root.colors.ink }
        S.FluentSlider { colors: root.colors; Layout.fillWidth: true; from: 1; to: 100; value: Math.max(1,R.Devices.backlightPct); onMoved: R.Devices.setBacklight(value) }
    }
}
