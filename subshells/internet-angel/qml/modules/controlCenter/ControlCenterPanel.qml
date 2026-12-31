/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import "../../theme"
import "../../primitives"
import "../../services"

// Windose 20 Control Panel with Quick Controls, Wi-Fi Menu, and Bluetooth Menu
PanelWindow {
    id: panel

    property var targetScreen: null
    property bool openRequested: true
    property string activeTab: "quick" // "quick" | "wifi" | "bluetooth"
    property string pendingSsid: ""

    signal closeRequested()
    signal exitFinished()

    onOpenRequestedChanged: {
        if (!openRequested) exitFinished();
    }

    onActiveTabChanged: {
        if (activeTab === "wifi") NetworkService.refresh();
        else if (activeTab === "bluetooth") BluetoothService.refresh();
    }

    Component.onCompleted: {
        NetworkService.refresh();
        BluetoothService.refresh();
    }

    screen: targetScreen || (Quickshell.screens.length > 0 ? Quickshell.screens[0] : null)
    anchors { left: true; right: true; top: true; bottom: true }
    exclusionMode: ExclusionMode.Normal
    color: "transparent"

    WlrLayershell.namespace: "internet-angel-control"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: panel.pendingSsid.length > 0 ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.OnDemand

    MouseArea {
        anchors.fill: parent
        onClicked: panel.closeRequested()
    }

    WindoseWindow {
        id: win
        title: panel.activeTab === "wifi" ? "Control Panel — Wi-Fi"
            : (panel.activeTab === "bluetooth" ? "Control Panel — Bluetooth" : "Control Panel")
        statusText: panel.activeTab === "wifi"
            ? (NetworkService.statusMessage || (NetworkService.activeSsid ? ("Connected: " + NetworkService.activeSsid) : "Windose 20.0"))
            : (panel.activeTab === "bluetooth"
                ? (BluetoothService.statusMessage || (BluetoothService.connectedName ? ("Connected: " + BluetoothService.connectedName) : "Windose 20.0"))
                : "Windose 20.0")
        showMinimize: false
        showMaximize: false
        // a key way out; the password field takes its own Escape first
        focus: true
        Keys.onEscapePressed: panel.closeRequested()
        width: 404
        height: Math.min(560, panel.height - 6)
        x: Math.max(4, panel.width - width - 4)
        y: Settings.barEdge === "top"
            ? 2
            : (panel.height - height - 2)
        onCloseClicked: panel.closeRequested()

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 10
            spacing: 8

            // Top Windose Section Tabs: Quick | Wi-Fi | Bluetooth
            RowLayout {
                Layout.fillWidth: true
                spacing: 4

                WindoseButton {
                    Layout.fillWidth: true
                    compact: true
                    text: "Quick"
                    fontSize: Typography.xs
                    active: panel.activeTab === "quick"
                    bold: panel.activeTab === "quick"
                    onClicked: { panel.pendingSsid = ""; panel.activeTab = "quick"; }
                }
                WindoseButton {
                    Layout.fillWidth: true
                    compact: true
                    text: NetworkService.wifiEnabled ? "Wi-Fi" : "Wi-Fi (Off)"
                    fontSize: Typography.xs
                    active: panel.activeTab === "wifi"
                    bold: panel.activeTab === "wifi"
                    onClicked: panel.activeTab = "wifi"
                }
                WindoseButton {
                    Layout.fillWidth: true
                    compact: true
                    text: BluetoothService.powered ? "Bluetooth" : "BT (Off)"
                    fontSize: Typography.xs
                    active: panel.activeTab === "bluetooth"
                    bold: panel.activeTab === "bluetooth"
                    onClicked: { panel.pendingSsid = ""; panel.activeTab = "bluetooth"; }
                }
            }

            PixelDivider { vertical: false; Layout.fillWidth: true }

            // ===================== TAB 1: QUICK CONTROLS =====================
            ColumnLayout {
                visible: panel.activeTab === "quick"
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 8

                // Atmosphere Mode Picker
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 4
                    Text {
                        text: "ATMOSPHERE THEME"
                        color: WindosePalette.inkMuted
                        font.family: Typography.pixelBold
                        font.pixelSize: Typography.xs
                        font.bold: true
                        renderType: Text.NativeRendering
                    }
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 4
                        Repeater {
                            model: [
                                { id: "classic", label: "Pastel" },
                                { id: "evening", label: "Evening" },
                                { id: "night", label: "Night" },
                                { id: "darkness", label: "Dark" },
                                { id: "wall", label: "Wall" }
                            ]
                            delegate: WindoseButton {
                                required property var modelData
                                Layout.fillWidth: true
                                compact: true
                                text: modelData.label
                                fontSize: Typography.xs
                                active: modelData.id === "wall"
                                    ? Settings.followWallpaper
                                    : (!Settings.followWallpaper && Settings.colorMode === modelData.id)
                                bold: active
                                onClicked: {
                                    if (modelData.id === "wall") {
                                        Settings.followWallpaper = true;
                                    } else {
                                        Settings.followWallpaper = false;
                                        Settings.colorMode = modelData.id;
                                    }
                                }
                            }
                        }
                    }
                }

                // Quick Connectivity & System Toggles Grid
                GridLayout {
                    Layout.fillWidth: true
                    columns: 2
                    columnSpacing: 6
                    rowSpacing: 6

                    WindoseButton {
                        Layout.fillWidth: true
                        compact: true
                        text: NetworkService.wifiEnabled
                            ? ("Wi-Fi: " + (NetworkService.activeSsid || "On"))
                            : "Wi-Fi: OFF"
                        fontSize: Typography.xs
                        active: NetworkService.wifiEnabled && NetworkService.activeSsid.length > 0
                        onClicked: panel.activeTab = "wifi"
                        onRightClicked: NetworkService.toggleWifi()
                    }
                    WindoseButton {
                        Layout.fillWidth: true
                        compact: true
                        text: BluetoothService.powered
                            ? ("BT: " + (BluetoothService.connectedName || "On"))
                            : "BT: OFF"
                        fontSize: Typography.xs
                        active: BluetoothService.powered && BluetoothService.connectedName.length > 0
                        onClicked: panel.activeTab = "bluetooth"
                        onRightClicked: BluetoothService.togglePower()
                    }
                    WindoseButton {
                        Layout.fillWidth: true
                        compact: true
                        text: NotificationService.dnd ? "DND: ON" : "DND: OFF"
                        fontSize: Typography.xs
                        active: NotificationService.dnd
                        onClicked: NotificationService.toggleDnd()
                    }
                    WindoseButton {
                        Layout.fillWidth: true
                        compact: true
                        text: PowerService.nightLightActive ? "Night Light: ON" : "Night Light: OFF"
                        fontSize: Typography.xs
                        active: PowerService.nightLightActive
                        onClicked: PowerService.toggleNightLight()
                    }
                    WindoseButton {
                        Layout.fillWidth: true
                        compact: true
                        text: AmeStateService.isKAngel ? "Mode: KAngel" : "Mode: Ame-chan"
                        iconSource: AmeStateService.isKAngel
                            ? Qt.resolvedUrl("../../assets/icons/icon_cho.png")
                            : Qt.resolvedUrl("../../assets/icons/icon_ame.png")
                        iconSize: 16
                        fontSize: Typography.xs
                        active: AmeStateService.isKAngel
                        onClicked: AmeStateService.toggleCharacterMode()
                    }
                    WindoseButton {
                        Layout.fillWidth: true
                        compact: true
                        text: Settings.crtScanlines ? "Scanlines: ON" : "Scanlines: OFF"
                        fontSize: Typography.xs
                        active: Settings.crtScanlines
                        onClicked: Settings.crtScanlines = !Settings.crtScanlines
                    }
                }

                // Volume & Brightness Sliders
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 4

                    RowLayout {
                        Layout.fillWidth: true
                        Text {
                            text: AudioService.muted ? "VOLUME (MUTED)" : ("VOLUME  " + Math.round(AudioService.volume * 100) + "%")
                            color: WindosePalette.ink
                            font.family: Typography.pixelBold
                            font.pixelSize: Typography.xs
                            Layout.fillWidth: true
                            renderType: Text.NativeRendering
                        }
                        WindoseButton {
                            compact: true
                            implicitHeight: 22
                            text: AudioService.muted ? "Unmute" : "Mute"
                            fontSize: Typography.xs
                            onClicked: AudioService.toggleMute()
                        }
                    }
                    WindoseProgressBar {
                        Layout.fillWidth: true
                        value: AudioService.muted ? 0 : Math.min(1, AudioService.volume)
                        interactive: true
                        fillColor: WindosePalette.statusPill
                        onMoved: function(v) { AudioService.setVolume(v); }
                    }

                    RowLayout {
                        visible: AudioService.hasBrightness
                        Layout.fillWidth: true
                        Text {
                            text: "BRIGHTNESS  " + Math.round(AudioService.brightness * 100) + "%"
                            color: WindosePalette.ink
                            font.family: Typography.pixelBold
                            font.pixelSize: Typography.xs
                            renderType: Text.NativeRendering
                        }
                    }
                    WindoseProgressBar {
                        visible: AudioService.hasBrightness
                        Layout.fillWidth: true
                        value: AudioService.brightness
                        interactive: true
                        fillColor: WindosePalette.graphFill
                        onMoved: function(v) { AudioService.setBrightness(v); }
                    }
                }

                // Mini Media Player Card
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 62
                    color: WindosePalette.paperAlt
                    border.width: 2
                    border.color: WindosePalette.ink

                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: 6
                        spacing: 8

                        Rectangle {
                            Layout.preferredWidth: 44
                            Layout.preferredHeight: 44
                            color: WindosePalette.titleActive
                            border.width: 2
                            border.color: WindosePalette.ink
                            Image {
                                anchors.fill: parent
                                anchors.margins: 2
                                source: MediaService.artUrl.length > 0
                                    ? MediaService.artUrl
                                    : Qt.resolvedUrl("../../assets/icons/icon_desktop_movie.png")
                                smooth: false
                                fillMode: Image.PreserveAspectCrop
                            }
                        }

                        Column {
                            Layout.fillWidth: true
                            spacing: 2
                            Text {
                                width: parent.width
                                text: MediaService.title
                                color: WindosePalette.ink
                                font.family: Typography.pixelBold
                                font.pixelSize: Typography.sm
                                font.bold: true
                                elide: Text.ElideRight
                                renderType: Text.NativeRendering
                            }
                            Text {
                                width: parent.width
                                text: MediaService.artist
                                color: WindosePalette.inkMuted
                                font.family: Typography.pixel
                                font.pixelSize: Typography.xs
                                elide: Text.ElideRight
                                renderType: Text.NativeRendering
                            }
                        }

                        Row {
                            spacing: 3
                            WindoseButton { compact: true; implicitWidth: 26; implicitHeight: 26; text: "|<"; fontSize: Typography.xs; onClicked: MediaService.previous() }
                            WindoseButton { compact: true; implicitWidth: 26; implicitHeight: 26; text: MediaService.isPlaying ? "||" : ">"; fontSize: Typography.xs; bold: true; onClicked: MediaService.togglePlay() }
                            WindoseButton { compact: true; implicitWidth: 26; implicitHeight: 26; text: ">|"; fontSize: Typography.xs; onClicked: MediaService.next() }
                        }
                    }
                }

                // Notifications Header + List
                RowLayout {
                    Layout.fillWidth: true
                    Text {
                        text: "NOTIFICATIONS (" + NotificationService.unreadCount + ")"
                        color: WindosePalette.inkMuted
                        font.family: Typography.pixelBold
                        font.pixelSize: Typography.xs
                        font.bold: true
                        Layout.fillWidth: true
                        renderType: Text.NativeRendering
                    }
                    WindoseButton {
                        compact: true
                        implicitHeight: 22
                        text: "Clear"
                        fontSize: Typography.xs
                        enabled: NotificationService.unreadCount > 0
                        onClicked: NotificationService.clearAll()
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    color: WindosePalette.paperAlt
                    border.width: 2
                    border.color: WindosePalette.ink
                    clip: true

                    Text {
                        visible: NotificationService.unreadCount === 0
                        anchors.centerIn: parent
                        text: "No notifications yet~"
                        color: WindosePalette.inkMuted
                        font.family: Typography.pixel
                        font.pixelSize: Typography.sm
                        renderType: Text.NativeRendering
                    }

                    ListView {
                        anchors.fill: parent
                        anchors.margins: 4
                        spacing: 4
                        model: NotificationService.history
                        clip: true
                        delegate: Rectangle {
                            required property var modelData
                            width: ListView.view.width
                            height: 42
                            color: WindosePalette.toastBg
                            border.width: 2
                            border.color: WindosePalette.ink

                            RowLayout {
                                anchors.fill: parent
                                anchors.margins: 6
                                spacing: 6
                                Column {
                                    Layout.fillWidth: true
                                    Text {
                                        width: parent.width
                                        text: String(modelData.summary || modelData.title || modelData.appName || "Ping")
                                        color: WindosePalette.ink
                                        font.family: Typography.pixelBold
                                        font.pixelSize: Typography.xs
                                        font.bold: true
                                        elide: Text.ElideRight
                                        renderType: Text.NativeRendering
                                    }
                                    Text {
                                        width: parent.width
                                        text: String(modelData.body || "")
                                        color: WindosePalette.ink
                                        font.family: Typography.pixel
                                        font.pixelSize: Typography.xs
                                        elide: Text.ElideRight
                                        renderType: Text.NativeRendering
                                    }
                                }
                                WindoseButton {
                                    compact: true
                                    implicitWidth: 22
                                    implicitHeight: 22
                                    text: "x"
                                    fontSize: Typography.xs
                                    onClicked: NotificationService.dismiss(modelData)
                                }
                            }
                        }
                    }
                }
            }

            // ===================== TAB 2: WI-FI MENU =====================
            ColumnLayout {
                visible: panel.activeTab === "wifi"
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 8

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 6
                    WindoseButton {
                        Layout.fillWidth: true
                        compact: true
                        text: NetworkService.wifiEnabled ? "Wi-Fi Radio: ON" : "Wi-Fi Radio: OFF"
                        active: NetworkService.wifiEnabled
                        bold: true
                        onClicked: NetworkService.toggleWifi()
                    }
                    WindoseButton {
                        compact: true
                        text: NetworkService.busy ? "Scanning..." : "Rescan"
                        enabled: NetworkService.wifiEnabled && !NetworkService.busy
                        onClicked: NetworkService.rescan()
                    }
                }

                // Inline Password Drawer when connecting to a secured network
                Rectangle {
                    visible: panel.pendingSsid.length > 0
                    Layout.fillWidth: true
                    Layout.preferredHeight: 82
                    color: WindosePalette.titleActive
                    border.width: 2
                    border.color: WindosePalette.ink

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 8
                        spacing: 6

                        Text {
                            text: "Password for \"" + panel.pendingSsid + "\""
                            color: WindosePalette.ink
                            font.family: Typography.pixelBold
                            font.pixelSize: Typography.xs
                            renderType: Text.NativeRendering
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 4
                            WindoseInput {
                                id: wifiPwd
                                Layout.fillWidth: true
                                implicitHeight: 28
                                echoMode: TextInput.Password
                                placeholderText: "Enter Wi-Fi password..."
                                onAccepted: {
                                    var s = panel.pendingSsid;
                                    var p = wifiPwd.text;
                                    wifiPwd.clearText();
                                    panel.pendingSsid = "";
                                    NetworkService.connectNetwork(s, p);
                                }
                                onEscapePressed: panel.pendingSsid = ""
                            }
                            WindoseButton {
                                compact: true
                                implicitHeight: 28
                                text: "Join"
                                bold: true
                                onClicked: {
                                    var s = panel.pendingSsid;
                                    var p = wifiPwd.text;
                                    wifiPwd.clearText();
                                    panel.pendingSsid = "";
                                    NetworkService.connectNetwork(s, p);
                                }
                            }
                            WindoseButton {
                                compact: true
                                implicitHeight: 28
                                text: "x"
                                onClicked: panel.pendingSsid = ""
                            }
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    color: WindosePalette.paperAlt
                    border.width: 2
                    border.color: WindosePalette.ink
                    clip: true

                    Text {
                        visible: !NetworkService.wifiEnabled || NetworkService.networks.length === 0
                        anchors.centerIn: parent
                        text: !NetworkService.wifiEnabled ? "Wi-Fi is turned off"
                            : (NetworkService.busy ? "Scanning networks..." : "No Wi-Fi networks found")
                        color: WindosePalette.inkMuted
                        font.family: Typography.pixel
                        font.pixelSize: Typography.sm
                        renderType: Text.NativeRendering
                    }

                    ListView {
                        visible: NetworkService.wifiEnabled
                        anchors.fill: parent
                        anchors.margins: 4
                        spacing: 4
                        model: NetworkService.networks
                        clip: true

                        delegate: Rectangle {
                            required property var modelData
                            width: ListView.view.width
                            height: 40
                            color: modelData.active ? WindosePalette.toastBg : WindosePalette.taskbarFace
                            border.width: 2
                            border.color: WindosePalette.ink

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 8
                                anchors.rightMargin: 6
                                spacing: 8

                                Column {
                                    Layout.fillWidth: true
                                    spacing: 1
                                    Text {
                                        width: parent.width
                                        text: (modelData.active ? "● " : "") + modelData.ssid
                                        color: WindosePalette.ink
                                        font.family: modelData.active ? Typography.pixelBold : Typography.pixel
                                        font.pixelSize: Typography.sm
                                        font.bold: modelData.active
                                        elide: Text.ElideRight
                                        renderType: Text.NativeRendering
                                    }
                                    Text {
                                        text: modelData.signal + "%" + (modelData.security ? (" · " + modelData.security) : " · Open")
                                        color: WindosePalette.inkMuted
                                        font.family: Typography.pixel
                                        font.pixelSize: 10
                                        renderType: Text.NativeRendering
                                    }
                                }

                                WindoseButton {
                                    compact: true
                                    implicitHeight: 26
                                    text: modelData.active ? "Disconnect" : "Connect"
                                    fontSize: Typography.xs
                                    onClicked: {
                                        if (modelData.active) {
                                            NetworkService.disconnectActive();
                                        } else if (modelData.security && modelData.security.length > 0 && modelData.security !== "--") {
                                            panel.pendingSsid = modelData.ssid;
                                            Qt.callLater(function() { wifiPwd.forceInputFocus(); });
                                        } else {
                                            NetworkService.connectNetwork(modelData.ssid, "");
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }

            // ===================== TAB 3: BLUETOOTH MENU =====================
            ColumnLayout {
                visible: panel.activeTab === "bluetooth"
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 8

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 6
                    WindoseButton {
                        Layout.fillWidth: true
                        compact: true
                        text: BluetoothService.powered ? "Bluetooth: ON" : "Bluetooth: OFF"
                        active: BluetoothService.powered
                        bold: true
                        onClicked: BluetoothService.togglePower()
                    }
                    WindoseButton {
                        compact: true
                        text: BluetoothService.scanning ? "Scanning..." : "Scan"
                        enabled: BluetoothService.powered && !BluetoothService.scanning
                        onClicked: BluetoothService.scan()
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    color: WindosePalette.paperAlt
                    border.width: 2
                    border.color: WindosePalette.ink
                    clip: true

                    Text {
                        visible: !BluetoothService.powered || BluetoothService.devices.length === 0
                        anchors.centerIn: parent
                        text: !BluetoothService.powered ? "Bluetooth is turned off"
                            : (BluetoothService.scanning ? "Scanning for devices..." : "No Bluetooth devices found")
                        color: WindosePalette.inkMuted
                        font.family: Typography.pixel
                        font.pixelSize: Typography.sm
                        renderType: Text.NativeRendering
                    }

                    ListView {
                        visible: BluetoothService.powered
                        anchors.fill: parent
                        anchors.margins: 4
                        spacing: 4
                        model: BluetoothService.devices
                        clip: true

                        delegate: Rectangle {
                            required property var modelData
                            width: ListView.view.width
                            height: 40
                            color: modelData.connected ? WindosePalette.toastBg : WindosePalette.taskbarFace
                            border.width: 2
                            border.color: WindosePalette.ink

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 8
                                anchors.rightMargin: 6
                                spacing: 8

                                Column {
                                    Layout.fillWidth: true
                                    spacing: 1
                                    Text {
                                        width: parent.width
                                        text: (modelData.connected ? "● " : "") + modelData.name
                                        color: WindosePalette.ink
                                        font.family: modelData.connected ? Typography.pixelBold : Typography.pixel
                                        font.pixelSize: Typography.sm
                                        font.bold: modelData.connected
                                        elide: Text.ElideRight
                                        renderType: Text.NativeRendering
                                    }
                                    Text {
                                        text: modelData.mac + (modelData.connected ? " · Connected" : "")
                                        color: WindosePalette.inkMuted
                                        font.family: Typography.pixel
                                        font.pixelSize: 10
                                        renderType: Text.NativeRendering
                                    }
                                }

                                WindoseButton {
                                    compact: true
                                    implicitHeight: 26
                                    text: modelData.connected ? "Disconnect" : "Connect"
                                    fontSize: Typography.xs
                                    onClicked: BluetoothService.toggleConnect(modelData.mac, modelData.connected)
                                }
                            }
                        }
                    }
                }
            }

            // Bottom quick action strip
            RowLayout {
                Layout.fillWidth: true
                spacing: 4
                WindoseButton {
                    Layout.fillWidth: true; compact: true; text: "Overview"; fontSize: Typography.xs
                    onClicked: { panel.closeRequested(); Runtime.toggleOverview(panel.screen); }
                }
                WindoseButton {
                    Layout.fillWidth: true; compact: true; text: "Settings"; showBullet: true; fontSize: Typography.xs; bold: true
                    onClicked: { panel.closeRequested(); Runtime.openSettings(panel.screen); }
                }
                WindoseButton {
                    Layout.fillWidth: true; compact: true; text: "Power"; fontSize: Typography.xs; bold: true
                    onClicked: { panel.closeRequested(); Runtime.togglePower(panel.screen); }
                }
            }
        }
    }
}
