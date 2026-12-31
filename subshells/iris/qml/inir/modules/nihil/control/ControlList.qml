pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Services.UPower
import inir.services
import inir.services.deferred
import inir.modules.common
import inir.modules.common.models.quickToggles
import inir.modules.nihil.style
import inir.modules.nihil.state

// What a control leads to: the Wi-Fi networks, the Bluetooth devices, the VPNs, the sound outputs and inputs, the cable
// or the battery. A locked network asks for its password in place. `direct` is a panel of its own, `plain` a list with no head,
// for a page that has one.
Item {
    id: root

    property string page: ""
    property bool direct: false
    property bool plain: false
    property bool active: true
    readonly property bool ethernet: root.page === "ethernet"
    readonly property bool battery: root.page === "battery"
    readonly property var audioDevice: root.page === "input" ? Audio.source : Audio.sink
    readonly property bool muted: root.audioDevice?.audio?.muted ?? false


    readonly property bool wifi: root.page === "wifi"
    readonly property bool bluetooth: root.page === "bluetooth"
    readonly property bool vpn: root.page === "vpn"
    readonly property bool sound: root.page === "output" || root.page === "input"
    readonly property bool live: root.active && root.visible && root.page.length > 0
    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property bool searching: (root.wifi && Network.wifiEnabled && Network.wifiScanning)
        || (root.bluetooth && (root.adapter?.discovering ?? false))

    readonly property var rows: {
        if (root.wifi)
            return [...Network.wifiNetworks].filter(ap => ap.ssid.length > 0)
                .sort((a, b) => (b.active - a.active) || (b.strength - a.strength))
        if (root.bluetooth)
            return [...(Bluetooth.devices?.values ?? [])]
                .sort((a, b) => (b.connected - a.connected) || (b.paired - a.paired)
                    || String(a.name).localeCompare(String(b.name)))
        if (root.vpn)
            return Vpn.choices
        if (root.page === "output")
            return Audio.outputDevices
        if (root.page === "input")
            return Audio.inputDevices
        return []
    }

    signal back()
    signal picked(string page)

    // Room round the rows for the ring that marks the one holding the keys.
    readonly property real room: NihilStyle.s(5)
    readonly property real lane: list.width - root.room * 2
    readonly property real rowGap: NihilStyle.s(4)
    readonly property real rowHeight: NihilStyle.s(root.plain ? 36 : 40)
    readonly property var streams: !root.sound ? []
        : (root.page === "output" ? Audio.outputAppNodes : Audio.inputAppNodes).filter(node => node?.audio)
    readonly property real mixerHeight: root.sound ? NihilStyle.s(root.rows.length > 0 ? 12 : 38) + NihilStyle.s(28)
        + (Math.max(1, root.streams.length) + (root.page === "output" ? 1 : 0)) * NihilStyle.s(38) : 0
    // Under the VPNs: what went wrong, and the way to add one.
    readonly property real footHeight: root.vpn ? vpnFoot.implicitHeight + NihilStyle.s(10) : root.wifi ? vpnKey.height + NihilStyle.s(10) : 0
    readonly property real headRoom: root.plain ? 0 : head.height + NihilStyle.s(12)
    readonly property bool leveled: root.direct && root.sound

    // What a network asks under its row: a password, or the login of an enterprise one.
    property real askHeight: NihilStyle.s(44)

    // As tall as what it lists, up to seven rows; the rest scrolls.
    readonly property real idealHeight: Math.ceil(root.headRoom + (root.ethernet ? cable.implicitHeight : root.battery ? power.implicitHeight
        : (root.leveled ? volume.height + NihilStyle.s(10) : 0)
            + (root.rows.length === 0 ? (root.sound ? 0 : NihilStyle.s(112))
                : Math.min(7, root.rows.length) * (root.rowHeight + root.rowGap) - root.rowGap
                    + (root.wifi && root.rows.some(ap => ap.askingPassword) ? root.askHeight : 0))
            + root.mixerHeight + root.footHeight))

    // The keys go down the rows one by one; the list follows them. Above the first row is the head.
    function go(at: int): void {
        if (at < 0) { if (backKey.visible && head.visible) backKey.forceActiveFocus(); return }
        if (at >= list.count) return
        list.positionViewAtIndex(at, ListView.Contain)
        const slot = list.itemAtIndex(at)
        ;(slot?.item?.line ?? slot?.item)?.forceActiveFocus()
    }
    function walk(row: Item, by: int): void {
        root.go(list.indexAt(root.room, row.mapToItem(list.contentItem, 0, row.height / 2).y) + by)
    }

    Keys.onEscapePressed: root.back()
    Keys.onDownPressed: root.go(0)

    function _refresh(): void {
        if (root.live && root.wifi && Network.wifiEnabled)
            Network.rescanWifi()
        if (root.adapter)
            root.adapter.discovering = root.live && root.bluetooth && root.adapter.enabled
    }

    property bool holding: false
    function _hold(): void {
        const wanted = root.live && root.vpn
        if (wanted === root.holding) return
        root.holding = wanted
        if (wanted) Vpn.keepAlive()
        else Vpn.releaseKeepAlive()
    }
    Component.onDestruction: if (root.holding) Vpn.releaseKeepAlive()
    // A file chooser, NetworkManager's editor or a terminal opens with nothing over it.
    Connections {
        target: Vpn
        enabled: root.holding
        function onHandOff(): void { NihilState.dismiss() }
    }

    onLiveChanged: { root._refresh(); root._hold() }
    onPageChanged: { root._refresh(); root._hold() }

    Item {
        id: head
        visible: !root.plain
        width: parent.width
        height: NihilStyle.s(34)

        NButton {
            id: backKey
            visible: !root.direct
            anchors.verticalCenter: parent.verticalCenter
            width: NihilStyle.s(32)
            height: width
            tone: "transparent"
            icon: "chevron_left"
            Accessible.name: Translation.tr("Back")
            onClicked: root.back()
        }
        NHead {
            visible: !root.sound
            x: root.direct ? NihilStyle.s(2) : backKey.width + NihilStyle.s(4)
            width: parent.width - x
            height: parent.height
            title: root.ethernet ? Translation.tr("Ethernet") : root.battery ? Translation.tr("Battery")
                : root.wifi ? Translation.tr("Wi-Fi") : root.vpn ? Translation.tr("VPN") : Translation.tr("Bluetooth")
            note: root.searching ? Translation.tr("Searching") : ""
            NSwitch {
                visible: root.wifi || root.bluetooth
                anchors.verticalCenter: parent.verticalCenter
                on: root.wifi ? Network.wifiEnabled : (root.adapter?.enabled ?? false)
                onToggled: {
                    if (root.wifi)
                        Network.enableWifi(!Network.wifiEnabled)
                    else if (root.adapter)
                        root.adapter.enabled = !root.adapter.enabled
                }
            }
        }
        NSegmented {
            visible: root.sound
            x: root.direct ? 0 : backKey.width + NihilStyle.s(6)
            width: parent.width - x
            height: parent.height
            options: [
                { value: "output", label: Translation.tr("Output") },
                { value: "input", label: Translation.tr("Input") }
            ]
            current: root.page
            onPicked: value => root.picked(value)
        }
    }

    NLevel {
        id: volume
        visible: root.leveled
        y: root.headRoom
        width: parent.width
        keyed: true
        glyph: root.page === "input" ? (root.muted ? "mic_off" : "mic") : (root.muted ? "volume_off" : "volume_up")
        name: root.page === "input" ? Translation.tr("Microphone") : Translation.tr("Volume")
        value: root.audioDevice?.audio?.volume ?? 0
        off: root.muted
        enabled: Boolean(root.audioDevice?.audio)
        onTapped: if (root.audioDevice?.audio) root.audioDevice.audio.muted = !root.muted
        onMoved: value => {
            if (root.page === "output") Audio.setSinkVolume(value)
            else if (root.audioDevice?.audio) root.audioDevice.audio.volume = value
        }
    }

    // The cable: whether it carries anything, and what.
    Column {
        id: cable
        y: root.headRoom
        width: parent.width
        spacing: NihilStyle.s(12)
        visible: root.ethernet
        Item {
            width: parent.width
            height: NihilStyle.s(60)
            Rectangle {
                anchors.fill: parent
                radius: NihilStyle.radiusCard
                color: NihilStyle.fill
            }
            NIcon {
                id: plug
                x: NihilStyle.s(16)
                anchors.verticalCenter: parent.verticalCenter
                text: "lan"
                size: NihilStyle.s(22)
                color: Network.online ? NihilStyle.accent : NihilStyle.textTertiary
            }
            Column {
                anchors.left: plug.right
                anchors.leftMargin: NihilStyle.s(12)
                anchors.right: parent.right
                anchors.rightMargin: NihilStyle.s(14)
                anchors.verticalCenter: parent.verticalCenter
                NText {
                    width: parent.width
                    text: Network.online ? Translation.tr("Connected") : Translation.tr("Offline")
                    font.weight: Font.Medium
                }
                NText {
                    width: parent.width
                    visible: text.length > 0
                    text: Network.networkName || Network.offlineReason
                    font.pixelSize: NihilStyle.textSmall
                    color: NihilStyle.textSecondary
                }
            }
        }
        NButton {
            width: parent.width
            icon: "gear"
            label: Translation.tr("Network Settings")
            onClicked: { root.back(); AppLauncher.launchNetworkSettings(true) }
        }
        NButton {
            width: parent.width
            icon: "shield"
            label: Translation.tr("VPN")
            onClicked: root.picked("vpn")
        }
    }

    // The battery: its dial, how long it lasts and the power mode.
    Column {
        id: power
        y: root.headRoom
        width: parent.width
        spacing: NihilStyle.s(12)
        visible: root.battery
        Item {
            width: parent.width
            height: charge.height
            NDial {
                id: charge
                width: NihilStyle.s(104)
                height: width
                handled: false
                word: Translation.tr("Battery")
                glyph: Battery.isCharging ? "battery_charging_full" : "battery_full"
                fillColor: Battery.isLowAndNotCharging ? NihilStyle.danger : NihilStyle.accent
                value: Battery.percentage
            }
            Column {
                anchors.left: charge.right
                anchors.leftMargin: NihilStyle.s(16)
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                spacing: NihilStyle.s(2)
                NText {
                    width: parent.width
                    text: Battery.isFull ? Translation.tr("Fully charged") : Battery.isCharging ? Translation.tr("Charging")
                        : Battery.onBattery ? Translation.tr("On battery") : Translation.tr("Plugged in")
                    font.pixelSize: NihilStyle.textLarge
                    font.weight: Font.Medium
                }
                NText {
                    width: parent.width
                    visible: text.length > 0
                    wrapMode: Text.Wrap
                    maximumLineCount: 2
                    text: {
                        const seconds = Battery.isCharging ? Battery.timeToFull : Battery.timeToEmpty
                        if (Battery.isFull || !(seconds > 0)) return ""
                        const minutes = Math.round(seconds / 60)
                        const left = minutes >= 60 ? Translation.tr("%1 h %2 min").arg(Math.floor(minutes / 60)).arg(minutes % 60)
                            : Translation.tr("%1 min").arg(minutes)
                        return Battery.isCharging ? Translation.tr("Full in %1").arg(left) : Translation.tr("%1 left").arg(left)
                    }
                    font.pixelSize: NihilStyle.textSmall
                    color: NihilStyle.textSecondary
                }
            }
        }
        NSegmented {
            width: parent.width
            visible: PowerProfilePersistence.available
            accessibleName: Translation.tr("Power mode")
            options: [{ value: PowerProfile.PowerSaver, label: Translation.tr("Saver") }, { value: PowerProfile.Balanced, label: Translation.tr("Balanced") }]
                .concat(PowerProfilePersistence.available && PowerProfiles.hasPerformanceProfile ? [{ value: PowerProfile.Performance, label: Translation.tr("Performance") }] : [])
            current: PowerProfilePersistence.available ? PowerProfiles.profile : PowerProfile.Balanced
            onPicked: value => PowerProfiles.profile = value
        }
    }

    ListView {
        id: list
        visible: !root.ethernet && !root.battery
        x: -root.room
        y: Math.round(root.headRoom + (root.leveled ? volume.height + NihilStyle.s(10) : 0)) - root.room
        width: parent.width + root.room * 2
        height: parent.height - y + root.room - root.footHeight
        leftMargin: root.room
        rightMargin: root.room
        topMargin: root.room
        bottomMargin: root.room
        clip: true
        spacing: root.rowGap
        boundsBehavior: Flickable.StopAtBounds
        // Kept row by row: a scan that ends would build them all again, under whoever is typing a password.
        model: ScriptModel { values: root.rows }

        delegate: Loader {
            id: slot
            required property var modelData
            width: root.lane
            sourceComponent: root.wifi ? wifiRow : root.bluetooth ? deviceRow : root.vpn ? vpnRow : soundRow
            onLoaded: slot.item.entry = Qt.binding(() => slot.modelData)
        }
        footer: root.sound ? mixer : null
    }

    Component {
        id: mixer

        Column {
            width: root.lane
            topPadding: root.rows.length > 0 ? NihilStyle.s(12) : 0

            NText {
                visible: root.rows.length === 0
                width: parent.width
                height: NihilStyle.s(38)
                leftPadding: NihilStyle.s(4)
                text: Translation.tr("No devices")
                font.pixelSize: NihilStyle.textSmall
                color: NihilStyle.textTertiary
            }
            NButton { visible: root.page === "output"; width: parent.width; icon: "tune"; label: Translation.tr("Equalizer"); onClicked: { NihilState.dismiss(); EasyEffects.openWindow() } }
            NText {
                width: parent.width
                height: NihilStyle.s(28)
                leftPadding: NihilStyle.s(4)
                text: Translation.tr("Apps")
                font.pixelSize: NihilStyle.textCaption
                font.weight: Font.Medium
                color: NihilStyle.textSecondary
            }
            NText {
                visible: root.streams.length === 0
                width: parent.width
                height: NihilStyle.s(38)
                leftPadding: NihilStyle.s(4)
                text: root.page === "input" ? Translation.tr("No app is listening") : Translation.tr("No app is playing sound.")
                font.pixelSize: NihilStyle.textSmall
                color: NihilStyle.textTertiary
            }
            Repeater {
                model: ScriptModel { values: root.streams }

                Item {
                    id: stream

                    required property var modelData
                    readonly property bool muted: stream.modelData?.audio?.muted ?? false
                    readonly property string word: stream.modelData ? Audio.appNodeDisplayName(stream.modelData) : ""

                    width: parent.width
                    height: NihilStyle.s(38)

                    MouseArea {
                        id: mute
                        width: NihilStyle.s(32)
                        height: width
                        anchors.verticalCenter: parent.verticalCenter
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        activeFocusOnTab: true
                        Keys.onSpacePressed: mute.clicked(null)
                        Keys.onReturnPressed: mute.clicked(null)
                        Accessible.role: Accessible.Button
                        Accessible.name: stream.muted ? Translation.tr("Unmute %1").arg(stream.word) : Translation.tr("Mute %1").arg(stream.word)
                        onClicked: if (stream.modelData?.audio) stream.modelData.audio.muted = !stream.muted

                        Rectangle {
                            anchors.fill: parent
                            radius: width / 2
                            color: mute.containsMouse || mute.activeFocus ? NihilStyle.fillHover : "transparent"
                            Behavior on color { ColorAnimation { duration: NihilStyle.durationShort } }
                        }
                        Image {
                            anchors.centerIn: parent
                            width: NihilStyle.s(20)
                            height: width
                            sourceSize.width: width * 2
                            sourceSize.height: height * 2
                            asynchronous: true
                            fillMode: Image.PreserveAspectFit
                            source: stream.modelData ? MprisController.streamIconSource(stream.modelData, "audio-x-generic") : ""
                            opacity: stream.muted ? 0.4 : 1
                        }
                        NIcon {
                            visible: stream.muted
                            anchors.right: parent.right
                            anchors.bottom: parent.bottom
                            text: root.page === "input" ? "mic_off" : "volume_off"
                            size: NihilStyle.s(12)
                            color: NihilStyle.danger
                        }
                        NFocusRing { round: width / 2 }
                    }
                    NText {
                        id: appName
                        anchors.left: mute.right
                        anchors.leftMargin: NihilStyle.s(8)
                        anchors.verticalCenter: parent.verticalCenter
                        width: Math.round(parent.width * 0.4)
                        text: stream.word
                        font.pixelSize: NihilStyle.textSmall
                        color: stream.muted ? NihilStyle.textTertiary : NihilStyle.text
                    }
                    NRuler {
                        anchors.left: appName.right
                        anchors.leftMargin: NihilStyle.s(10)
                        anchors.right: parent.right
                        anchors.rightMargin: NihilStyle.s(4)
                        anchors.verticalCenter: parent.verticalCenter
                        height: NihilStyle.s(20)
                        name: stream.word
                        value: stream.muted ? 0 : Number(stream.modelData?.audio?.volume ?? 0) || 0
                        onMoved: value => { if (stream.modelData?.audio) stream.modelData.audio.volume = value }
                    }
                }
            }
        }
    }

    Column {
        anchors.horizontalCenter: list.horizontalCenter
        y: list.y + (list.height - height) / 2
        width: parent.width
        visible: list.visible && list.count === 0 && !root.sound
        spacing: NihilStyle.s(8)

        NIcon {
            id: waiting
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.searching ? "restart" : root.vpn ? "shield" : root.wifi ? "wifi_off" : root.bluetooth ? "bluetooth_disabled" : "speaker"
            size: NihilStyle.s(26)
            color: NihilStyle.textTertiary

            RotationAnimator on rotation {
                running: root.searching && waiting.visible
                from: 0
                to: 360
                duration: 1400
                loops: Animation.Infinite
            }
        }
        NText {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.Wrap
            color: NihilStyle.textSecondary
            text: root.vpn ? Translation.tr("No VPN yet. Import the .conf or .ovpn file your provider gives you, or install Tailscale.")
                : root.wifi ? (Network.wifiEnabled ? Translation.tr("Looking for networks") : Translation.tr("Wi-Fi is off"))
                : root.bluetooth ? (!root.adapter ? Translation.tr("No Bluetooth here")
                    : root.adapter.enabled ? Translation.tr("Looking for devices") : Translation.tr("Bluetooth is off"))
                : Translation.tr("No devices")
        }
    }

    Component {
        id: wifiRow

        Column {
            id: net

            property var entry: null
            readonly property Item line: netLine

            width: root.lane
            spacing: NihilStyle.s(2)

            NLine {
                id: netLine
                width: net.width
                height: root.rowHeight
                onWalked: by => root.walk(net, by)
                current: net.entry?.active ?? false
                glyph: "wifi"
                name: net.entry?.ssid ?? ""
                note: net.entry?.active ? Translation.tr("Connected")
                    : net.entry && Network.wifiConnectTarget === net.entry ? Translation.tr("Connecting…")
                    : net.entry?.isSecure ? Translation.tr("Locked") : Translation.tr("Open")
                onTapped: {
                    if (!net.entry)
                        return
                    if (net.entry.active)
                        Network.disconnectWifiNetwork()
                    else
                        Network.connectToWifiNetwork(net.entry)
                }
            }
            NField {
                id: pass
                visible: (net.entry?.askingPassword && !net.entry?.enterprise) ?? false
                width: net.width
                height: NihilStyle.s(40)
                glyph: "password"
                placeholder: Translation.tr("Password for %1").arg(net.entry?.ssid ?? "")
                echoMode: TextInput.Password
                onVisibleChanged: if (pass.visible) { root.askHeight = NihilStyle.s(44); pass.take() }
                onStepped: by => root.walk(net, by)
                onEntered: if (pass.text.length > 0) Network.changePassword(net.entry, pass.text)
            }
            Loader {
                active: (net.entry?.askingPassword && net.entry?.enterprise) ?? false
                visible: active
                width: net.width
                onHeightChanged: if (active && height > 0) {
                    root.askHeight = height + net.spacing
                    Qt.callLater(() => list.positionViewAtIndex(list.indexAt(root.room, net.mapToItem(list.contentItem, 0, root.rowHeight / 2).y), ListView.Beginning))
                }
                sourceComponent: SignInForm { network: net.entry; list: list }
            }
        }
    }

    Component {
        id: deviceRow

        NLine {
            id: device

            property var entry: null

            width: root.lane
            height: root.rowHeight
            onWalked: by => root.walk(device, by)
            current: device.entry?.connected ?? false
            glyph: "bluetooth"
            name: device.entry?.name || device.entry?.deviceName || device.entry?.address || ""
            note: device.entry?.connected
                ? (device.entry?.batteryAvailable
                    ? Translation.tr("Connected, %1%").arg(Math.round(device.entry.battery * 100))
                    : Translation.tr("Connected"))
                : device.entry?.paired ? Translation.tr("Paired") : Translation.tr("Tap to pair")
            onTapped: {
                if (!device.entry)
                    return
                if (device.entry.connected)
                    device.entry.disconnect()
                else if (device.entry.paired)
                    device.entry.connect()
                else
                    device.entry.pair()
            }
        }
    }

    Component {
        id: vpnRow

        NLine {
            id: tunnel

            property var entry: null

            width: root.lane
            height: root.rowHeight
            onWalked: by => root.walk(tunnel, by)
            current: tunnel.entry?.state === "on"
            glyph: tunnel.entry?.id === "tailscale" ? "hub" : "vpn_key"
            name: tunnel.entry?.name ?? ""
            note: tunnel.entry?.note ?? ""
            // A press connects it, leaves it, or gives up while it is still connecting.
            onTapped: Vpn.choose(tunnel.entry?.id ?? "")
        }
    }

    NButton {
        id: vpnKey
        visible: root.wifi
        anchors.bottom: parent.bottom
        width: parent.width
        icon: "shield"
        label: Translation.tr("VPN")
        onClicked: root.picked("vpn")
    }

    Column {
        id: vpnFoot
        visible: root.vpn
        anchors.bottom: parent.bottom
        width: parent.width
        spacing: NihilStyle.s(8)
        NText {
            visible: Vpn.errorText.length > 0
            width: parent.width
            leftPadding: NihilStyle.s(4)
            wrapMode: Text.Wrap
            maximumLineCount: 3
            text: Vpn.errorText
            font.pixelSize: NihilStyle.textSmall
            color: NihilStyle.danger
        }
        NButton {
            visible: Vpn.needsSecrets && Vpn.failed.length > 0
            width: parent.width
            label: Translation.tr("Type the password")
            onClicked: Vpn.askSecrets(Vpn.failed)
        }
        NButton {
            visible: Vpn.needsTailscaleOperator
            width: parent.width
            label: Translation.tr("Let me control Tailscale")
            onClicked: Vpn.fixTailscaleOperator()
        }
        NButton {
            visible: Vpn.hasNmcli
            width: parent.width
            label: Translation.tr("Import a file…")
            onClicked: Vpn.chooseProfileFile()
        }
    }

    Component {
        id: soundRow

        NLine {
            id: node

            property var entry: null
            readonly property var inUse: root.page === "output" ? (Audio.rawSink ?? Audio.sink) : Audio.source

            width: root.lane
            height: root.rowHeight
            onWalked: by => root.walk(node, by)
            current: !!node.entry && !!node.inUse && node.entry.id === node.inUse.id
            glyph: root.page === "input" ? "mic"
                : String(node.entry?.name ?? "").includes("bluez") ? "headphones" : "speaker"
            name: Audio.friendlyDeviceName(node.entry)
            onTapped: {
                if (!node.entry)
                    return
                if (root.page === "output")
                    Audio.setDefaultSink(node.entry)
                else
                    Audio.setDefaultSource(node.entry)
            }
        }
    }
}
