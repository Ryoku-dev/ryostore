import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower
import Ryoku.Ui.Singletons
import shell.services
import "styles"
import "lib/format.js" as Format
import "lib/calendar.js" as Calendar
import "lib/phone.js" as Phone
import "lib/tray.js" as TrayList
import "lib/battery.js" as Batteries
import "lib/system.js" as System
import "lib/workspaces.js" as Spaces

// All the data one monitor's bar shows and everything it can do, read from the
// shell's services and the window manager facade. The views read only this, so
// the tests can stand in for the services.
//
// Whatever costs something (sampling, commands, scans) runs only while a view
// has claimed it with watch(), and not while the bar is hidden.
Item {
    id: root

    property var screen: null
    readonly property string screenName: root.screen ? String(root.screen.name || "") : ""
    // the window manager facade and the process spawner, as properties so a
    // test can replace them
    property var wm: Wm
    property var spawn: Spawn

    // ── visibility ──────────────────────────────────────────────────────
    readonly property var slice: root.screen ? ShellState.forScreen(root.screen) : null
    readonly property bool revealed: root.slice ? root.slice.barRevealed : true
    readonly property bool covered: root.screenName !== "" && root.wm.outputHasFullscreen(root.screenName)
    // the Super+Escape panel shows over a hidden bar or a full screen window
    property bool alwaysLive: false
    readonly property bool live: root.alwaysLive || (root.revealed && !root.covered)

    // ── claims ──────────────────────────────────────────────────────────
    property var claims: ({})
    function watch(topic, on) {
        const next = Object.assign({}, root.claims);
        next[topic] = Math.max(0, (next[topic] || 0) + (on ? 1 : -1));
        root.claims = next;
    }
    function watched(topic) { return root.live && (root.claims[topic] || 0) > 0; }

    // ── clock ───────────────────────────────────────────────────────────
    property var fixedNow: null
    readonly property var now: root.fixedNow !== null ? root.fixedNow : clock.date
    readonly property bool is24h: TimeFormat.is24h
    SystemClock { id: clock; precision: SystemClock.Minutes }

    // ── workspaces and windows ──────────────────────────────────────────
    // empty workspaces are shown up to this number
    property int workspaceCount: 5
    readonly property var workspaces: Spaces.slots(root.wm.workspaces, root.screenName, root.workspaceCount)
    readonly property var activeWorkspace: Spaces.active(root.workspaces)

    function focusWorkspace(id) { root.wm.focusWorkspace(id); }
    function stepWorkspace(step) {
        const next = Spaces.neighbour(root.workspaces, step);
        if (next && !next.active)
            root.wm.focusWorkspace(next.id);
    }

    function appEntry(appId) {
        return appId ? DesktopEntries.heuristicLookup(String(appId)) : null;
    }
    function describe(w) {
        if (!w)
            return null;
        const entry = root.appEntry(w.appId);
        const name = entry && entry.name ? String(entry.name) : String(w.appId || w.title || "");
        return {
            id: String(w.id), appId: String(w.appId || ""), name: name,
            title: String(w.title || ""), detail: System.subtitle(w.title, name),
            icon: entry && entry.icon ? String(entry.icon) : "",
            workspace: String(w.workspace || ""), floating: w.floating === true,
            x: w.x || 0, y: w.y || 0, width: w.width || 0, height: w.height || 0,
            fullscreen: !!(w.toplevel && w.toplevel.fullscreen),
            canFullscreen: !!w.toplevel
        };
    }

    // The windows on this monitor's shown workspace.
    readonly property var windows: {
        const ws = root.activeWorkspace;
        const all = root.wm.windows || [];
        if (!ws)
            return [];
        return all.filter(w => String(w.workspace) === ws.id || String(w.workspace) === ws.name)
            .map(root.describe);
    }
    // The focused window when it is on this monitor; otherwise the one this
    // monitor's workspace focused last.
    readonly property var activeWindow: {
        const focused = root.wm.focusedWindow;
        if (focused && root.windows.some(w => w.id === String(focused.id)))
            return root.windows.find(w => w.id === String(focused.id));
        const ws = root.activeWorkspace;
        const order = (root.wm.windows || []).filter(w => ws
                && (String(w.workspace) === ws.id || String(w.workspace) === ws.name))
            .sort((a, b) => (a.focusOrder < 0 ? 1e9 : a.focusOrder) - (b.focusOrder < 0 ? 1e9 : b.focusOrder));
        return order.length > 0 ? root.describe(order[0]) : null;
    }
    function windowsOn(id) {
        const ws = root.workspaces.find(w => w.id === id);
        return (root.wm.windows || []).filter(w => String(w.workspace) === id
                || (ws && String(w.workspace) === ws.name))
            .map(root.describe);
    }
    readonly property bool canFloat: !!(root.wm.caps && root.wm.caps.windowFloat)
    readonly property rect screenRect: root.screen
        ? Qt.rect(root.screen.x || 0, root.screen.y || 0, root.screen.width, root.screen.height)
        : Qt.rect(0, 0, 0, 0)

    function rawWindow(id) {
        return (root.wm.windows || []).find(w => String(w.id) === String(id)) || null;
    }
    function focusWindow(id) { root.wm.focusWindow(id); }
    function toggleFloat(id) { root.wm.floatWindow(id); }
    function toggleFullscreen(id) {
        const w = root.rawWindow(id);
        if (w && w.toplevel)
            w.toplevel.fullscreen = !w.toplevel.fullscreen;
    }
    function moveWindow(id, workspace) { root.wm.moveWindowToWorkspace(id, workspace); }
    function closeWindow(id) { root.wm.closeWindow(id); }

    // ── media ───────────────────────────────────────────────────────────
    // the shell's pick, or the source the user fixed
    readonly property var player: MediaSource.player
    readonly property bool mediaPresent: MediaSource.present
    readonly property bool playing: MediaSource.playing
    readonly property var mediaSources: MediaSource.options
    readonly property bool severalSources: MediaSource.several
    readonly property string mediaSource: MediaSource.selected
    function selectMediaSource(key) { MediaSource.select(key); }
    readonly property string trackTitle: root.player ? String(root.player.trackTitle || "") : ""
    readonly property string trackArtist: root.player ? String(root.player.trackArtist || "") : ""
    readonly property string trackAlbum: root.player ? String(root.player.trackAlbum || "") : ""
    readonly property string trackArt: root.player ? String(root.player.trackArtUrl || "") : ""
    readonly property string playerName: root.player ? String(root.player.identity || "") : ""
    readonly property real trackLength: root.player && root.player.length > 0 ? root.player.length : 0
    readonly property real trackPosition: root.player ? Math.max(0, Math.min(root.player.position || 0,
        root.trackLength > 0 ? root.trackLength : Infinity)) : 0
    readonly property bool canSeek: !!(root.player && root.player.canSeek && root.trackLength > 0)
    readonly property bool canNext: !!(root.player && root.player.canGoNext)
    readonly property bool canPrevious: !!(root.player && root.player.canGoPrevious)
    readonly property bool playerHasVolume: !!(root.player && root.player.volumeSupported)
    readonly property real mediaVolume: root.playerHasVolume ? root.player.volume : root.volume

    function playPause() { MediaSource.toggle(); }
    function nextTrack() { if (root.canNext) root.player.next(); }
    function previousTrack() { if (root.canPrevious) root.player.previous(); }
    function seek(fraction) {
        if (root.canSeek)
            root.player.position = Format.clamp01(fraction) * root.trackLength;
    }
    function setMediaVolume(value) {
        if (!root.playerHasVolume)
            root.setVolume(value);
        else if (root.player.canControl !== false)
            root.player.volume = Format.clamp01(value);
    }
    // the position of a player does not announce itself
    Timer {
        interval: 1000
        repeat: true
        running: root.watched("position") && root.playing
        triggeredOnStart: true
        onTriggered: if (root.player) root.player.positionChanged()
    }

    // ── processor, memory ───────────────────────────────────────────────
    readonly property real cpu: Format.clamp01(Sysinfo.cpu)
    readonly property real memory: Format.clamp01(Sysinfo.mem)
    readonly property real memoryUsed: Sysinfo.memUsedGiB
    readonly property real memoryTotal: Sysinfo.memTotalGiB
    readonly property bool hasTemperature: Sysinfo.hasTemp
    readonly property real temperature: Sysinfo.tempC
    property var cpuHistory: []
    property var memoryHistory: []
    readonly property bool sampling: root.watched("stats") || root.watched("processes")
    onSamplingChanged: Sysinfo.setActive(root, root.sampling)
    Timer {
        interval: 1500
        repeat: true
        running: root.sampling
        onTriggered: {
            root.cpuHistory = Format.push(root.cpuHistory, root.cpu, 40);
            root.memoryHistory = Format.push(root.memoryHistory, root.memory, 40);
        }
    }

    property real uptime: 0
    property int cores: 1
    property var processes: []
    property bool measured: false
    property var topCommand: ["env", "LC_ALL=C", "top", "-b", "-n", "2", "-d", "1", "-w", "256"]
    FileView {
        id: uptimeFile
        path: "/proc/uptime"
        printErrors: false
        onLoaded: root.uptime = parseFloat(uptimeFile.text()) || 0
    }
    FileView {
        id: cpuFile
        path: "/proc/cpuinfo"
        blockLoading: true
        printErrors: false
    }
    Timer {
        interval: 3000
        repeat: true
        running: root.watched("processes")
        triggeredOnStart: true
        onTriggered: {
            uptimeFile.reload();
            if (!topProcess.running)
                topProcess.running = true;
        }
    }
    Process {
        id: topProcess
        command: root.topCommand
        stdout: StdioCollector {
            onStreamFinished: {
                root.cores = System.cores(cpuFile.text());
                root.processes = System.processes(text, root.cores, 3);
                root.measured = true;
            }
        }
    }

    // ── weather ─────────────────────────────────────────────────────────
    readonly property bool weatherAvailable: Weather.available
    readonly property int temperatureNow: Weather.tempNow
    readonly property int weatherCode: Weather.current ? Weather.current.code : -1
    readonly property string city: String(Weather.city || "")
    // the next days, today left out
    readonly property var forecast: (Weather.daily || []).slice(1, 5).map((d, i) => ({
        date: Format.dayAfter(root.now, i + 1), high: Math.round(d.hi), low: Math.round(d.lo), code: d.code
    }))

    // the next days, today included
    readonly property var week: (Weather.daily || []).slice(0, 5).map((d, i) => ({
        date: Format.dayAfter(root.now, i), high: Math.round(d.hi), low: Math.round(d.lo), code: d.code
    }))

    // ── calendar: Ryoku's own events and holidays ───────────────────────
    readonly property var events: Events.events
    function eventsOn(key) { return Events.forDate(key); }
    function addEvent(key, line) { return Events.addEntry(key, line); }
    function removeEvent(id) { Events.remove(id); }
    // "YYYY-MM-DD" to [{ date, name }]
    readonly property var holidays: Holidays.byDate
    function wantHolidays(years) { Holidays.configure("", years); }

    // ── phone: KDE Connect ──────────────────────────────────────────────
    property var phone: Phone.empty()
    readonly property var phoneDevice: Phone.current(root.phone)
    readonly property var phoneDevices: Phone.paired(root.phone)
    readonly property var phoneRequest: Phone.pairRequest(root.phone)
    property var phoneCommand: ["bash", decodeURIComponent(
        String(Qt.resolvedUrl("bin/kde-poll.sh")).replace("file://", ""))]
    property var fileCommand: ["zenity", "--file-selection", "--multiple", "--separator=\n"]
    property string phonePick: ""
    // the file just handed to KDE Connect, shown for a moment
    property string phoneSent: ""

    FileView {
        id: pickFile
        path: root.stateHome + "/yu-panda/kde-device"
        blockLoading: true
        printErrors: false
        onLoaded: root.phonePick = pickFile.text().trim()
    }
    Process { running: true; command: ["mkdir", "-p", root.stateHome + "/yu-panda"] }
    function phoneRefresh() {
        phoneProcess.running = false;
        phoneProcess.command = root.phoneCommand.concat([root.phonePick]);
        phoneProcess.running = true;
    }
    Timer {
        interval: root.watched("phonePanel") ? 3000 : 15000
        repeat: true
        running: root.watched("phone") || root.watched("phonePanel")
        triggeredOnStart: true
        onTriggered: if (!phoneProcess.running) root.phoneRefresh()
    }
    Process {
        id: phoneProcess
        stdout: StdioCollector { onStreamFinished: root.phone = Phone.parse(text) }
    }
    function phoneSelect(id) {
        root.phonePick = id;
        pickFile.setText(id);
        root.phoneRefresh();
    }
    function phoneCli(extra) {
        const d = root.phoneDevice;
        if (d && d.reachable)
            root.spawn.run(["kdeconnect-cli", "--device", d.id].concat(extra));
    }
    function phoneRing() { root.phoneCli(["--ring"]); }
    function phonePing() { root.phoneCli(["--ping"]); }
    function phoneClipboard() { root.phoneCli(["--send-clipboard"]); }
    // paths or URLs, one command each: no shell, so any file name is safe
    function phoneShare(files) {
        const d = root.phoneDevice;
        if (!d || !d.reachable || files.length === 0)
            return;
        files.forEach(f => root.phoneCli(["--share", String(f)]));
        root.phoneSent = files.length === 1 ? Phone.fileName(files[0]) : String(files.length);
        sentTimer.restart();
    }
    Timer { id: sentTimer; interval: 5000; onTriggered: root.phoneSent = "" }
    // the chooser outlives the panel that asked for it
    function phoneChooseFiles() {
        if (!chooser.running) {
            chooser.command = root.fileCommand;
            chooser.running = true;
        }
    }
    Process {
        id: chooser
        stdout: StdioCollector { onStreamFinished: root.phoneShare(text.split("\n").filter(f => f.length > 0)) }
    }
    function phoneBus(id, path, iface, method) {
        if (Phone.validId(id))
            root.spawn.run(["busctl", "--user", "call", "org.kde.kdeconnect",
                "/modules/kdeconnect/devices/" + id + path, "org.kde.kdeconnect.device" + iface, method]);
    }
    function phoneBrowse() {
        const d = root.phoneDevice;
        if (d && d.reachable)
            root.phoneBus(d.id, "/sftp", ".sftp", "startBrowsing");
    }
    function phoneDismiss(key) {
        const d = root.phoneDevice;
        if (!d || !Phone.validId(key))
            return;
        root.phoneBus(d.id, "/notifications/" + key, ".notifications.notification", "dismiss");
        root.phone = Object.assign({}, root.phone,
            { notifications: root.phone.notifications.filter(n => n.id !== key) });
    }
    function phoneClearAll() {
        root.phone.notifications.filter(n => n.dismissable).forEach(n => root.phoneDismiss(n.id));
    }
    function phoneAnswer(id, accept) {
        root.phoneBus(id, "", "", accept ? "acceptPairing" : "cancelPairing");
    }
    function phoneSearch() {
        root.spawn.run(["kdeconnect-cli", "--refresh"]);
        root.phoneRefresh();
    }
    function phoneApp() { root.spawn.run(["kdeconnect-app"]); }

    // ── system tray: Ryoku's own service ────────────────────────────────
    readonly property var trayItems: Tray.items
    function trayEntry(service) { return TrayList.find(root.trayItems, service); }
    function trayActivate(service) { Tray.activate(service, 0, 0); }
    function trayContextMenu(service) { Tray.contextMenu(service, 0, 0); }
    function trayScroll(service, direction) { Tray.scroll(service, direction * 120, "vertical"); }
    function trayAboutToShow(service) { Tray.aboutToShow(service); }
    function trayMenuEvent(service, id) { Tray.menuEvent(service, id); }

    // ── sound ───────────────────────────────────────────────────────────
    readonly property var sink: Audio.sink
    readonly property var source: Audio.source
    readonly property bool hasOutput: !!(root.sink && root.sink.audio)
    readonly property bool hasInput: !!(root.source && root.source.audio)
    readonly property real volume: root.hasOutput ? root.sink.audio.volume : 0
    readonly property bool muted: root.hasOutput && root.sink.audio.muted
    readonly property real micVolume: root.hasInput ? root.source.audio.volume : 0
    readonly property bool micMuted: root.hasInput && root.source.audio.muted
    readonly property bool allMuted: (root.hasOutput || root.hasInput)
        && (!root.hasOutput || root.muted) && (!root.hasInput || root.micMuted)

    function describeNode(node, current) {
        const props = node.properties || ({});
        const bluetooth = Audio.isBluez(node);
        return {
            key: String(node.name || ""), name: String(Audio.nodeLabel(node)), bluetooth: bluetooth,
            detail: bluetooth ? "" : String(props["device.profile.description"] || ""),
            kind: String(Audio.nodeIcon(node)),
            current: !!(current && current.name === node.name)
        };
    }
    readonly property var outputs: (Audio.outputs || []).filter(n => Audio.alive(n))
        .map(n => root.describeNode(n, root.sink))
    readonly property var inputs: (Audio.inputs || []).filter(n => Audio.alive(n))
        .map(n => root.describeNode(n, root.source))

    function setLevel(node, value) {
        if (!node || !node.audio)
            return;
        const v = Format.clamp01(value);
        if (v > 0)
            node.audio.muted = false;
        node.audio.volume = v;
    }
    function setVolume(value) { root.setLevel(root.sink, value); }
    function setMicVolume(value) { root.setLevel(root.source, value); }
    function setOutput(key) { Audio.setOutput((Audio.outputs || []).find(n => n.name === key)); }
    function setInput(key) { Audio.setInput((Audio.inputs || []).find(n => n.name === key)); }
    function toggleMuteAll() {
        const mute = !root.allMuted;
        if (root.hasOutput)
            root.sink.audio.muted = mute;
        if (root.hasInput)
            root.source.audio.muted = mute;
    }

    // ── batteries: the laptop's and the wireless devices', from UPower ───
    property var powerDevices: UPower.devices ? UPower.devices.values : []
    // "all", "laptop" or "wireless"
    property string batteryScope: "all"
    readonly property var batteries: root.allBatteries.filter(b => root.batteryScope === "all"
        || b.laptop === (root.batteryScope === "laptop"))
    readonly property var allBatteries: Batteries.list((root.powerDevices || []).map(d => ({
        kind: d.kind !== undefined ? d.kind : UPowerDeviceType.toString(d.type), name: String(d.model || ""),
        level: d.percentage, present: d.isPresent !== false, laptop: d.isLaptopBattery === true,
        charging: d.state === UPowerDeviceState.Charging
    })))

    // ── brightness: the laptop panel and the monitors that answer DDC ───
    // The monitors are asked only while a view wants them, or for a moment
    // after the wheel.
    QtObject { id: lightOwner }
    Timer { id: lightLinger; interval: 4000 }
    readonly property bool lightWanted: root.watched("brightness") || lightLinger.running
    onLightWantedChanged: {
        if (root.lightWanted) {
            Devices.startProbes(lightOwner);
            root.readLights();
        } else {
            Devices.stopProbes(lightOwner);
            root.lightSteps = 0;
        }
    }
    function readLights() { (Devices.ddcMonitors || []).forEach(m => Devices.readBrightness(m.bus)); }
    Connections {
        target: Devices
        function onDdcMonitorsChanged() { if (root.lightWanted) root.readLights(); }
    }
    function modelOf(connector) {
        const found = Array.from(Quickshell.screens).find(s => s.name === connector);
        return found ? String(found.model || "") : "";
    }
    readonly property bool lightsProbed: Devices.displaysProbed
    // value 0 to 1, or -1 while the monitor has not answered
    readonly property var lights: {
        const list = [];
        if (Devices.backlightAvailable)
            list.push({ key: "panel", connector: "", name: "", failed: false,
                value: Devices.backlightPct / 100 });
        (Devices.ddcMonitors || []).forEach(m => {
            const level = Devices.ddcLevels[m.bus];
            list.push({ key: String(m.bus), connector: String(m.label), name: root.modelOf(m.label),
                failed: level === undefined && Devices.ddcSettled[m.bus] === true,
                value: level === undefined ? -1 : level / 100 });
        });
        return list;
    }
    // this monitor's own; a laptop panel or the only screen otherwise
    readonly property var ownLight: root.lights.find(l => l.connector === root.screenName)
        || root.lights.find(l => l.key === "panel") || (root.lights.length === 1 ? root.lights[0] : null)
    // never fully dark
    function setBrightness(key, value) {
        const percent = Math.max(5, Math.min(100, Math.round(value * 100)));
        if (key === "panel")
            Devices.setBacklight(percent);
        else
            Devices.setBrightness(key, percent);
    }
    // wheel notches wait for the first answer of the monitor
    property int lightSteps: 0
    function stepBrightness(direction) {
        lightLinger.restart();
        root.lightSteps += direction;
        root.applySteps();
    }
    function applySteps() {
        const light = root.ownLight;
        const steps = root.lightSteps;
        if (steps === 0 || !light || light.value < 0)
            return;
        root.lightSteps = 0;
        root.setBrightness(light.key, light.value + steps * 0.05);
    }
    // later, so the new level is not written while the list is still changing
    onOwnLightChanged: Qt.callLater(root.applySteps)

    // ── the desktop's switches: Ryoku's own ─────────────────────────────
    readonly property bool nightOn: Nightlight.on
    readonly property int nightKelvin: Nightlight.temperature
    function toggleNight() { Nightlight.toggle(); }
    function setNightKelvin(kelvin) { Nightlight.setTemperature(kelvin); }
    readonly property bool keepAwake: Flags.keepAwake
    function setKeepAwake(on) { Flags.keepAwake = on; }
    readonly property bool gameMode: Flags.gameMode
    function setGameMode(on) { Flags.gameMode = on; }
    // the tool of the Print key, once the menu has left the screen
    property var captureCommand: ["ryoku-cmd-ryoshot"]
    Timer {
        id: shutter
        interval: 450
        onTriggered: root.spawn.run(root.captureCommand)
    }
    function captureArea() { shutter.restart(); }
    function openHub() { root.spawn.run(["ryoku-shell", "settings"]); }

    // ── bluetooth ───────────────────────────────────────────────────────
    readonly property bool bluetoothAvailable: BluetoothPower.available
    readonly property bool bluetoothEnabled: BluetoothPower.enabled
    readonly property bool scanning: BluetoothPower.scanning
    property string pairing: ""
    readonly property var devices: {
        const list = root.bluetoothEnabled ? Array.from(BluetoothPower.devices) : [];
        return list.filter(d => d && (d.paired || d.bonded || d.connected || (root.scanning && d.name)))
            .map(d => ({
                key: String(d.address), name: String(BtLink.label(d)), connected: d.connected === true,
                paired: d.paired === true || d.bonded === true, battery: BtLink.batteryLevel(d),
                kind: String(BtLink.glyphFor(d)),
                busy: root.pairing === String(d.address)
                    || (d.state !== undefined && d.pairing === true)
            }))
            .sort((a, b) => (b.connected - a.connected) || (b.paired - a.paired) || a.name.localeCompare(b.name));
    }
    function setBluetooth(on) { BluetoothPower.setEnabled(on); }
    function useDevice(key) {
        const d = Array.from(BluetoothPower.devices).find(x => x && String(x.address) === key);
        if (!d)
            return;
        if (d.connected)
            d.disconnect();
        else if (d.paired || d.bonded)
            d.connect();
        else if (!pairProcess.running) {
            root.pairing = key;
            pairProcess.command = BtLink.linkCommand(key);
            pairProcess.running = true;
        }
    }
    Process {
        id: pairProcess
        onExited: root.pairing = ""
    }
    function setScanning(on) { BluetoothDiscovery.setDiscovering(root, BluetoothPower.adapter, on); }

    // ── network ─────────────────────────────────────────────────────────
    readonly property string networkKind: Network.kind
    readonly property bool wifiPresent: Network.wifiPresent
    readonly property bool wifiEnabled: Network.wifiRadio
    readonly property string ssid: Network.activeSsid
    readonly property real signalStrength: Network.level
    readonly property var accessPoints: root.wifiEnabled
        ? System.networks(Network.accessPoints, root.ssid, 3) : []
    property string address: ""
    property var routeCommand: ["ip", "-j", "-4", "route", "get", "1.1.1.1"]
    readonly property real downRate: Network.downBps
    readonly property real upRate: Network.upBps
    // a claim of its own, so it does not release the processor sampling
    QtObject { id: trafficOwner }
    readonly property bool trafficWanted: root.watched("traffic")
    onTrafficWantedChanged: {
        Network.setTrafficActive(trafficOwner, root.trafficWanted);
        if (root.trafficWanted) {
            routeProcess.running = true;
            if (root.wifiPresent && root.wifiEnabled)
                Network.refresh();
        }
    }
    Process {
        id: routeProcess
        command: root.routeCommand
        stdout: StdioCollector { onStreamFinished: root.address = System.route(text).address }
    }
    function setWifi(on) { Network.setWifiEnabled(on); }
    // a saved or open network joins at once; one that needs a password goes to
    // the Hub, which asks for it
    function joinNetwork(ssid) {
        const p = root.accessPoints.find(a => a.ssid === ssid);
        if (!p)
            return false;
        if (p.needsPassword) {
            root.openNetworkSettings();
            return false;
        }
        Network.connectWifi(p.ssid, "", p.bssid, false);
        return true;
    }
    function openNetworkSettings() { root.spawn.run(["ryoku-shell", "hub", "open", "connections"]); }

    // ── notifications ───────────────────────────────────────────────────
    readonly property var notifications: Notifs.history.map(n => ({
        key: n.id, app: String(n.appName || ""), summary: String(n.summary || ""),
        body: String(n.body || "").replace(/<[^>]*>/g, ""),
        time: Notifs.arrivalMs[n.id] || 0, icon: String(n.image || n.appIcon || "")
    }))
    readonly property bool dnd: Flags.dnd
    function setDnd(on) { Flags.dnd = on; }
    function dismiss(key) { Notifs.dismiss(Notifs.history.find(n => n.id === key)); }
    function clearNotifications() { Notifs.clearAll(); }

    // ── session ─────────────────────────────────────────────────────────
    readonly property string user: Session.user
    Timer {
        interval: 30000
        repeat: true
        running: root.watched("uptime")
        triggeredOnStart: true
        onTriggered: uptimeFile.reload()
    }
    function session(action) { SessionActions.run(action); }

    // ── apps ────────────────────────────────────────────────────────────
    readonly property string home: Quickshell.env("HOME") || ""
    readonly property string stateHome: Quickshell.env("XDG_STATE_HOME") || (root.home + "/.local/state")
    property var yuUsage: ({})
    property var ryokuUsage: ({})
    // read only while the launcher panel is open
    FileView {
        id: yuFile
        path: root.watched("apps") ? root.stateHome + "/yu-panda/launcher-usage.json" : ""
        printErrors: false
        onLoaded: root.yuUsage = System.counts(yuFile.text())
    }
    FileView {
        id: ryokuFile
        path: root.watched("apps") ? root.stateHome + "/ryoku/launcher-usage.json" : ""
        printErrors: false
        onLoaded: root.ryokuUsage = System.counts(ryokuFile.text())
    }
    readonly property var topApps: !root.watched("apps") ? [] : System.mostUsed(
        DesktopEntries.applications.values.filter(e => !e.noDisplay)
            .map(e => ({ id: String(e.id), name: String(e.name || ""), icon: String(e.icon || "") })),
        [root.yuUsage, root.ryokuUsage], 4)

    function entryById(id) {
        return DesktopEntries.applications.values.find(e => String(e.id) === id) || null;
    }
    function launchApp(id) {
        const entry = root.entryById(id);
        if (entry)
            AppLaunch.run(entry, null);
    }
    // hands the keyboard back after a pinned panel, as the shell's own panels do
    function restoreFocus() { ShellState.restoreFocus(); }
    function openLauncher() {
        if (root.slice)
            root.slice.launcherOpen = !root.slice.launcherOpen;
    }
    // Yu Settings: the copy that comes in this item's own app/ folder, or else the
    // menu entry that app/install-app.sh writes for a checkout of the repo
    readonly property string settingsId: "yu-panda"
    readonly property string appQml: Qt.resolvedUrl("app/shell.qml").toString().replace(/^file:\/\//, "")
    property bool bundledApp: false
    readonly property bool hasSettings: root.bundledApp || root.entryById(root.settingsId) !== null
    FileView {
        path: root.appQml
        printErrors: false
        onLoaded: root.bundledApp = true
    }
    Process {
        id: appLaunch
        command: ["qs", "-n", "-p", root.appQml]
    }
    // The app runs once (`qs -n`): launching it again does nothing, so a window
    // already open, perhaps on another workspace, is brought up instead.
    function openSettings() {
        const open = (root.wm.windows || []).find(w => String(w.appId) === "org.quickshell"
            && String(w.title) === "Yu Settings");
        if (open)
            root.wm.focusWindow(open.id);
        else if (root.bundledApp)
            appLaunch.running = true;
        else
            root.launchApp(root.settingsId);
    }

    // a claim made while this item was being built raises no change signal
    Component.onCompleted: if (root.sampling) Sysinfo.setActive(root, true)
    Component.onDestruction: {
        Sysinfo.setActive(root, false);
        Network.setTrafficActive(trafficOwner, false);
        BluetoothDiscovery.setDiscovering(root, BluetoothPower.adapter, false);
    }
}
