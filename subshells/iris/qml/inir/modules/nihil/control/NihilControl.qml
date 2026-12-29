pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Widgets
import inir
import inir.services
import inir.modules.common
import inir.modules.common.functions
import inir.modules.common.models.quickToggles
import inir.modules.nihil.style
import inir.modules.nihil.state

// Quick settings: the sound, microphone and screen dials across the top; under them Wi-Fi and Bluetooth, six round keys
// and what plays. What is on is solid in the accent. A radio's arrow, the name under a dial or a right click on it opens
// its list, in the controls' place in a panel of its own and beside them in the dashboard.
Item {
    id: root

    property var screen: null
    property bool open: false
    property string section: ""
    // Beside the controls a section is the list on show; in one column it takes their place.
    function land(): void {
        root.from = null
        root.page = root.narrow ? root.section : ""
        if (!root.narrow && ["wifi", "bluetooth", "vpn", "output", "input"].includes(root.section)) root.listed = root.section
    }
    onSectionChanged: if (root.open) root.land()
    onNarrowChanged: if (!root.narrow) root.page = ""

    // The list on show: "wifi", "bluetooth", "vpn", "output" or "input". Empty is the controls themselves.
    property string page: ""
    // What held the keys when a list opened: they go back to it when the list closes.
    property Item from: null
    onOpenChanged: { root.from = null; if (root.open) root.land() }
    function show(page: string): void {
        if (!root.narrow) {
            root.listed = page
            return
        }
        root.from = root.Window.activeFocusItem
        root.page = page
        lists.forceActiveFocus()
    }
    onPageChanged: {
        if (root.page.length > 0 || !root.from) return
        const back = root.from
        root.from = null
        Qt.callLater(() => back.forceActiveFocus())
    }

    // An individual panel: the controls in one column, and a list in their place. In the dashboard the list stands beside
    // them.
    property bool slim: false
    readonly property bool narrow: root.slim || root.width < NihilStyle.s(600)
    readonly property real side: NihilStyle.s(16)
    readonly property real column: root.narrow ? root.width - root.side * 2 : Math.round(NihilStyle.clamp((root.width - root.side * 3) * 0.56, NihilStyle.s(316), NihilStyle.s(430)))
    readonly property real idealWidth: root.page === "ethernet" || root.page === "battery" ? NihilStyle.s(300) : NihilStyle.s(348)
    readonly property real idealHeight: (root.page.length > 0 ? lists.idealHeight : controls.implicitHeight) + root.side * 2

    // The list beside the controls.
    property string listed: Network.wifiDevice ? "wifi" : BluetoothStatus.available ? "bluetooth" : "output"
    readonly property string listing: root.narrow ? root.page : root.listed
    readonly property var monitor: Brightness.getMonitorForScreen(root.screen)
    readonly property bool hasBrightness: Number.isFinite(root.monitor?.brightness)
    readonly property bool muted: Audio.sink?.audio?.muted ?? false
    // Airplane is every radio there is turned off; a PC with no radio has no airplane mode.
    readonly property bool radios: Network.wifiDevice || BluetoothStatus.available
    readonly property bool airplane: root.radios && !(Network.wifiDevice && Network.wifiEnabled)
        && !(BluetoothStatus.available && BluetoothStatus.enabled)
    readonly property var player: MprisController.activePlayer


    BluetoothToggle { id: bt }
    NetworkToggle { id: net }
    NightLightToggle { id: night }
    IdleInhibitorToggle { id: awake }
    PowerProfilesToggle { id: profile }
    ScreenSnipToggle { id: snip }
    ColorPickerToggle { id: picker }
    OnScreenKeyboardToggle { id: keyboard }
    GameModeToggle { id: game }

    function span(seconds: real): string {
        const minutes = Math.round(seconds / 60)
        const hours = Math.floor(minutes / 60)
        return hours > 0 ? Translation.tr("%1 h %2 min").arg(hours).arg(minutes % 60) : Translation.tr("%1 min").arg(minutes)
    }
    readonly property string machine: {
        // Without a battery there is nothing to tell here: the dashboard's side already says how long the machine is up.
        if (!Battery.available)
            return ""
        const share = Math.round(Battery.percentage * 100) + " %"
        const left = Battery.isCharging ? Battery.timeToFull : Battery.timeToEmpty
        if (!(left > 0))
            return Battery.isCharging ? Translation.tr("%1, charging").arg(share) : share
        return (Battery.isCharging ? Translation.tr("%1, full in %2") : Translation.tr("%1, %2 left")).arg(share).arg(root.span(left))
    }

    // A level's dial over the name of the device it goes to, which opens the list of the others.
    component Level: Column {
        id: level

        property string word: ""
        property string glyph: ""
        property real value: 0
        property bool keyed: true
        property string route: ""
        signal moved(real value)
        signal tapped()
        signal routed()

        spacing: NihilStyle.s(4)

        NDial {
            anchors.horizontalCenter: parent.horizontalCenter
            width: Math.round(Math.min(level.width, NihilStyle.s(96)))
            height: width
            word: level.word
            glyph: level.glyph
            value: level.value
            keyed: level.keyed
            onTapped: level.tapped()
            onMoved: value => level.moved(value)
            TapHandler {
                acceptedButtons: Qt.RightButton
                enabled: level.route.length > 0
                onTapped: level.routed()
            }
        }
        MouseArea {
            id: route
            anchors.horizontalCenter: parent.horizontalCenter
            width: Math.ceil(Math.min(level.width, routeName.implicitWidth + NihilStyle.s(level.route.length > 0 ? 30 : 16)))
            height: NihilStyle.s(24)
            enabled: level.route.length > 0
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            activeFocusOnTab: enabled
            Keys.onSpacePressed: level.routed()
            Keys.onReturnPressed: level.routed()
            Accessible.role: enabled ? Accessible.Button : Accessible.StaticText
            Accessible.name: level.route || level.word
            onClicked: level.routed()

            Rectangle {
                anchors.fill: parent
                radius: height / 2
                color: route.containsMouse || route.activeFocus ? NihilStyle.fillHover : "transparent"
                Behavior on color { ColorAnimation { duration: NihilStyle.durationShort } }
            }
            NText {
                id: routeName
                x: NihilStyle.s(8)
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - x - NihilStyle.s(level.route.length > 0 ? 22 : 8)
                text: level.route || level.word
                font.pixelSize: NihilStyle.textCaption
                color: route.containsMouse ? NihilStyle.text : NihilStyle.textSecondary
            }
            NIcon {
                visible: level.route.length > 0
                anchors.right: parent.right
                anchors.rightMargin: NihilStyle.s(6)
                anchors.verticalCenter: parent.verticalCenter
                text: "chevron_right"
                size: NihilStyle.s(12)
                color: routeName.color
            }
            NFocusRing { round: height / 2; gap: NihilStyle.s(1) }
        }
    }

    component Key: NKey {
        id: key

        // Arrows walk the grid, past the keys that do nothing here.
        function walk(by: int): void {
            const keys = key.parent.children
            let at = 0
            while (at < keys.length && keys[at] !== key) ++at
            for (at += by; at >= 0 && at < keys.length; at += by)
                if (keys[at].enabled && keys[at].visible) return keys[at].forceActiveFocus()
        }
        width: Math.floor(parent.width / 3)
        Keys.onLeftPressed: key.walk(-1)
        Keys.onRightPressed: key.walk(1)
        Keys.onUpPressed: key.walk(-key.parent.columns)
        Keys.onDownPressed: key.walk(key.parent.columns)
    }

    // A key over the cover, in the picture's own ink whatever the scheme.
    component Deck: MouseArea {
        id: deck

        property string glyph: ""
        property bool solid: false

        anchors.verticalCenter: parent.verticalCenter
        width: NihilStyle.s(deck.solid ? 40 : 32)
        height: width
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        activeFocusOnTab: true
        Keys.onSpacePressed: deck.clicked(null)
        Keys.onReturnPressed: deck.clicked(null)
        Accessible.role: Accessible.Button

        Rectangle {
            anchors.fill: parent
            radius: width / 2
            color: deck.solid ? media.ink : Qt.alpha(media.ink, deck.containsMouse ? 0.16 : 0)
            scale: deck.pressed ? 0.94 : 1
            Behavior on scale { NumberAnimation { duration: NihilStyle.durationShort } }
            Behavior on color { ColorAnimation { duration: NihilStyle.durationShort } }
        }
        NIcon {
            anchors.centerIn: parent
            text: deck.glyph
            size: NihilStyle.s(deck.solid ? 19 : 18)
            color: deck.solid ? media.shade : media.ink
        }
        NFocusRing { round: width / 2 }
    }

    // The list beside the controls, and the ways between lists over it.
    Rectangle {
        id: plate
        visible: !root.narrow
        x: root.side * 2 + root.column
        y: root.side
        width: root.width - x - root.side
        height: root.height - root.side * 2
        radius: NihilStyle.radiusCard
        color: NihilStyle.fill

        NSegmented {
            id: tabs
            x: NihilStyle.s(10)
            y: NihilStyle.s(10)
            width: parent.width - NihilStyle.s(20)
            height: NihilStyle.s(34)
            accessibleName: Translation.tr("Control")
            options: [
                ...(Network.wifiDevice ? [{ value: "wifi", label: Translation.tr("Wi-Fi") }] : []),
                ...(BluetoothStatus.available ? [{ value: "bluetooth", label: Translation.tr("Bluetooth") }] : []),
                ...(Vpn.available || root.listed === "vpn" ? [{ value: "vpn", label: Translation.tr("VPN") }] : []),
                { value: "output", label: Translation.tr("Output") },
                { value: "input", label: Translation.tr("Input") }
            ]
            current: root.listed
            onPicked: value => root.listed = value
        }
    }

    ControlList {
        id: lists
        x: root.narrow ? root.side : plate.x + NihilStyle.s(10)
        y: root.narrow ? root.side : plate.y + tabs.y + tabs.height + NihilStyle.s(10)
        width: root.narrow ? root.width - root.side * 2 : plate.width - NihilStyle.s(20)
        height: root.narrow ? root.height - root.side * 2 : plate.height - tabs.y - tabs.height - NihilStyle.s(20)
        visible: root.listing.length > 0
        page: root.listing
        direct: root.narrow && root.section.length > 0
        plain: !root.narrow
        active: root.open
        onPicked: page => { if (root.narrow) root.page = page; else root.listed = page }
        onBack: { if (root.narrow && root.page.length > 0 && root.section.length === 0) root.page = ""; else NihilState.dismiss() }
    }

    NScroller {
        x: root.narrow ? 0 : root.side
        width: root.narrow ? root.width : root.column
        height: root.height
        visible: root.page.length === 0
        sidePad: root.narrow ? root.side : 0
        topPad: root.side
        bottomPad: root.side
        Column {
            id: controls
            // With room to spare the parts stand further apart, so the column reaches down the page as its list does.
            readonly property int parts: 2 + (root.player ? 1 : 0) + (root.machine.length > 0 ? 1 : 0)
            readonly property real sum: levels.height + radios.height + keys.height + (root.player ? media.height : 0) + (root.machine.length > 0 ? foot.height : 0)
            width: parent.width
            spacing: root.narrow ? NihilStyle.s(14)
                : Math.floor(NihilStyle.clamp((root.height - root.side * 2 - controls.sum) / Math.max(1, controls.parts), NihilStyle.s(14), NihilStyle.s(34)))

            Row {
                id: levels
                readonly property int count: root.hasBrightness ? 3 : 2
                readonly property real slot: Math.floor((parent.width - spacing * (levels.count - 1)) / levels.count)
                width: parent.width
                spacing: NihilStyle.s(10)
                Level {
                    readonly property var device: Audio.rawSink ?? Audio.sink
                    width: levels.slot
                    word: Translation.tr("Sound")
                    glyph: root.muted ? "volume_off" : "volume_up"
                    value: root.muted ? 0 : Audio.value
                    route: device ? Audio.friendlyDeviceName(device) : Translation.tr("No output")
                    onTapped: if (Audio.sink?.audio) Audio.sink.audio.muted = !root.muted
                    onMoved: value => Audio.setSinkVolume(value)
                    onRouted: root.show("output")
                }
                Level {
                    width: levels.slot
                    word: Translation.tr("Microphone")
                    glyph: Audio.source?.audio?.muted ? "mic_off" : "mic"
                    value: Audio.source?.audio?.muted ? 0 : (Audio.source?.audio?.volume ?? 0)
                    route: Audio.source ? Audio.friendlyDeviceName(Audio.source) : Translation.tr("No input")
                    onTapped: if (Audio.source?.audio) Audio.source.audio.muted = !Audio.source.audio.muted
                    onMoved: value => { if (Audio.source?.audio) Audio.source.audio.volume = value }
                    onRouted: root.show("input")
                }
                Level {
                    visible: root.hasBrightness
                    width: levels.slot
                    word: Translation.tr("Brightness")
                    glyph: "light_mode"
                    keyed: false
                    value: root.monitor?.brightness ?? 0
                    onMoved: value => root.monitor?.setBrightness(Math.max(0.01, value))
                }
            }

            Flow {
                id: radios
                width: parent.width
                spacing: NihilStyle.spacing
                NTile {
                    // A PC on a cable with no Wi-Fi adapter shows its cable; a tap opens the network settings.
                    readonly property bool cable: Network.ethernet && !Network.wifiDevice
                    width: Math.floor((parent.width - parent.spacing) / 2)
                    glyph: cable ? "lan" : Network.wifiEnabled ? "wifi" : "wifi_off"
                    name: cable ? Translation.tr("Ethernet") : Translation.tr("Wi-Fi")
                    note: cable ? (Network.online ? Translation.tr("Connected") : Network.offlineReason)
                        : net.toggled ? (Network.networkName || Translation.tr("On")) : Translation.tr("Off")
                    on: cable || net.toggled
                    usable: cable || Network.wifiDevice
                    listed: !cable
                    onTapped: {
                        if (!cable) return net.mainAction()
                        NihilState.controlOpen = false
                        net.altAction()
                    }
                    onOpened: root.show("wifi")
                }
                NTile {
                    width: Math.floor((parent.width - parent.spacing) / 2)
                    glyph: bt.toggled ? "bluetooth" : "bluetooth_disabled"
                    name: Translation.tr("Bluetooth")
                    note: !bt.available ? Translation.tr("None")
                        : BluetoothStatus.connected ? BluetoothStatus.activeDeviceSummary(true)
                        : bt.toggled ? Translation.tr("On") : Translation.tr("Off")
                    on: bt.toggled
                    usable: bt.available
                    onTapped: bt.mainAction()
                    onOpened: root.show("bluetooth")
                }
                // Only where there is a VPN: the column keeps its shape for everybody else.
                NTile {
                    visible: Vpn.available
                    width: parent.width
                    glyph: Vpn.connected ? "shield_check" : "shield"
                    name: Translation.tr("VPN")
                    note: Vpn.summary
                    on: Vpn.connected
                    onTapped: Vpn.toggle()
                    onOpened: root.show("vpn")
                }
            }

            Grid {
                id: keys
                width: parent.width
                columns: 3
                rowSpacing: NihilStyle.s(10)
                Key {
                    glyph: "bedtime"
                    word: Translation.tr("Night")
                    on: night.toggled
                    onTapped: night.mainAction()
                }
                Key {
                    glyph: "bolt"
                    word: Translation.tr("Awake")
                    on: awake.toggled
                    onTapped: awake.mainAction()
                }
                Key {
                    glyph: "contrast"
                    word: Translation.tr("Dark")
                    on: NihilStyle.dark
                    onTapped: MaterialThemeLoader.setDarkMode(!NihilStyle.dark)
                }
                Key {
                    glyph: "flight"
                    word: Translation.tr("Airplane")
                    on: root.airplane
                    usable: root.radios
                    onTapped: {
                        if (root.airplane) {
                            Network.enableWifi(true)
                            return
                        }
                        Network.enableWifi(false)
                        if (Bluetooth.defaultAdapter)
                            Bluetooth.defaultAdapter.enabled = false
                    }
                }
                Key {
                    glyph: "leaf"
                    word: Translation.tr("Saver")
                    on: profile.toggled
                    usable: profile.available
                    onTapped: profile.mainAction()
                }
                Key {
                    glyph: "palette"
                    word: picker.name
                    onTapped: { NihilState.dismiss(); picker.mainAction() }
                }
                Key {
                    glyph: "keyboard"
                    word: Translation.tr("Keyboard")
                    on: keyboard.toggled
                    usable: (Config.options?.enabledPanels ?? []).includes("iiOnScreenKeyboard")
                    onTapped: { NihilState.dismiss(); keyboard.mainAction() }
                }
                Key {
                    glyph: "gamepad"
                    word: game.name
                    on: game.toggled
                    onTapped: game.mainAction()
                }
                Key {
                    glyph: "screenshot"
                    word: Translation.tr("Snip")
                    onTapped: {
                        NihilState.controlOpen = false
                        snip.mainAction()
                    }
                }
            }

            // What plays: its cover is the tile, darkened until the words read, with the round key; with no cover, a plate.
            ClippingRectangle {
                id: media
                readonly property bool art: cover.status === Image.Ready
                readonly property color ink: media.art ? NihilStyle.pictureInk : NihilStyle.text
                readonly property color shade: media.art ? NihilStyle.pictureShade : NihilStyle.background
                visible: !!root.player
                width: parent.width
                height: NihilStyle.s(root.narrow ? 68 : 92)
                radius: NihilStyle.radiusCard
                color: media.art ? NihilStyle.surface : NihilStyle.fill

                Image {
                    id: cover
                    anchors.fill: parent
                    asynchronous: true
                    sourceSize.width: parent.width
                    fillMode: Image.PreserveAspectCrop
                    source: root.open && root.page.length === 0 ? (root.player?.trackArtUrl ?? "") : ""
                }
                Rectangle {
                    anchors.fill: parent
                    visible: media.art
                    gradient: Gradient {
                        orientation: Gradient.Horizontal
                        GradientStop { position: 0; color: Qt.alpha(NihilStyle.pictureShade, 0.86) }
                        GradientStop { position: 1; color: Qt.alpha(NihilStyle.pictureShade, 0.42) }
                    }
                }
                Column {
                    anchors.left: parent.left
                    anchors.leftMargin: NihilStyle.s(16)
                    anchors.right: transport.left
                    anchors.rightMargin: NihilStyle.s(10)
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: NihilStyle.s(1)
                    NText {
                        width: parent.width
                        text: root.player?.trackTitle || root.player?.identity || Translation.tr("Unknown track")
                        font.weight: Font.DemiBold
                        color: media.ink
                    }
                    NText {
                        width: parent.width
                        visible: text.length > 0
                        text: root.player?.trackArtist ?? ""
                        font.pixelSize: NihilStyle.textSmall
                        color: Qt.alpha(media.ink, 0.7)
                    }
                }
                Row {
                    id: transport
                    anchors.right: parent.right
                    anchors.rightMargin: NihilStyle.s(12)
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: NihilStyle.s(4)
                    Deck {
                        glyph: "previous"
                        Accessible.name: Translation.tr("Previous")
                        onClicked: root.player?.previous()
                    }
                    Deck {
                        solid: true
                        glyph: root.player?.isPlaying ? "pause" : "play"
                        Accessible.name: root.player?.isPlaying ? Translation.tr("Pause") : Translation.tr("Play")
                        onClicked: root.player?.togglePlaying()
                    }
                    Deck {
                        glyph: "next"
                        Accessible.name: Translation.tr("Next")
                        onClicked: root.player?.next()
                    }
                }
            }

            // What the battery has left.
            Row {
                id: foot
                visible: root.machine.length > 0
                spacing: NihilStyle.s(8)
                leftPadding: NihilStyle.s(2)
                height: NihilStyle.s(20)
                NIcon {
                    anchors.verticalCenter: parent.verticalCenter
                    text: Battery.isCharging ? "battery_charging_full" : "battery_full"
                    size: NihilStyle.s(16)
                    color: Battery.isLowAndNotCharging ? NihilStyle.danger : NihilStyle.textSecondary
                }
                NText {
                    anchors.verticalCenter: parent.verticalCenter
                    width: Math.min(implicitWidth, controls.width - NihilStyle.s(28))
                    text: root.machine
                    font.pixelSize: NihilStyle.textSmall
                    color: NihilStyle.textSecondary
                }
            }
        }
    }
}
