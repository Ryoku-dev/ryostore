pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Bluetooth
import inir.services
import inir.modules.common
import inir.modules.nihil.style

// The widget's four switches as the Control page's round keys, solid in the light while on: two by two in a square, in a
// row when wide. A key wears its word under it while the key keeps a good size with it.
NihilWidgetFace {
    id: root

    readonly property var keys: root.widget.toggleIds ?? ["wifi", "bt", "dnd", "night"]
    readonly property int columns: Math.max(1, root.contentWidth >= root.contentHeight * 1.6 ? root.keys.length : Math.ceil(Math.sqrt(root.keys.length)))
    readonly property int rows: Math.max(1, Math.ceil(root.keys.length / root.columns))
    readonly property real gap: root.dp(10)
    readonly property real wordRoom: root.dp(20)
    readonly property real cellWidth: (root.contentWidth - root.gap * (root.columns - 1)) / root.columns
    readonly property real cellHeight: (root.contentHeight - root.gap * (root.rows - 1)) / root.rows
    readonly property bool worded: Math.min(root.cellWidth, root.cellHeight - root.wordRoom) >= root.dp(40)
    readonly property real disc: Math.max(1, Math.floor(Math.min(root.cellWidth, root.cellHeight - (root.worded ? root.wordRoom : 0), root.dp(root.large ? 96 : 68))))

    // A PC on a cable with no Wi-Fi adapter shows its cable; a tap opens the network settings.
    readonly property bool cable: Network.ethernet && !Network.wifiDevice
    readonly property bool muted: Audio.sink?.audio?.muted ?? false

    function describe(id: string): var {
        switch (id) {
        case "wifi": return { glyph: root.cable ? "lan" : Network.wifiEnabled ? "wifi" : "wifi_off",
            word: root.cable ? Translation.tr("Ethernet") : Translation.tr("Wi-Fi"),
            on: root.cable || Network.wifiEnabled, usable: root.cable || Network.wifiDevice }
        case "bt": return { glyph: BluetoothStatus.enabled ? "bluetooth" : "bluetooth_disabled", word: Translation.tr("Bluetooth"),
            on: BluetoothStatus.enabled, usable: BluetoothStatus.available }
        case "dnd": return { glyph: Notifications.manualDndActive ? "notifications_paused" : "notifications",
            word: Translation.tr("Focus"), on: Notifications.manualDndActive, usable: true }
        case "night": return { glyph: "bedtime", word: Translation.tr("Night"), on: Hyprsunset.active, usable: true }
        case "dark": return { glyph: "contrast", word: Translation.tr("Dark"), on: NihilStyle.dark, usable: true }
        case "awake": return { glyph: "bolt", word: Translation.tr("Awake"), on: Idle.inhibit, usable: true }
        case "mute": return { glyph: root.muted ? "volume_off" : "volume_up", word: Translation.tr("Sound"),
            on: !root.muted, usable: Audio.sink !== null }
        case "mic": return { glyph: Audio.micMuted ? "mic_off" : "mic", word: Translation.tr("Microphone"),
            on: Audio.source !== null && !Audio.micMuted, usable: Audio.source !== null }
        case "vpn": return { glyph: Vpn.connected ? "shield_check" : "shield", word: Vpn.connected || Vpn.moving || Vpn.failed.length > 0 ? Vpn.summary : Translation.tr("VPN"),
            on: Vpn.connected, usable: true }
        case "gamemode": return { glyph: "sports_esports", word: Translation.tr("Game mode"), on: GameMode.active, usable: true }
        }
        return { glyph: "", word: "", on: false, usable: false }
    }
    function press(id: string): void {
        switch (id) {
        case "wifi": if (root.cable) AppLauncher.launchNetworkSettings(true); else Network.toggleWifi(); break
        case "bt": if (Bluetooth.defaultAdapter) Bluetooth.defaultAdapter.enabled = !Bluetooth.defaultAdapter.enabled; break
        case "dnd": Notifications.toggleSilent(); break
        case "night": Hyprsunset.toggle(); break
        case "dark": MaterialThemeLoader.setDarkMode(!NihilStyle.dark); break
        case "awake": Idle.toggleInhibit(); break
        case "mute": Audio.toggleMute(); break
        case "mic": Audio.toggleMicMute(); break
        case "vpn": Vpn.openList(); break
        case "gamemode": GameMode.toggle(); break
        }
    }

    Grid {
        anchors.centerIn: parent
        columns: root.columns
        columnSpacing: root.gap
        rowSpacing: root.gap

        Repeater {
            model: root.keys

            delegate: MouseArea {
                id: key

                required property string modelData
                readonly property var info: root.describe(key.modelData)

                width: Math.floor(root.cellWidth)
                height: Math.floor(root.cellHeight)
                enabled: key.info.usable
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                opacity: key.info.usable ? 1 : 0.4
                Accessible.role: Accessible.CheckBox
                Accessible.name: key.info.word
                Accessible.checked: key.info.on
                onClicked: root.press(key.modelData)

                Rectangle {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: Math.round((parent.height - height - (root.worded ? root.wordRoom : 0)) / 2)
                    width: root.disc
                    height: width
                    radius: width / 2
                    // Bare on the wallpaper a key is a veil of the words' colour; on the glass, the glass's own fill.
                    color: key.info.on ? root.accent
                        : root.clear ? Qt.alpha(root.foreground, key.containsMouse ? 0.24 : 0.16)
                        : key.containsMouse ? root.fillHover : root.fill
                    scale: key.pressed ? 0.94 : 1
                    Behavior on color { ColorAnimation { duration: NihilStyle.durationShort } }
                    Behavior on scale { NumberAnimation { duration: NihilStyle.durationShort } }
                    NIcon {
                        anchors.centerIn: parent
                        text: key.info.glyph
                        size: Math.round(root.disc * 0.4)
                        color: key.info.on ? root.accentForeground : root.foreground
                    }
                }
                NText {
                    visible: root.worded
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: root.dp(2)
                    width: Math.min(implicitWidth, parent.width)
                    elide: Text.ElideRight
                    text: key.info.word
                    font.pixelSize: root.dp(12)
                    color: key.info.on ? root.foreground : root.foregroundSecondary
                }
            }
        }
    }
}
