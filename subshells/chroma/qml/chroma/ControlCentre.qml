import QtQuick
import QtQuick.Layouts
import shell.services as Ryoku

// CHROMA's control centre (upstream ControlCentre.qml, aethctl/chroma-shell
// ac23177) as drawn content: the 430x474 panel with its spectrum strip, the
// output volume card, the four toggle tiles and the session row. Sizes, layout,
// colours, text and the two-press confirm are upstream's.
//
// What changed for Ryoku:
// - Upstream opened its own full-screen PanelWindow per screen with a dim
//   backdrop that closed it on click. Ryoku's control menu (Super+Escape,
//   route sidebar-left) hosts this panel in its own layer instead
//   (components/sidebar/chroma-control); Ryoku's host owns placement, the
//   click-away surface and Escape. Closing emits closeRequested().
// - Every reading comes from Ryoku's services and every action goes through
//   them: audio from Audio's default sink, Wi-Fi from Network (the daemon's
//   NetworkManager topic, toggled with network.wifiSetEnabled), Bluetooth from
//   BluetoothPower, AWAKE is Ryoku's Keep-Awake flag (Flags.keepAwake) instead
//   of an IdleInhibitor that only held while this panel was open, Do Not
//   Disturb is Ryoku's flag (Flags.dnd, which Notifs follows), and lock, log
//   out, restart and power off are SessionActions (the daemon's lock and
//   session.* verbs) instead of hyprlock, Hyprland "exit" and systemctl.
// - The face follows shell.fontFamily (Ryoku style uses the desktop font).
Item {
    id: component

    required property var shell

    signal closeRequested()

    implicitWidth: 430
    implicitHeight: 566

    property string pendingAction: ""
    readonly property var sink: Ryoku.Audio.sink
    readonly property bool idleInhibit: Ryoku.Flags.keepAwake
    readonly property bool doNotDisturb: Ryoku.Flags.dnd
    readonly property bool wifiEnabled: Ryoku.Network.wifiRadio
    readonly property bool bluetoothPresent: Ryoku.BluetoothPower.available
    readonly property bool bluetoothEnabled: Ryoku.BluetoothPower.enabled

    property real volume:
        sink && sink.audio
            ? Math.max(0, Math.min(1, sink.audio.volume))
            : 0

    property bool muted:
        sink && sink.audio
            ? sink.audio.muted
            : false

    // Upstream walked Quickshell.Networking's devices: the connected Wi-Fi
    // network's name, else a connected wired device's name. Ryoku's network
    // topic carries the SSID and the wired state, not the wired device name.
    property string networkLabel:
        Ryoku.Network.wifiConnectivity === "Connected"
            ? (Ryoku.Network.activeSsid || "Connected")
            : Ryoku.Network.wired.connectivity === "Connected"
                ? "Wired"
                : wifiEnabled ? "Not connected" : "Disabled"

    property int connectedBluetoothCount: {
        var devices = Ryoku.BluetoothPower.devices
        var count = 0
        for (var index = 0; index < devices.length; index++) {
            if (devices[index] && devices[index].connected) {
                count++
            }
        }
        return count
    }

    property string bluetoothLabel:
        !bluetoothPresent
            ? "No adapter"
            : !bluetoothEnabled
                ? "Disabled"
                : connectedBluetoothCount > 0
                    ? connectedBluetoothCount + " connected"
                    : "Ready"

    function setVolume(value) {
        if (!sink || !sink.audio) {
            return
        }

        sink.audio.volume = Math.max(0, Math.min(1, value))
    }

    function toggleMute() {
        if (sink && sink.audio) {
            sink.audio.muted = !sink.audio.muted
        }
    }

    function closePanel() {
        pendingAction = ""
        confirmTimer.stop()
        component.closeRequested()
    }

    function executeAction(action) {
        pendingAction = ""
        closePanel()
        Ryoku.SessionActions.run(action)
    }

    function requestAction(action) {
        if (pendingAction === action) {
            executeAction(action)
            return
        }

        pendingAction = action
        confirmTimer.restart()
    }

    // Runs only after a session button is pressed once (upstream's confirm window).
    Timer {
        id: confirmTimer
        interval: 3500
        repeat: false
        onTriggered: component.pendingAction = ""
    }

    Rectangle {
        id: panel

        width: 430
        height: 566

        color: shell.background
        radius: shell.panelRadius
        border.width: shell.borderWidth
        border.color: shell.border
        clip: true

        MouseArea { anchors.fill: parent }

        Row {
            anchors {
                top: parent.top
                left: parent.left
                right: parent.right
            }
            height: 5

            Repeater {
                model: shell.spectrumPalette.length

                Rectangle {
                    required property int index
                    width: panel.width / shell.spectrumPalette.length
                    height: 5
                    color: shell.spectrumPalette[index]
                }
            }
        }

        ColumnLayout {
            anchors {
                fill: parent
                topMargin: 20
                bottomMargin: 16
                leftMargin: 16
                rightMargin: 16
            }
            spacing: 12

            RowLayout {
                Layout.fillWidth: true
                Layout.preferredHeight: 42

                Text {
                    Layout.fillWidth: true
                    text: "CHROMA // CONTROL"
                    color: shell.textStrong
                    font.family: shell.fontFamily
                    font.pixelSize: Math.round(17 * shell.fontScale)
                    font.weight: Font.Black
                    font.letterSpacing: 0.7
                }

                Rectangle {
                    width: 40
                    height: 40
                    radius: shell.controlRadius
                    color: closeMouse.containsMouse
                        ? shell.uiPalette[0]
                        : shell.surface
                    border.width: closeMouse.containsMouse ? 0 : shell.borderWidth
                    border.color: shell.borderStrong

                    Text {
                        anchors.centerIn: parent
                        text: "×"
                        color: closeMouse.containsMouse
                            ? shell.ink
                            : shell.text
                        font.pixelSize: Math.round(21 * shell.fontScale)
                        font.weight: Font.Black
                    }

                    MouseArea {
                        id: closeMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: component.closePanel()
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 104
                color: shell.surface
                radius: shell.cardRadius
                border.width: shell.borderWidth
                border.color: shell.border

                ColumnLayout {
                    anchors {
                        fill: parent
                        margins: 13
                    }
                    spacing: 10

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 11

                        Rectangle {
                            Layout.preferredWidth: 42
                            Layout.preferredHeight: 42
                            radius: shell.controlRadius
                            color: component.muted
                                ? shell.error
                                : shell.uiPalette[4]

                            Text {
                                anchors.centerIn: parent
                                text: component.muted ? "×" : "♪"
                                color: shell.ink
                                font.pixelSize: Math.round(19 * shell.fontScale)
                                font.weight: Font.Black
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: component.toggleMute()
                            }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 2

                            Text {
                                Layout.fillWidth: true
                                text: component.sink
                                    ? (
                                        component.sink.description
                                        || component.sink.nickname
                                        || "Default output"
                                    )
                                    : "No audio output"
                                color: shell.textStrong
                                font.family: shell.fontFamily
                                font.pixelSize: Math.round(11 * shell.fontScale)
                                font.weight: Font.Black
                                elide: Text.ElideRight
                            }

                            Text {
                                text: component.muted ? "Muted" : "Audio output"
                                color: component.muted ? shell.error : shell.muted
                                font.family: shell.fontFamily
                                font.pixelSize: Math.round(8 * shell.fontScale)
                                font.weight: Font.Bold
                            }
                        }

                        Text {
                            text: Math.round(component.volume * 100) + "%"
                            color: shell.uiPalette[4]
                            font.family: shell.fontFamily
                            font.pixelSize: Math.round(16 * shell.fontScale)
                            font.weight: Font.Black
                        }
                    }

                    Rectangle {
                        id: volumeTrack
                        Layout.fillWidth: true
                        Layout.preferredHeight: 12
                        radius: Math.min(shell.controlRadius, 6)
                        color: shell.surfaceHover
                        clip: true

                        Rectangle {
                            width: parent.width * component.volume
                            height: parent.height
                            radius: parent.radius
                            color: component.muted
                                ? shell.error
                                : shell.uiPalette[4]

                            Behavior on width {
                                NumberAnimation {
                                    duration: 90
                                    easing.type: Easing.OutCubic
                                }
                            }
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onPressed: mouse =>
                                component.setVolume(mouse.x / width)
                            onPositionChanged: mouse => {
                                if (pressed) {
                                    component.setVolume(mouse.x / width)
                                }
                            }
                        }
                    }
                }
            }

            GridLayout {
                Layout.fillWidth: true
                Layout.preferredHeight: 268
                columns: 2
                rowSpacing: 8
                columnSpacing: 8

                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    radius: shell.cardRadius
                    color: component.wifiEnabled
                        ? shell.uiPalette[3]
                        : (wifiMouse.containsMouse ? shell.surfaceHover : shell.surface)
                    border.width: component.wifiEnabled ? 0 : shell.borderWidth
                    border.color: shell.border

                    RowLayout {
                        anchors {
                            fill: parent
                            margins: 13
                        }
                        spacing: 10

                        Text {
                            text: "󰖩"
                            color: component.wifiEnabled ? shell.ink : shell.text
                            font.family: shell.fontFamily
                            font.pixelSize: Math.round(20 * shell.fontScale)
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 2

                            Text {
                                text: "WI-FI"
                                color: component.wifiEnabled ? shell.ink : shell.textStrong
                                font.family: shell.fontFamily
                                font.pixelSize: Math.round(11 * shell.fontScale)
                                font.weight: Font.Black
                            }

                            Text {
                                Layout.fillWidth: true
                                text: component.networkLabel
                                color: component.wifiEnabled ? shell.ink : shell.muted
                                opacity: 0.78
                                font.family: shell.fontFamily
                                font.pixelSize: Math.round(8 * shell.fontScale)
                                font.weight: Font.Bold
                                elide: Text.ElideRight
                            }
                        }
                    }

                    MouseArea {
                        id: wifiMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Ryoku.Network.setWifiEnabled(!component.wifiEnabled)
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    radius: shell.cardRadius
                    color:
                        component.bluetoothEnabled
                            ? shell.uiPalette[5]
                            : (bluetoothMouse.containsMouse ? shell.surfaceHover : shell.surface)
                    border.width:
                        component.bluetoothEnabled
                            ? 0
                            : shell.borderWidth
                    border.color: shell.border

                    RowLayout {
                        anchors {
                            fill: parent
                            margins: 13
                        }
                        spacing: 10

                        Text {
                            text: "󰂯"
                            color:
                                component.bluetoothEnabled
                                    ? shell.ink
                                    : shell.text
                            font.family: shell.fontFamily
                            font.pixelSize: Math.round(20 * shell.fontScale)
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 2

                            Text {
                                text: "BLUETOOTH"
                                color:
                                    component.bluetoothEnabled
                                        ? shell.ink
                                        : shell.textStrong
                                font.family: shell.fontFamily
                                font.pixelSize: Math.round(11 * shell.fontScale)
                                font.weight: Font.Black
                            }

                            Text {
                                text: component.bluetoothLabel
                                color:
                                    component.bluetoothEnabled
                                        ? shell.ink
                                        : shell.muted
                                opacity: 0.78
                                font.family: shell.fontFamily
                                font.pixelSize: Math.round(8 * shell.fontScale)
                                font.weight: Font.Bold
                            }
                        }
                    }

                    MouseArea {
                        id: bluetoothMouse
                        anchors.fill: parent
                        enabled: component.bluetoothPresent
                        hoverEnabled: true
                        cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                        onClicked: Ryoku.BluetoothPower.toggle()
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    radius: shell.cardRadius
                    color: component.idleInhibit
                        ? shell.uiPalette[2]
                        : (awakeMouse.containsMouse ? shell.surfaceHover : shell.surface)
                    border.width: component.idleInhibit ? 0 : shell.borderWidth
                    border.color: shell.border

                    RowLayout {
                        anchors {
                            fill: parent
                            margins: 13
                        }
                        spacing: 10

                        Text {
                            text: "󰛨"
                            color: component.idleInhibit ? shell.ink : shell.text
                            font.family: shell.fontFamily
                            font.pixelSize: Math.round(20 * shell.fontScale)
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 2

                            Text {
                                text: "AWAKE"
                                color: component.idleInhibit ? shell.ink : shell.textStrong
                                font.family: shell.fontFamily
                                font.pixelSize: Math.round(11 * shell.fontScale)
                                font.weight: Font.Black
                            }

                            Text {
                                text: component.idleInhibit ? "Enabled" : "Disabled"
                                color: component.idleInhibit ? shell.ink : shell.muted
                                opacity: 0.78
                                font.family: shell.fontFamily
                                font.pixelSize: Math.round(8 * shell.fontScale)
                                font.weight: Font.Bold
                            }
                        }
                    }

                    MouseArea {
                        id: awakeMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Ryoku.Flags.keepAwake = !Ryoku.Flags.keepAwake
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    radius: shell.cardRadius
                    color: component.doNotDisturb
                        ? shell.uiPalette[0]
                        : (dndMouse.containsMouse ? shell.surfaceHover : shell.surface)
                    border.width: component.doNotDisturb ? 0 : shell.borderWidth
                    border.color: shell.border

                    RowLayout {
                        anchors {
                            fill: parent
                            margins: 13
                        }
                        spacing: 10

                        Text {
                            text: "󰂛"
                            color: component.doNotDisturb ? shell.ink : shell.text
                            font.family: shell.fontFamily
                            font.pixelSize: Math.round(20 * shell.fontScale)
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 2

                            Text {
                                text: "DO NOT DISTURB"
                                color: component.doNotDisturb ? shell.ink : shell.textStrong
                                font.family: shell.fontFamily
                                font.pixelSize: Math.round(10 * shell.fontScale)
                                font.weight: Font.Black
                            }

                            Text {
                                text: component.doNotDisturb ? "Enabled" : "Disabled"
                                color: component.doNotDisturb ? shell.ink : shell.muted
                                opacity: 0.78
                                font.family: shell.fontFamily
                                font.pixelSize: Math.round(8 * shell.fontScale)
                                font.weight: Font.Bold
                            }
                        }
                    }

                    MouseArea {
                        id: dndMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Ryoku.Flags.dnd = !Ryoku.Flags.dnd
                    }
}

                Rectangle {
                    id: autoHideTile

                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    radius: shell.cardRadius
                    color: shell.barAutoHide
                        ? shell.uiPalette[2]
                        : (autoHideTileMouse.containsMouse ? shell.surfaceHover : shell.surface)
                    border.width: shell.barAutoHide ? 0 : shell.borderWidth
                    border.color: shell.border

                    RowLayout {
                        anchors {
                            fill: parent
                            margins: 13
                        }
                        spacing: 10

                        Text {
                            text: "\u25D0"
                            color: shell.barAutoHide ? shell.ink : shell.text
                            font.family: shell.fontFamily
                            font.pixelSize: Math.round(20 * shell.fontScale)
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 2

                            Text {
                                text: "AUTO-HIDE"
                                color: shell.barAutoHide ? shell.ink : shell.textStrong
                                font.family: shell.fontFamily
                                font.pixelSize: Math.round(11 * shell.fontScale)
                                font.weight: Font.Black
                            }

                            Text {
                                text: shell.barAutoHide ? "Enabled" : "Disabled"
                                color: shell.barAutoHide ? shell.ink : shell.muted
                                opacity: 0.78
                                font.family: shell.fontFamily
                                font.pixelSize: Math.round(8 * shell.fontScale)
                                font.weight: Font.Bold
                            }
                        }
                    }

                    MouseArea {
                        id: autoHideTileMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            shell.settingsStore.barAutoHide = !shell.settingsStore.barAutoHide
                            shell.settingsStore.scheduleSave()
                        }
                    }
                }

                Rectangle {
                    id: barEdgeTile

                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    radius: shell.cardRadius
                    color: barEdgeTileMouse.containsMouse ? shell.surfaceHover : shell.surface
                    border.width: shell.borderWidth
                    border.color: shell.border

                    RowLayout {
                        anchors {
                            fill: parent
                            margins: 13
                        }
                        spacing: 10

                        Text {
                            text: shell.barPosition === "TOP" ? "\u25B2" : "\u25BC"
                            color: shell.text
                            font.family: shell.fontFamily
                            font.pixelSize: Math.round(20 * shell.fontScale)
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 2

                            Text {
                                text: "BAR EDGE"
                                color: shell.textStrong
                                font.family: shell.fontFamily
                                font.pixelSize: Math.round(11 * shell.fontScale)
                                font.weight: Font.Black
                            }

                            Text {
                                text: shell.barPosition === "TOP" ? "Top" : "Bottom"
                                color: shell.muted
                                opacity: 0.78
                                font.family: shell.fontFamily
                                font.pixelSize: Math.round(8 * shell.fontScale)
                                font.weight: Font.Bold
                            }
                        }
                    }

                    MouseArea {
                        id: barEdgeTileMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            shell.settingsStore.barPosition =
                                shell.barPosition === "TOP" ? "BOTTOM" : "TOP"
                            shell.settingsStore.scheduleSave()
                        }
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 76
                color: shell.surface
                radius: shell.cardRadius
                border.width: shell.borderWidth
                border.color: shell.border

                RowLayout {
                    anchors {
                        fill: parent
                        margins: 8
                    }
                    spacing: 7

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        radius: shell.controlRadius
                        color: lockMouse.containsMouse
                            ? shell.uiPalette[4]
                            : shell.backgroundAlt

                        Text {
                            anchors.centerIn: parent
                            text: "󰌾  LOCK"
                            color: lockMouse.containsMouse ? shell.ink : shell.text
                            font.family: shell.fontFamily
                            font.pixelSize: Math.round(9 * shell.fontScale)
                            font.weight: Font.Black
                        }

                        MouseArea {
                            id: lockMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                component.closePanel()
                                Ryoku.SessionActions.run("lock")
                            }
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        radius: shell.controlRadius
                        color: component.pendingAction === "logout"
                            ? shell.uiPalette[1]
                            : (logoutMouse.containsMouse ? shell.surfaceHover : shell.backgroundAlt)

                        Text {
                            anchors.centerIn: parent
                            text: component.pendingAction === "logout"
                                ? "CONFIRM"
                                : "󰍃  LOG OUT"
                            color: component.pendingAction === "logout" ? shell.ink : shell.text
                            font.family: shell.fontFamily
                            font.pixelSize: Math.round(9 * shell.fontScale)
                            font.weight: Font.Black
                        }

                        MouseArea {
                            id: logoutMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: component.requestAction("logout")
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        radius: shell.controlRadius
                        color: component.pendingAction === "reboot"
                            ? shell.uiPalette[2]
                            : (rebootMouse.containsMouse ? shell.surfaceHover : shell.backgroundAlt)

                        Text {
                            anchors.centerIn: parent
                            text: component.pendingAction === "reboot"
                                ? "CONFIRM"
                                : "󰜉  RESTART"
                            color: component.pendingAction === "reboot" ? shell.ink : shell.text
                            font.family: shell.fontFamily
                            font.pixelSize: Math.round(9 * shell.fontScale)
                            font.weight: Font.Black
                        }

                        MouseArea {
                            id: rebootMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: component.requestAction("reboot")
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        radius: shell.controlRadius
                        color: component.pendingAction === "shutdown"
                            ? shell.error
                            : (shutdownMouse.containsMouse ? shell.surfaceHover : shell.backgroundAlt)

                        Text {
                            anchors.centerIn: parent
                            text: component.pendingAction === "shutdown"
                                ? "CONFIRM"
                                : "󰐥  POWER"
                            color: component.pendingAction === "shutdown" ? shell.ink : shell.text
                            font.family: shell.fontFamily
                            font.pixelSize: Math.round(9 * shell.fontScale)
                            font.weight: Font.Black
                        }

                        MouseArea {
                            id: shutdownMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: component.requestAction("shutdown")
                        }
                    }
                }
            }
        }
    }
}
