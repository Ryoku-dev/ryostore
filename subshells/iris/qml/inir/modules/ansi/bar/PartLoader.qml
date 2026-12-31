pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import inir
import inir.services
import inir.services.deferred
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.ansi.style
import inir.modules.ansi.state
import inir.modules.ansi.modules
import "../modules/Skies.js" as Skies

// A part of a status line by its name. What each says is here; how it is drawn is BarPart's.
Loader {
    id: root
    required property string modelData
    property string output: ""
    property var screen: null
    property string edge: "top"
    property int level: 0
    property int room: 0
    property int up: 0              // what the line has over its letters
    readonly property var bar: Config.options?.ansi?.bar
    readonly property var spec: ModuleList.part(root.modelData)
    readonly property bool wanted: root.item?.wanted ?? false
    readonly property bool elastic: root.item?.elastic ?? false
    readonly property int cols: root.item?.cols ?? 0
    function colsAt(level: int): int { return root.item ? root.item.colsAt(level) : 0 }
    signal menu(var item, real at, var icons)

    function open(name: string): void {
        if (name.length === 0) return
        AnsiState.fromBar(name, root.output, root.mapToItem(null, root.width / 2, 0).x, root.edge)
    }
    visible: root.wanted
    sourceComponent: ({ logo: logo, workspaces: workspaces, title: title, windows: windows, clock: clock, media: media, spectrum: spectrum, cpu: cpu, memory: memory,
        temperature: temperature, disk: disk, network: network, bluetooth: bluetooth, volume: volume, brightness: brightness, battery: battery, weather: weather,
        notices: notices, todo: todo, timer: timer, keyboard: keyboard, updates: updates, uptime: uptime, tray: tray, controls: controls, power: power,
        speed: speed, gpu: gpu, lyrics: lyrics, privacy: privacy, record: record, awake: awake, scheme: scheme, caps: caps, vpn: vpn, launcher: launcher, release: release })[root.modelData]
        ?? (root.modelData.startsWith("cmd:") ? command : null)

    component Part: BarPart {
        partId: root.modelData
        label: ModuleList.partLabel(root.modelData)
        level: root.level
        room: root.room
        names: (root.bar?.names ?? "word") === "word"
        gauges: root.bar?.gauges ?? true
        open: AnsiState.isOpen(root.spec?.opens ?? "") && (AnsiState.output === root.output)
        // A part with an answer of its own replaces this one: a second `onUsed` would run beside it, and close what it opens.
        property var press: button => root.open(root.spec?.opens ?? "")
        onUsed: button => press(button)
    }
    // Things to press side by side in one part.
    component Pieces: Row { y: -root.up }
    component Piece: BarPiece { up: root.up }
    // Reads the machine while it is on the line.
    component Meter: Part {
        id: meter
        property real reading: 0
        gauge: meter.reading
        gaugeTone: Tui.heatOf(meter.reading)
        tone: meter.reading > 0.85 && Tui.heat ? Tui.red : Tui.fg
        value: Tui.padLeft(Math.round(meter.reading * 100), 2) + "%"
        Component.onCompleted: ResourceUsage.keepAlive(meter)
        Component.onDestruction: ResourceUsage.releaseKeepAlive(meter)
    }

    Component { id: logo; Part { value: String(root.bar?.mark || "Shima"); filled: true; strong: true; tone: Tui.accent
        press: button => root.open(button === Qt.RightButton ? "leader" : "board") } }
    Component { id: clock; Part {
        value: (root.bar?.date ?? true ? Tui.say(Translation.locale.toString(DateTime.clock.date, "ddd d MMM")) + "  " : "") + DateTime.timeDisplay
        strong: true
        press: button => root.open(button === Qt.RightButton ? "clock" : "calendar")
    } }
    Component { id: title; Part {
        id: named
        readonly property var win: (NiriService.windows ?? []).find(win => win.is_focused && win.workspace_id === named.space?.id) ?? null
        readonly property var space: (NiriService.allWorkspaces ?? []).find(space => space.output === root.output && space.is_active) ?? null
        wanted: value.length > 0
        elastic: true
        least: 10
        most: Math.max(10, Number(root.bar?.titleLength ?? 48))
        value: String(named.win?.title ?? "")
        tone: Tui.soft
    } }
    Component { id: workspaces; Part {
        id: spaces
        readonly property var all: (NiriService.allWorkspaces ?? []).filter(space => space.output === root.output && !MinimizedWindows.isStashWorkspace(space.id)).slice().sort((a, b) => a.idx - b.idx)
        // At most twelve, the ones round the current one.
        readonly property var shown: {
            const from = Math.max(0, Math.min(spaces.all.length - 12, spaces.all.findIndex(space => space.is_active) - 6))
            return spaces.all.slice(from, from + 12)
        }
        readonly property string kind: Tui.oneOf(root.bar?.workspaceStyle ?? "numbers", ["numbers", "names", "dots"])
        function wordOf(space: var): string { return spaces.kind === "names" && space.name ? String(space.name) : String(space.idx) }
        wanted: spaces.shown.length > 0
        own: spaces.shown.reduce((sum, space) => sum + (spaces.kind === "dots" ? (space.is_active ? 4 : 2) : spaces.wordOf(space).length + 2), 0)
        onTurned: by => {
            const at = spaces.all.findIndex(space => space.is_active)
            const next = spaces.all[Math.max(0, Math.min(spaces.all.length - 1, at - by))]
            if (next && !next.is_active) NiriService.switchToWorkspaceById(next.id)
        }
        Pieces {
            Repeater {
                model: spaces.shown
                Piece {
                    id: space
                    required property var modelData
                    readonly property bool here: modelData.is_active
                    width: (spaces.kind === "dots" ? (space.here ? 4 : 2) : spaces.wordOf(modelData).length + 2) * Tui.cw
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    onClicked: mouse => mouse.button === Qt.RightButton || space.here ? root.open("workspaces") : NiriService.switchToWorkspaceById(modelData.id)
                    Accessible.name: Translation.tr("Workspace %1").arg(spaces.wordOf(modelData))
                    Rectangle { anchors.fill: parent; visible: spaces.kind !== "dots"; color: space.here ? spaces.accent : space.containsMouse ? Tui.hover : "transparent" }
                    Rectangle {
                        visible: spaces.kind === "dots"
                        anchors.centerIn: parent
                        width: space.here ? Tui.cw * 3 : Tui.cw
                        height: Math.round(Tui.ch * 0.4)
                        color: space.here ? spaces.accent : space.containsMouse ? Tui.soft : Tui.line
                    }
                    TText { visible: spaces.kind !== "dots"; x: Tui.cw; elide: Text.ElideNone; say: spaces.wordOf(space.modelData); color: space.here ? Tui.inkOn(spaces.accent) : space.modelData.is_urgent ? Tui.yellow : Tui.soft; font.bold: space.here }
                }
            }
        }
    } }
    Component { id: windows; Part {
        id: tabs
        readonly property var space: (NiriService.allWorkspaces ?? []).find(space => space.output === root.output && space.is_active) ?? null
        readonly property var shown: (NiriService.windows ?? []).filter(win => win.workspace_id === tabs.space?.id)
        readonly property var words: tabs.shown.map((win, i) => (i + 1) + ":" + AppSearch.appName(win.app_id ?? "").toLowerCase() + (win.is_focused ? "*" : ""))
        wanted: tabs.shown.length > 0
        elastic: true
        least: 10
        most: 200
        own: tabs.words.reduce((sum, word) => sum + word.length + 2, 0)
        Pieces {
            clip: true
            width: tabs.width
            Repeater {
                model: tabs.shown
                Piece {
                    id: win
                    required property var modelData
                    required property int index
                    width: ((tabs.words[win.index] ?? "").length + 2) * Tui.cw
                    acceptedButtons: Qt.LeftButton | Qt.MiddleButton
                    onClicked: mouse => mouse.button === Qt.MiddleButton ? NiriService.closeWindow(modelData.id) : MinimizedWindows.reach(modelData.id)
                    Accessible.name: String(modelData.title ?? "")
                    Rectangle { anchors.fill: parent; color: win.modelData.is_focused ? Tui.cursorRow : win.containsMouse ? Tui.hover : "transparent" }
                    TText { x: Tui.cw; elide: Text.ElideNone; say: tabs.words[win.index] ?? ""; color: win.modelData.is_focused ? tabs.accent : Tui.soft; font.bold: win.modelData.is_focused }
                }
            }
        }
    } }
    Component { id: media; MediaPart {
        partId: root.modelData
        label: ModuleList.partLabel(root.modelData)
        level: root.level
        room: root.room
        up: root.up
        open: AnsiState.isOpen("media") && AnsiState.output === root.output
        onOpened: root.open("media")
    } }
    Component { id: spectrum; Part {
        wanted: sound.audioSignalActive
        own: 12
        CavaProcess { id: sound; active: true; sampleCount: 24 }
        TGraph { anchors.fill: parent; values: sound.points; most: Math.max(1, sound.normalizationCeiling); heat: false }
    } }
    Component { id: cpu; Meter { name: "cpu"; reading: ResourceUsage.cpuUsage } }
    Component { id: memory; Meter { name: "mem"; reading: ResourceUsage.memoryUsedPercentage } }
    Component { id: disk; Meter { name: "disk"; reading: ResourceUsage.diskUsedPercentage } }
    Component { id: temperature; Meter { name: "temp"; wanted: ResourceUsage.maxTemp > 0; reading: ResourceUsage.maxTemp / 100; gauge: -1; value: ResourceUsage.maxTemp + "°" } }
    Component { id: network; Part {
        name: "net"
        readonly property bool named: !Network.ethernet && Network.wifiEnabled && Network.networkName.length > 0
        value: Network.ethernet ? Tui.say("eth") : !Network.wifiEnabled ? Tui.say("off") : Network.networkName.length > 0 ? Network.networkName.slice(0, 14) : "--"
        gauge: Network.ethernet || !Network.wifiEnabled || !Network.active ? -1 : Network.active.strength / 100
        tone: !Network.ethernet && !named ? Tui.dim : Network.online ? Tui.fg : Tui.yellow
        press: button => button === Qt.LeftButton ? root.open("network") : Network.toggleWifi()
    } }
    Component { id: bluetooth; Part {
        wanted: BluetoothStatus.available
        name: "bt"
        value: !BluetoothStatus.enabled ? Tui.say("off") : BluetoothStatus.activeDeviceCount > 0 ? String(BluetoothStatus.firstActiveDevice?.name ?? BluetoothStatus.activeDeviceCount).slice(0, 14) : Tui.say("on")
        tone: BluetoothStatus.activeDeviceCount > 0 ? Tui.fg : Tui.dim
        press: button => button === Qt.LeftButton ? root.open("bluetooth") : BluetoothStatus.toggle()
    } }
    Component { id: volume; Part {
        readonly property bool muted: Audio.sink?.audio?.muted ?? false
        name: "vol"
        gauge: Audio.value
        gaugeTone: muted ? Tui.dim : Tui.accent
        value: muted ? Tui.say("mute") : Tui.padLeft(Math.round(Audio.value * 100), 2) + "%"
        tone: muted ? Tui.dim : Tui.fg
        press: button => button === Qt.LeftButton ? root.open("audio") : Audio.toggleMute()
        onTurned: by => by > 0 ? Audio.incrementVolume() : Audio.decrementVolume()
    } }
    Component { id: brightness; Part {
        readonly property var light: Brightness.getMonitorForScreen(root.screen)
        wanted: Number.isFinite(Number(light?.brightness))
        name: "lum"
        gauge: light?.brightness ?? 0
        value: Tui.padLeft(Math.round((light?.brightness ?? 0) * 100), 2) + "%"
        onTurned: by => light?.setBrightness(Tui.clamp(light.brightness + by * 0.05, 0, 1))
    } }
    Component { id: battery; Part {
        wanted: Battery.available
        name: Battery.isPluggedIn ? "ac" : "bat"
        gauge: Battery.percentage
        gaugeTone: Battery.isLowAndNotCharging ? Tui.red : Battery.isPluggedIn ? Tui.green : Tui.accent
        value: Math.round(Battery.percentage * 100) + "%"
        tone: Battery.isLowAndNotCharging ? Tui.red : Tui.fg
    } }
    Component { id: weather; Part {
        wanted: Weather.enabled && Weather.hasData
        value: String(Weather.data?.temp ?? "").replace(/[CF]$/, "") + " " + Tui.say(Weather.describeWeather(Weather.data?.wCode, Weather.isNightNow()))
        tone: Tui.hues[Skies.of(Weather.data?.wCode, Weather.isNightNow()).hue]
        elastic: true
        least: 4
        most: 22
    } }
    Component { id: notices; Part {
        name: "msg"
        value: Notifications.silent ? Tui.say("off") : String(Notifications.unread)
        tone: Notifications.silent ? Tui.dim : Notifications.unread > 0 ? Tui.accent : Tui.soft
        strong: Notifications.unread > 0
        press: button => button === Qt.LeftButton ? root.open("notices") : Notifications.toggleSilent()
    } }
    Component { id: todo; Part {
        readonly property int undone: Array.from(Todo.list ?? []).filter(task => !task.done).length
        wanted: undone > 0
        name: "todo"
        value: String(undone)
    } }
    Component { id: timer; Part {
        readonly property int seconds: TimerService.countdownRunning ? TimerService.countdownSecondsLeft : TimerService.pomodoroRunning ? TimerService.pomodoroSecondsLeft : Math.floor(TimerService.stopwatchTime / 100)
        wanted: TimerService.countdownRunning || TimerService.pomodoroRunning || TimerService.stopwatchRunning
        name: TimerService.pomodoroRunning && !TimerService.countdownRunning && TimerService.pomodoroBreak ? "rest" : "time"
        value: String(Math.floor(seconds / 60)).padStart(2, "0") + ":" + String(seconds % 60).padStart(2, "0")
        tone: Tui.accent
    } }
    Component { id: keyboard; Part {
        wanted: NiriService.hasMultipleKeyboardLayouts
        name: "kbd"
        value: String(NiriService.keyboardLayoutNames[NiriService.currentKeyboardLayoutIndex] ?? "").slice(0, 2).toLowerCase()
        press: button => button === Qt.RightButton ? NiriService.switchLayoutPrevious() : NiriService.switchLayout()
        onTurned: by => by > 0 ? NiriService.switchLayoutPrevious() : NiriService.switchLayout()
    } }
    Component { id: updates; Part { wanted: Updates.available && Updates.count > 0; name: "upd"; value: String(Updates.count); tone: Updates.updateStronglyAdvised ? Tui.red : Updates.updateAdvised ? Tui.yellow : Tui.fg } }
    Component { id: release; Part { wanted: ShellUpdates.showUpdate || ShellUpdates.isUpdating; name: "ryoku"; tone: Tui.accent
        value: ShellUpdates.isUpdating ? ShellUpdates.progressText || "…" : "↑" + (ShellUpdates.remoteVersion !== ShellUpdates.localVersion ? ShellUpdates.remoteVersion : ShellUpdates.commitsBehind) } }
    Component { id: uptime; Part { name: "up"; value: String(DateTime.uptimeDisplay).replace(/ /g, "").replace(/,/g, " "); tone: Tui.soft } }
    Component { id: gpu; Meter { name: "gpu"; wanted: ResourceUsage.gpuUsage > 0 || ResourceUsage.gpuPower >= 0; reading: ResourceUsage.gpuUsage } }
    Component { id: speed; Part {
        id: traffic
        // Five letters at most, so the line does not breathe with it.
        function rate(bytes: real): string { return bytes >= 1048576 ? (bytes / 1048576).toFixed(bytes >= 104857600 ? 0 : 1) + "M" : Math.round(bytes / 1024) + "K" }
        value: "↓" + Tui.padLeft(traffic.rate(NetworkTraffic.down), 5) + " ↑" + Tui.padLeft(traffic.rate(NetworkTraffic.up), 5)
        tone: NetworkTraffic.down + NetworkTraffic.up > 10240 ? Tui.fg : Tui.dim
        Component.onCompleted: NetworkTraffic.want(traffic)
        Component.onDestruction: NetworkTraffic.release(traffic)
    } }
    Component { id: lyrics; Part {
        id: verse
        value: String(LyricsService.lyricsLines[LyricsService.activeIndex]?.text ?? "").trim()
        wanted: value.length > 0 && MprisController.isPlaying
        elastic: true
        least: 12
        most: 56
        tone: Tui.accent
        Component.onCompleted: LyricsService.subscribe(verse)
        Component.onDestruction: LyricsService.unsubscribe(verse)
    } }
    Component { id: privacy; Part {
        wanted: Privacy.anyActive
        filled: true
        tone: Tui.red
        value: [Privacy.micActive ? "mic" : "", Privacy.cameraActive ? "cam" : "", Privacy.screenSharing ? "scr" : ""].filter(Boolean).join(" ")
        label: Translation.tr("In use by %1").arg(Privacy.micApps.concat(Privacy.cameraApps, Privacy.castApps).filter((name, i, all) => all.indexOf(name) === i).join(", "))
        press: button => root.open("audio")
    } }
    Component { id: record; Part {
        wanted: RecorderStatus.isRecording && !RecorderStatus.replay
        name: "rec"
        value: String(Math.floor(RecorderStatus.elapsedSeconds / 60)).padStart(2, "0") + ":" + String(RecorderStatus.elapsedSeconds % 60).padStart(2, "0")
        tone: Tui.red
        strong: true
        label: Translation.tr("Stop recording")
        press: button => Quickshell.execDetached(Directories.recordCommand.concat(["--stop"]))
    } }
    Component { id: awake; Part { value: Tui.say(Idle.inhibit ? "awake" : "idle"); tone: Idle.inhibit ? Tui.yellow : Tui.dim; press: button => Idle.toggleInhibit() } }
    Component { id: scheme; Part { value: Tui.say(Tui.dark ? "dark" : "light"); tone: Tui.soft; press: button => MaterialThemeLoader.setDarkMode(!Tui.dark) } }
    Component { id: caps; Part {
        wanted: value.length > 0
        filled: true
        tone: Tui.yellow
        value: [KeyboardIndicators.capsLock ? "CAPS" : "", KeyboardIndicators.numLock ? "NUM" : ""].filter(Boolean).join(" ")
        press: button => {}
    } }
    Component { id: vpn; Part { wanted: Vpn.connected; name: "vpn"; value: String(Vpn.activeProfiles[0]?.name ?? "tailscale").slice(0, 14); tone: Tui.green } }
    Component { id: launcher; Part { value: ">_"; strong: true; tone: Tui.accent } }
    Component { id: controls; Part { value: Tui.say("ctl"); tone: Tui.soft } }
    Component { id: power; Part { value: Tui.say("exit"); tone: Tui.soft; open: AnsiState.powerOpen } }
    Component { id: tray; Part {
        id: icons
        readonly property var items: Array.from(TrayService.pinnedItems ?? []).concat(Array.from(TrayService.unpinnedItems ?? [])).slice(0, Math.max(1, Number(root.bar?.trayMax ?? 8)))
        wanted: icons.items.length > 0
        // As tall as was asked for, never past the line.
        readonly property int size: Math.round(Math.min(AnsiBars.thickness - 2, Tui.ch * Tui.clamp(Number(root.bar?.traySize ?? 1.15), 0.6, 2)))
        readonly property int step: icons.size + Tui.cw
        // Drawn as the dock draws its apps, unless they were asked for as they come or in one ink.
        readonly property var dock: Config.options?.ansi?.dock
        readonly property string look: Tui.oneOf(root.bar?.trayLook ?? "own", ["own", "clear", "ink"])
        readonly property bool cells: icons.look !== "clear" && (icons.look === "ink" || icons.dock?.style !== "clear")
        readonly property string colours: icons.look === "own" ? Tui.iconColours(icons.dock?.colours ?? "look") : icons.look === "ink" ? "ink" : "own"
        readonly property int pixel: Tui.iconPixel(icons.dock?.grain ?? "fine")
        own: Math.ceil((icons.items.length * icons.step - Tui.cw) / Tui.cw)
        acceptedButtons: Qt.NoButton
        cursorShape: Qt.ArrowCursor
        // No gap between two icons: half the cell that parts them is each one's.
        Pieces {
            id: row
            x: -Math.round(Tui.cw / 2)
            Repeater {
                model: icons.items
                Piece {
                    id: icon
                    required property var modelData
                    readonly property bool asking: AnsiBars.asking === icon.modelData
                    width: icons.step
                    acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                    onClicked: mouse => {
                        AnsiState.close()
                        const menu = modelData.hasMenu && (mouse.button === Qt.RightButton || mouse.button === Qt.LeftButton && modelData.onlyMenu)
                        if (menu) root.menu(modelData, icon.mapToItem(null, icon.width / 2, 0).x, { x: row.mapToItem(null, 0, 0).x, width: row.width })
                        else if (mouse.button !== Qt.LeftButton) modelData.secondaryActivate()
                        else if (!TrayService.smartToggle(modelData)) modelData.activate()
                    }
                    onWheel: wheel => modelData.scroll(wheel.angleDelta.y || wheel.angleDelta.x, wheel.angleDelta.y === 0)
                    Accessible.name: TrayService.getTooltipForItem(modelData)
                    Rectangle { anchors.fill: parent; visible: icon.asking || icon.containsMouse; color: icon.asking ? Tui.accent : Tui.cursorRow; parent: icon; z: -1 }
                    TPicture {
                        anchors.centerIn: parent
                        // Whole cells, or the last of them would be cut.
                        width: icons.cells ? Math.floor(icons.size / icons.pixel) * icons.pixel : icons.size
                        height: width
                        source: TrayService.getSafeIcon(icon.modelData)
                        kind: icons.cells ? "halves" : "picture"
                        pixel: icons.pixel
                        colours: icons.colours
                        see: true
                        answers: false
                        clear: icon.containsMouse || icon.asking
                    }
                }
            }
        }
    } }
    // The first line a command of the person's own prints.
    Component { id: command; Part {
        id: own
        readonly property var spec: ModuleList.find(root.modelData)
        elastic: true
        least: 6
        most: 40
        name: own.spec?.title ?? ""
        wanted: value.length > 0
        Process { id: run; command: ["sh", "-c", own.spec?.command ?? ""]; stdout: StdioCollector { onStreamFinished: own.value = text.replace(/\u001b\[[0-9;?]*[A-Za-z]/g, "").trim().split("\n")[0] ?? "" } }
        Timer { interval: (own.spec?.interval ?? 30) * 1000; repeat: true; triggeredOnStart: true; running: (own.spec?.command ?? "").length > 0; onTriggered: if (!run.running) run.running = true }
    } }
}
