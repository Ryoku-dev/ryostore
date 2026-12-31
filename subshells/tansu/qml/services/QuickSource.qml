import Quickshell
import Quickshell.Io
import QtQuick
import shell.services as Ryoku
import "."
import "../modules/common/functions/QuickTiles.js" as QT
import "../modules/common"
import Ryoku.Ui.Singletons

// Ryoku adapter for upstream's QuickSource: what the phone's Quick screen (and
// the Settings tiles that share it) shows and does, read from and handed to
// Ryoku's own services instead of nmcli / bluetoothctl / wpctl / pactl /
// brightnessctl / ddcutil / hyprsunset / systemd-inhibit:
//
//   Wi-Fi / Ethernet   Ryoku.Network            (the daemon's NetworkManager view)
//   Bluetooth          Ryoku.BluetoothPower, BluetoothDiscovery, BtLink
//   Speaker / Mic      Ryoku.Audio              (PipeWire, devices and app streams)
//   Brightness         Ryoku.Devices            (the backlight, or DDC on a monitor)
//   Night Light        Ryoku.Nightlight
//   Keep Awake, Notifications (do not disturb)   Ryoku.Flags
//   Power profile      Ryoku.PowerProfiles
//   Screen Snip        Ryoku.Capture; Color Picker  ryoku-cmd-color-picker
//   Power menu         Ryoku.SessionActions
//
// Nothing here polls. `active` (the panel is up, or the Settings show tiles)
// claims the live samplers Ryoku shares (network throughput, display probes)
// and lets them go again when it turns false.
//
// WARP, Music Recognition and Anti-Flashbang have no portable Ryoku backend,
// so a saved layout drops them and addTile() refuses them.
Scope {
    id: root

    property bool active: false

    // Which monitor Brightness controls (shell.qml binds the panel's screen).
    property var targetScreen: null

    onActiveChanged: {
        Ryoku.Network.setTrafficActive("tansu-quick", root.active)
        if (root.active) {
            Ryoku.Devices.startProbes("tansu-quick")
            root.refreshBrightness()
        } else {
            Ryoku.Devices.stopProbes("tansu-quick")
            root.stopBluetoothScan()
            // Closing the panel ends edit mode, so it never reopens half-edited.
            root.editing = false
        }
    }

    onTargetScreenChanged: root.refreshBrightness()

    Component.onDestruction: {
        Ryoku.Network.setTrafficActive("tansu-quick", false)
        Ryoku.Devices.stopProbes("tansu-quick")
        root.stopBluetoothScan()
    }

    // ===== what the panel shows =====
    readonly property string userName: Ryoku.Session.user
    readonly property string hostName: Ryoku.Session.host

    readonly property bool wifiOn: Ryoku.Network.wifiRadio
    readonly property string wifiName: Ryoku.Network.wifiConnectivity === "Connected" ? Ryoku.Network.activeSsid : ""
    readonly property string ethernetName: Ryoku.Network.kind === "ethernet" ? "Ethernet" : ""

    // The first tile shows Ethernet only while there's a wired connection
    // and Wi-Fi isn't connected; otherwise it's the Wi-Fi tile.
    readonly property string networkKind: ethernetName !== "" && wifiName === "" ? "ethernet" : "wifi"
    readonly property bool networkOn: networkKind === "ethernet" ? true : wifiOn
    readonly property string networkDetail: {
        if (networkKind === "ethernet")
            return ethernetName
        if (!wifiOn)
            return "OFF"
        return wifiName !== "" ? wifiName : "Not connected"
    }

    readonly property bool bluetoothOn: Ryoku.BluetoothPower.enabled
    readonly property var btDeviceList: root.bluetoothOn ? Ryoku.BluetoothPower.devices : []
    readonly property string bluetoothDevice: {
        for (let i = 0; i < root.btDeviceList.length; i++) {
            if (root.btDeviceList[i].connected)
                return Ryoku.BtLink.label(root.btDeviceList[i])
        }
        return ""
    }
    readonly property string bluetoothDetail: bluetoothOn ? (bluetoothDevice !== "" ? bluetoothDevice : "ON") : "OFF"

    // ON means "not muted", matching how the tiles read.
    readonly property var sinkAudio: Ryoku.Audio.sink ? Ryoku.Audio.sink.audio : null
    readonly property var sourceAudio: Ryoku.Audio.source ? Ryoku.Audio.source.audio : null
    readonly property bool speakerOn: root.sinkAudio ? !root.sinkAudio.muted : false
    readonly property bool microphoneOn: root.sourceAudio ? !root.sourceAudio.muted : false
    // Ryoku's audio boost lets the speaker reach 150%; without it it stops at 100%.
    readonly property real speakerVolumeMax: Ryoku.Config.audio?.boost === true ? 150 : 100
    // 0-speakerVolumeMax; the microphone stays 0-100.
    readonly property real speakerVolume: root.sinkAudio ? Math.min(root.speakerVolumeMax, Math.round(root.sinkAudio.volume * 100)) : 0
    readonly property real microphoneVolume: root.sourceAudio ? Math.round(root.sourceAudio.volume * 100) : 0

    // ===== brightness =====
    // Ryoku's DDC monitors as upstream's entries: { name: connector, busNum }.
    readonly property var ddcMonitors: (Ryoku.Devices.ddcMonitors || []).map(m => ({ name: String(m.label), busNum: String(m.bus) }))
    readonly property bool ddcDetected: Ryoku.Devices.displaysProbed

    // The target screen's DDC bus, "" for the laptop panel (the backlight).
    readonly property string brightnessBus: {
        const name = root.targetScreen ? String(root.targetScreen.name || "") : ""
        const hit = root.ddcMonitors.find(m => m.name === name)
        return hit ? hit.busNum : ""
    }
    readonly property bool brightnessDdc: root.brightnessBus !== ""
    readonly property int brightnessRawMax: 100

    // 0-100 on the target screen; 100 while a monitor has not answered yet.
    readonly property real brightness: {
        if (root.brightnessDdc) {
            const level = Ryoku.Devices.ddcLevels[root.brightnessBus]
            return typeof level === "number" ? level : 100
        }
        return Ryoku.Devices.backlightAvailable ? Ryoku.Devices.backlightPct : 100
    }

    function refreshBrightness() {
        if (root.active && root.brightnessDdc)
            Ryoku.Devices.readBrightness(root.brightnessBus)
    }

    onBrightnessBusChanged: root.refreshBrightness()

    function setBrightness(percent) {
        const p = Math.max(1, Math.min(100, Math.round(percent)))
        if (root.brightnessDdc)
            Ryoku.Devices.setBrightness(root.brightnessBus, p)
        else
            Ryoku.Devices.setBacklight(p)
    }

    // Upstream's software gamma (hyprsunset) has no Ryoku counterpart: the screen
    // stays at full gamma.
    readonly property real gamma: 100
    readonly property real gammaMin: 10

    function setGamma(percent) {
    }

    // ===== Keep Awake / Notifications =====
    // Ryoku's Keep Awake is one switch that lasts until it is turned off, so it
    // reads as upstream's "always"; a "session" pick turns the same switch on.
    readonly property bool keepAwakeOn: Ryoku.Flags.keepAwake
    readonly property string keepAwakeMode: Ryoku.Flags.keepAwake ? "always" : "off"

    function setKeepAwake(mode) {
        Ryoku.Flags.keepAwake = mode !== "off"
    }

    function toggleKeepAwake() {
        Ryoku.Flags.keepAwake = !Ryoku.Flags.keepAwake
    }

    // The Notifications tile: OFF is Ryoku's do-not-disturb (shared with the rest
    // of the shell, and remembered by Ryoku across restarts).
    readonly property bool notificationsOn: !Ryoku.Flags.dnd

    function toggleNotifications() {
        Ryoku.Flags.dnd = !Ryoku.Flags.dnd
    }

    property bool editing: false

    function toggleEditing() {
        editing = !editing
    }

    // ===== Night Light =====
    readonly property bool nightLightOn: Ryoku.Nightlight.on
    readonly property int nightLightTemperature: Ryoku.Nightlight.temperature
    readonly property int nightLightMinKelvin: 2500
    readonly property int nightLightMaxKelvin: 6000
    // Ryoku's schedule follows sunset to sunrise ("sun") or the hours set in Hub's
    // Displays page ("clock"); either counts as Automatic.
    readonly property bool nightLightAuto: Ryoku.Nightlight.schedule !== "off"
    readonly property int nightLightAutoFrom: 20
    readonly property int nightLightAutoTo: 6

    function toggleNightLight() {
        Ryoku.Nightlight.toggle()
    }

    function setNightLight(on) {
        Ryoku.Nightlight.setEnabled(on === true, Ryoku.Nightlight.temperature)
    }

    // The Night Light card's intensity slider. Dragging it also switches Night
    // Light on, so you see the warmth you're picking.
    function setNightLightTemperature(kelvin) {
        const k = Math.max(root.nightLightMinKelvin, Math.min(root.nightLightMaxKelvin, Math.round(kelvin)))
        if (k >= root.nightLightMaxKelvin) {
            Ryoku.Nightlight.setEnabled(false)
            return
        }
        Ryoku.Nightlight.setEnabled(true, k)
    }

    function setNightLightAuto(on) {
        Ryoku.Nightlight.setSchedule(on === true)
    }

    // Set hours are kept by Ryoku: they are picked on Hub's Displays page.
    function setNightLightSchedule(from, to) {
        Quickshell.execDetached(["ryoku-shell", "hub", "open", "displays"])
    }

    // ===== Game Mode / Dark Mode / Power Profile =====
    readonly property bool gameModeOn: GameModeService.enabled

    function toggleGameMode() {
        GameModeService.toggle()
    }

    readonly property bool darkModeOn: ThemeService.dark
    readonly property string darkModeName: ThemeService.mode

    function toggleDarkMode() {
        ThemeService.cycleModeAndSystem()
    }

    readonly property string powerProfileName: Ryoku.PowerProfiles.profile === "power-saver" ? "saver"
        : (Ryoku.PowerProfiles.profile === "performance" ? "performance" : "balanced")

    // power-saver -> balanced -> performance (when the machine has it) -> power-saver.
    function cyclePowerProfile() {
        const list = Ryoku.PowerProfiles.profiles
        if (list.length === 0)
            return
        const p = Ryoku.PowerProfiles.profile
        let next = "power-saver"
        if (p === "power-saver")
            next = "balanced"
        else if (p === "balanced")
            next = list.indexOf("performance") >= 0 ? "performance" : "power-saver"
        if (list.indexOf(next) >= 0)
            Ryoku.PowerProfiles.setProfile(next)
    }

    // Easy Effects is sampled only while its tile is visible. Starting it is
    // an explicit user action; stopping uses the daemon's PID-safe signal.
    property var effectsProcesses: []
    property bool effectsReady: false
    property bool effectsBusy: false
    property int effectsGeneration: 0
    readonly property bool effectsWanted: active && indexOfTile("easyEffects") >= 0
    readonly property bool easyEffectsOn: effectsProcesses.length > 0
    onEffectsWantedChanged: {
        effectsGeneration++
        effectsReady = false
        if (effectsWanted) refreshEasyEffects()
        else effectsProcesses = []
    }
    function refreshEasyEffects() {
        if (!effectsWanted) return
        var generation = effectsGeneration
        Bus.call("processes.find", {name: "easyeffects"}, function(ok, result) {
            if (!root.effectsWanted || generation !== root.effectsGeneration) return
            root.effectsReady = ok === true
            root.effectsProcesses = ok && result ? result : []
        })
    }
    Timer {
        interval: 2000
        repeat: true
        running: root.effectsWanted
        onTriggered: root.refreshEasyEffects()
    }
    Timer {
        id: effectsRefresh
        interval: 900
        onTriggered: { root.effectsBusy = false; root.refreshEasyEffects() }
    }
    function toggleEasyEffects() {
        if (effectsBusy) return
        if (!effectsReady) {
            Quickshell.execDetached(["notify-send", "Easy Effects", "Process service unavailable"])
            return
        }
        effectsBusy = true
        if (!easyEffectsOn) {
            Quickshell.execDetached(["sh", "-c",
                "if command -v easyeffects >/dev/null 2>&1; then exec easyeffects --hide-window --service-mode; " +
                "elif command -v flatpak >/dev/null 2>&1 && flatpak info com.github.wwmm.easyeffects >/dev/null 2>&1; then exec flatpak run com.github.wwmm.easyeffects --gapplication-service; " +
                "else notify-send 'Easy Effects' 'Easy Effects is not installed'; fi"])
        } else {
            for (var i = 0; i < effectsProcesses.length; i++) {
                var process = effectsProcesses[i]
                Bus.call("processes.signal", {pid: process.pid, startTime: String(process.startTime), signal: "TERM"},
                    function(ok, result, error) {
                        if (!ok) Quickshell.execDetached(["notify-send", "Easy Effects", error || "Could not stop Easy Effects"])
                    })
            }
        }
        effectsRefresh.restart()
    }

    // ===== buttons with no Ryoku backend =====
    readonly property bool warpOn: false
    readonly property bool warpConnecting: false
    readonly property bool warpInstalled: false
    readonly property bool keyboardOn: KeyboardService.running
    readonly property bool musicListening: false
    readonly property bool antiFlashbangOn: false
    readonly property int antiFlashbangLevel: 0
    readonly property var unsupportedTiles: ["warp", "musicRecognition", "antiFlashbang"]

    function toggleWarp() {
    }

    function toggleKeyboard() {
        KeyboardService.toggle()
    }

    function toggleMusicRecognition() {
    }

    function toggleAntiFlashbang() {
    }

    // Screen Snip and Color Picker are one-shots. QuickPanel.qml closes the panel
    // first; the wait lets its drop-away animation finish so it isn't in the
    // picture (or under the picker).
    property string pendingTileAction: ""

    function runTileAction(id) {
        if (id !== "screenSnip" && id !== "colorPicker")
            return
        root.pendingTileAction = id
        tileActionDelay.restart()
    }

    Timer {
        id: tileActionDelay
        interval: 600
        onTriggered: {
            const id = root.pendingTileAction
            root.pendingTileAction = ""
            if (id === "screenSnip")
                Ryoku.Capture.shoot("region")
            else if (id === "colorPicker")
                Quickshell.execDetached(["ryoku-cmd-color-picker"])
        }
    }

    // ===== button layout =====
    property var tiles: QT.defaultTiles
    // Most buttons a row may hold, 1-5 (edit mode's Columns setting).
    property int tileColumns: QT.defaultColumns

    function supported(list) {
        return list.filter(t => root.unsupportedTiles.indexOf(t.id) < 0)
    }

    // Desktop presets (services/DesktopPresetService.qml) save and wear the
    // button layout.
    function reportTiles() {
        DesktopPresetService.noteQuickTiles(root.tiles, root.tileColumns)
    }

    onTilesChanged: root.reportTiles()
    onTileColumnsChanged: root.reportTiles()
    Component.onCompleted: root.reportTiles()

    Connections {
        target: DesktopPresetService

        function onQuickTilesRequested(list, columns) {
            const c = QT.clampColumns(parseInt(columns, 10))
            const clean = QT.sanitize(root.supported(list.map(t => ({ id: t.id, size: t.size }))), c)
            root.tileColumns = c
            root.setTiles(clean)
        }
    }

    function setTiles(list) {
        tiles = list
        const args = ["sh", root.tilesScript, "save", "@columns", String(root.tileColumns)]
        for (const t of list) {
            args.push(t.id)
            args.push(t.size)
        }
        Quickshell.execDetached(args)
    }

    // Fewer columns make the grid taller, so going down is refused when the
    // buttons wouldn't fit under the panel's row limit.
    function setTileColumns(columns) {
        const c = QT.clampColumns(columns)
        if (c === tileColumns || !QT.fits(tiles, c))
            return
        tileColumns = c
        setTiles(tiles)
    }

    function indexOfTile(id) {
        return tiles.findIndex(t => t.id === id)
    }

    // Move the button at `from` so it ends up at position `to`.
    function moveTile(from, to) {
        if (from < 0 || from >= tiles.length || to < 0 || to >= tiles.length || from === to)
            return
        const list = tiles.slice()
        const [t] = list.splice(from, 1)
        list.splice(to, 0, t)
        setTiles(list)
    }

    // Small -> big -> long -> small, skipping a size that wouldn't fit.
    function resizeTile(index) {
        if (index < 0 || index >= tiles.length)
            return
        const size = QT.nextSize(tiles, index, tileColumns)
        if (size === tiles[index].size)
            return
        const list = tiles.map(t => ({ id: t.id, size: t.size }))
        list[index].size = size
        setTiles(list)
    }

    function removeTile(index) {
        if (index < 0 || index >= tiles.length)
            return
        const list = tiles.slice()
        list.splice(index, 1)
        setTiles(list)
    }

    // New buttons join the end, small. Ignored if it's already there, isn't a
    // real button (or has nothing behind it here), or there's no room left.
    function addTile(id) {
        if (QT.catalog.indexOf(id) < 0 || root.unsupportedTiles.indexOf(id) >= 0 || indexOfTile(id) >= 0)
            return
        const list = tiles.concat([{ id: id, size: "small" }])
        if (!QT.fits(list, tileColumns))
            return
        setTiles(list)
    }

    readonly property string tilesScript: Directories.script("state/qp-tiles-state.sh")

    // Runs once, at startup: the saved button layout. Nothing saved yet keeps
    // the default; a saved-but-empty panel is just "#v2" and "-".
    Process {
        running: true
        command: ["sh", root.tilesScript, "load"]
        stdout: StdioCollector {
            onStreamFinished: {
                const lines = text.split("\n").filter(l => l.trim() !== "")
                if (lines.length === 0 || lines[0].trim() !== "#v2")
                    return
                const list = []
                let columns = QT.defaultColumns
                for (const line of lines.slice(1)) {
                    const parts = line.split("\t")
                    if (parts.length < 2)
                        continue
                    if (parts[0] === "@columns")
                        columns = QT.clampColumns(parseInt(parts[1], 10))
                    else
                        list.push({ id: parts[0], size: parts[1].trim() })
                }
                root.tileColumns = columns
                root.tiles = QT.sanitize(root.supported(list), columns)
            }
        }
    }

    // ===== toggles =====
    function refresh() {
        root.refreshBrightness()
    }

    function toggleNetwork() {
        Ryoku.Network.setWifiEnabled(!Ryoku.Network.wifiRadio)
    }

    function toggleBluetooth() {
        Ryoku.BluetoothPower.toggle()
    }

    function toggleSpeaker() {
        if (root.sinkAudio)
            root.sinkAudio.muted = !root.sinkAudio.muted
    }

    function toggleMicrophone() {
        if (root.sourceAudio)
            root.sourceAudio.muted = !root.sourceAudio.muted
    }

    function setSpeakerVolume(percent) {
        if (root.sinkAudio)
            Ryoku.Audio.setNodeVolume(Ryoku.Audio.sink, Math.max(0, Math.min(root.speakerVolumeMax, percent)) / 100)
    }

    function setMicrophoneVolume(percent) {
        if (root.sourceAudio)
            root.sourceAudio.volume = Math.max(0, Math.min(1, percent / 100))
    }

    // ===== network speed =====
    // Bytes per second, from Ryoku's shared sampler (claimed while `active`).
    readonly property real downloadBps: root.active ? Ryoku.Network.downBps : 0
    readonly property real uploadBps: root.active ? Ryoku.Network.upBps : 0

    // ===== Wi-Fi network list =====
    // [{ssid, signal, secured, connected}], strongest first, the joined one on top.
    readonly property var wifiNetworks: {
        const list = Ryoku.Network.accessPoints || []
        const seen = {}
        const out = []
        for (let i = 0; i < list.length; i++) {
            const ap = list[i]
            if (!ap || !ap.ssid)
                continue
            const sec = String(ap.security || "").toLowerCase()
            const e = {
                ssid: String(ap.ssid),
                signal: Number(ap.strength || 0),
                secured: !(sec === "" || sec === "none" || sec === "open"),
                connected: ap.active === true
            }
            const prev = seen[e.ssid]
            if (prev && (prev.connected || prev.signal >= e.signal))
                continue
            seen[e.ssid] = e
        }
        for (const k in seen)
            out.push(seen[k])
        out.sort((a, b) => (b.connected - a.connected) || (b.signal - a.signal))
        return out
    }
    property bool wifiScanning: false
    // True only while a "Scan" button click's own scan is in flight.
    property bool wifiManualScanning: false
    property bool networkDialogOpen: false
    property string wifiConnectingSsid: ""
    property string wifiConnectError: ""
    property int wifiConnectCall: -1

    function scanWifi(forceRescan, manual) {
        root.wifiScanning = true
        root.wifiManualScanning = manual === true
        Ryoku.Network.refresh()
        wifiScanDone.restart()
    }

    // The daemon's scan answers through the access point list; the spinner gives
    // it a few seconds.
    Timer {
        id: wifiScanDone
        interval: 4000
        onTriggered: {
            root.wifiScanning = false
            root.wifiManualScanning = false
        }
    }

    function connectWifi(ssid, password) {
        root.wifiConnectingSsid = ssid
        root.wifiConnectError = ""
        root.wifiConnectCall = Ryoku.Network.connectWifi(ssid, password || "")
    }

    function disconnectWifi(ssid) {
        Ryoku.Network.disconnectWifi()
    }

    Connections {
        target: Ryoku.Network
        function onReplied(id, ok, error) {
            if (id !== root.wifiConnectCall)
                return
            root.wifiConnectCall = -1
            root.wifiConnectingSsid = ""
            if (!ok)
                root.wifiConnectError = error !== "" ? error : "Couldn't connect"
        }
    }

    function openNetworkSettings() {
        Quickshell.execDetached(["ryoku-shell", "hub", "open", "wifi"])
    }

    // ===== Bluetooth device list =====
    // [{address, name, connected, battery}], connected first, then paired, by name.
    readonly property var bluetoothDevices: {
        const list = root.btDeviceList
        const out = []
        for (let i = 0; i < list.length; i++) {
            const d = list[i]
            if (!d || !d.address)
                continue
            out.push({
                address: String(d.address),
                name: Ryoku.BtLink.label(d),
                connected: d.connected === true,
                paired: d.paired === true,
                battery: Ryoku.BtLink.batteryLevel(d),
                icon: String(d.icon || "")
            })
        }
        out.sort((a, b) => (b.connected - a.connected) || (b.paired - a.paired) || a.name.localeCompare(b.name))
        return out
    }
    // The battery popup counts itself in here; Ryoku's device list is live, so nothing has to poll.
    property int bluetoothBatteryWatchers: 0
    property bool bluetoothScanning: false
    property bool bluetoothManualScanning: false
    property bool bluetoothDialogOpen: false
    property string bluetoothConnectingAddress: ""
    property string bluetoothConnectError: ""

    function openBluetoothSettings() {
        Quickshell.execDetached(["ryoku-shell", "hub", "open", "bluetooth"])
    }

    function deviceFor(address) {
        const list = root.btDeviceList
        for (let i = 0; i < list.length; i++) {
            if (list[i].address === address)
                return list[i]
        }
        return null
    }

    // A scan runs for a few seconds, through Ryoku's shared discovery claim.
    function scanBluetooth(manual) {
        if (!root.bluetoothOn)
            return
        root.bluetoothScanning = true
        root.bluetoothManualScanning = manual === true
        Ryoku.BluetoothDiscovery.setDiscovering("tansu-quick", Ryoku.BluetoothPower.adapter, true)
        btScanDone.restart()
    }

    function stopBluetoothScan() {
        btScanDone.stop()
        root.bluetoothScanning = false
        root.bluetoothManualScanning = false
        Ryoku.BluetoothDiscovery.setDiscovering("tansu-quick", Ryoku.BluetoothPower.adapter, false)
    }

    Timer {
        id: btScanDone
        interval: 12000
        onTriggered: root.stopBluetoothScan()
    }

    // Pairing and connecting go through Ryoku's shared helper.
    function connectBluetoothDevice(address) {
        root.bluetoothConnectingAddress = address
        root.bluetoothConnectError = ""
        Quickshell.execDetached(Ryoku.BtLink.linkCommand(address))
        btConnectDone.restart()
    }

    function disconnectBluetoothDevice(address) {
        const d = root.deviceFor(address)
        if (d)
            d.disconnect()
    }

    // The link helper does not answer here: the device list shows whether it
    // connected; after a while the spinner stops and says so if it did not.
    Timer {
        id: btConnectDone
        interval: 12000
        onTriggered: {
            const d = root.deviceFor(root.bluetoothConnectingAddress)
            if (!d || !d.connected)
                root.bluetoothConnectError = "Couldn't connect"
            root.bluetoothConnectingAddress = ""
        }
    }

    onBluetoothDevicesChanged: {
        if (root.bluetoothConnectingAddress === "")
            return
        const d = root.deviceFor(root.bluetoothConnectingAddress)
        if (d && d.connected) {
            btConnectDone.stop()
            root.bluetoothConnectingAddress = ""
        }
    }

    // ===== audio devices and app streams =====
    readonly property var speakerDevices: Ryoku.Audio.outputs.filter(n => Ryoku.Audio.alive(n)).map(n => ({
        id: String(n.name), name: Ryoku.Audio.nodeLabel(n), active: n === Ryoku.Audio.sink
    }))
    readonly property var microphoneDevices: Ryoku.Audio.inputs.filter(n => Ryoku.Audio.alive(n)).map(n => ({
        id: String(n.name), name: Ryoku.Audio.nodeLabel(n), active: n === Ryoku.Audio.source
    }))
    readonly property var speakerStreams: Ryoku.Audio.streams.filter(n => Ryoku.Audio.alive(n)).map(n => root.streamEntry(n))
    readonly property var microphoneStreams: Ryoku.Audio.captureStreams.filter(n => Ryoku.Audio.alive(n)).map(n => root.streamEntry(n))
    // Ryoku keeps these lists live, so there is never a scan to wait for.
    readonly property bool audioDevicesScanning: false
    property bool audioDevicesManualScanning: false
    property string audioDeviceSelectingId: ""
    // The volume mixer is open (QuickPanel.qml sets it).
    property bool audioMixerActive: false

    function streamEntry(n) {
        return {
            id: String(n.id),
            name: Ryoku.Audio.streamName(n),
            volume: n.audio ? Math.round(n.audio.volume * 100) : 0,
            muted: n.audio ? n.audio.muted === true : false,
            corked: n.audio ? n.audio.corked === true : false
        }
    }

    function scanAudioDevices(manual) {
        root.audioDevicesManualScanning = false
    }

    function setDefaultSink(id) {
        const n = Ryoku.Audio.outputs.find(x => Ryoku.Audio.alive(x) && String(x.name) === String(id))
        if (n)
            Ryoku.Audio.setOutput(n)
    }

    function setDefaultSource(id) {
        const n = Ryoku.Audio.inputs.find(x => Ryoku.Audio.alive(x) && String(x.name) === String(id))
        if (n)
            Ryoku.Audio.setInput(n)
    }

    function nodeFor(kind, id) {
        const list = kind === "microphone" ? Ryoku.Audio.captureStreams : Ryoku.Audio.streams
        return list.find(x => Ryoku.Audio.alive(x) && String(x.id) === String(id)) || null
    }

    // Volumes are written straight to PipeWire, so a drag needs no holding back.
    function beginStreamDrag(kind, id) {
    }

    function endStreamDrag(kind, id) {
    }

    function setStreamVolume(kind, id, value) {
        const n = root.nodeFor(kind, id)
        if (n && n.audio)
            n.audio.volume = Math.max(0, Math.min(1.5, value / 100))
    }

    function setStreamMuted(kind, id, muted) {
        const n = root.nodeFor(kind, id)
        if (n && n.audio)
            n.audio.muted = muted === true
    }

    // ===== Power menu actions =====
    // Ryoku's session actions: init-system agnostic, and lock / sleep go through
    // the shell's fail-closed lock first.
    function powerOff() {
        Ryoku.SessionActions.run("shutdown")
    }

    function reboot() {
        Ryoku.SessionActions.run("reboot")
    }

    function logout() {
        Ryoku.SessionActions.run("logout")
    }

    function lock() {
        Ryoku.SessionActions.run("lock")
    }

    // Ryoku suspends after locking, so the machine wakes on the lock screen.
    function sleep() {
        Ryoku.SessionActions.run("suspend")
    }

    // Ryoku has no hibernate action; the machine sleeps instead (locked first).
    function hibernate() {
        Ryoku.SessionActions.run("suspend")
    }

    function lockThen(action) {
        Ryoku.SessionActions.run(action === "sleep" || action === "hibernate" ? "suspend" : "lock")
    }

    // Ryoku has no firmware-setup reboot: a plain reboot (enter the setup screen
    // from the boot menu).
    function firmwareReboot() {
        Ryoku.SessionActions.run("reboot")
    }

    function openSystemMonitor() {
        Quickshell.execDetached(["ryoku-shell", "hub", "open", "performance"])
    }
}
