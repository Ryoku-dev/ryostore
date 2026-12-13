pragma ComponentBehavior: Bound

import shell.barkit as Style
import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

import Ryoku.Ui.Singletons
import shell.services
import Lithic as L
import "../.." as C

// Morph
//
// Five adaptive layouts share one controller: empty or floating-only workspaces
// expand, tiled workspaces contract. All window-manager state is read through Ryoku's Wm facade so the style
// does not bind to a compositor implementation.
Scope {
    id: shell

    property var modelData: null
    property date now: new Date()
    readonly property real railDensity: Math.min(1,Math.max(.62,((modelData ? modelData.height : 1440)-36)/1404))
    property bool railPinned: false
    property bool railHidden: false
    readonly property var styleNames: ["Default", "Terminal", "Material 3", "Minimal", "Lithic"]
    readonly property int layoutStyle: preferences.layoutStyle >= 0 && preferences.layoutStyle < styleNames.length ? preferences.layoutStyle : 0
    readonly property int motionDuration: preferences.reducedMotion ? 0 : 260
    readonly property bool manualMode: preferences.manualMode
    readonly property bool showTelemetry: preferences.showTelemetry
    readonly property bool showMedia: preferences.showMedia
    property bool stylePickerOpen: false

    function selectStyle(index) {
        if (index >= 0 && index < styleNames.length) {
            railPinned = false
            railHidden = false
            preferences.layoutStyle = index
            stylePickerOpen = false
        }
    }

    function cycleStyle() { selectStyle((layoutStyle + 1) % styleNames.length) }
    function togglePicker() { stylePickerOpen = !stylePickerOpen }
    function toggleManual() { preferences.manualMode = !preferences.manualMode; railHidden = false; railPinned = false }
    function toggleMotion() { preferences.reducedMotion = !preferences.reducedMotion }
    function toggleTelemetry() { preferences.showTelemetry = !preferences.showTelemetry }
    function toggleMedia() { preferences.showMedia = !preferences.showMedia }

    FileView {
        id: preferencesFile
        path: (Quickshell.env("XDG_CONFIG_HOME") || Quickshell.env("HOME") + "/.config") + "/ryoku/sukunabikona.json"
        blockLoading: true
        watchChanges: true
        printErrors: false
        atomicWrites: true
        onFileChanged: reload()
        onLoaded: {
            if (preferences.layoutStyle < 0 || preferences.layoutStyle >= shell.styleNames.length)
                preferences.layoutStyle = 0
        }
        onAdapterUpdated: writeAdapter()
        JsonAdapter {
            id: preferences
            property int layoutStyle: 0
            property bool manualMode: false
            property bool reducedMotion: false
            property bool showTelemetry: true
            property bool showMedia: true
        }
    }

    // Per-output window state through the public Ryoku WM facade.
    readonly property string outputName: shell.modelData ? String(shell.modelData.name || "") : ""
    readonly property var outputState: shell.outputName.length > 0 ? Wm.outputByName(shell.outputName) : null
    readonly property string workspaceKey: {
        if (shell.outputState && shell.outputState.activeWorkspace)
            return String(shell.outputState.activeWorkspace)
        if (Wm.focusedWorkspace && (!shell.outputName || String(Wm.focusedWorkspace.output || "") === shell.outputName))
            return String(Wm.focusedWorkspace.name || Wm.focusedWorkspace.id || "")
        return ""
    }
    readonly property var workspace: shell.workspaceKey.length > 0 ? Wm.workspaceByName(shell.workspaceKey) : null
    readonly property var workspaceWindows: {
        const out = []
        const wins = Wm.windows || []
        for (let i = 0; i < wins.length; ++i) {
            const w = wins[i]
            if (!w || String(w.workspace || "") !== shell.workspaceKey)
                continue
            if (shell.outputName && w.output && String(w.output) !== shell.outputName)
                continue
            out.push(w)
        }
        return out
    }
    readonly property int windowCount: shell.workspaceWindows.length
    readonly property int floatingCount: shell.workspaceWindows.filter(w => w && w.floating === true).length
    readonly property int tiledCount: shell.workspaceWindows.filter(w => w && w.floating !== true).length
    readonly property bool compact: shell.railHidden || (!shell.manualMode && shell.tiledCount > 0 && !shell.railPinned)
    property bool presentedCompact: false
    property real transitionReveal: 1
    property bool transitionReady: false
    property int transitionPhase: 0
    readonly property bool transitioning: transitionPhase !== 0
    readonly property real transitionAlpha: Math.max(0, Math.min(1, transitionReveal))
    readonly property bool transitionEnabled: motionDuration > 0 &&
        (layoutStyle !== 4 || L.Lithic.duration(240) > 0)

    function finishPresentation() {
        modeMotion.stop()
        transitionPhase = 0
        presentedCompact = compact
        transitionReveal = 1
    }

    function animatePresentation(entering) {
        const exits = [150, 110, 140, 170, 120]
        const enters = [320, 220, 390, 340, 280]
        const target = entering ? 1 : 0
        const distance = Math.min(1, Math.abs(target - transitionReveal))
        transitionPhase = entering ? 2 : 1
        modeMotion.from = transitionReveal
        modeMotion.to = target
        modeMotion.duration = Math.max(1, Math.round((entering ? enters[layoutStyle] : exits[layoutStyle]) * distance))
        modeMotion.easing.type = entering
            ? (layoutStyle === 2 ? Easing.OutBack : layoutStyle === 4 ? Easing.OutCubic : Easing.OutQuart)
            : Easing.InCubic
        modeMotion.start()
    }

    function syncPresentation() {
        if (!transitionReady || !transitionEnabled || hasFullscreen) {
            finishPresentation()
            return
        }
        modeMotion.stop()
        if (presentedCompact === compact && transitionReveal >= 1) {
            finishPresentation()
            return
        }
        animatePresentation(presentedCompact === compact)
    }

    NumberAnimation {
        id: modeMotion
        target: shell
        property: "transitionReveal"
        easing.overshoot: 0.85
        onFinished: {
            if (!shell.transitionEnabled || shell.hasFullscreen) {
                shell.finishPresentation()
            } else if (shell.transitionPhase === 1) {
                shell.presentedCompact = shell.compact
                shell.animatePresentation(true)
            } else {
                shell.finishPresentation()
            }
        }
    }

    onTransitionEnabledChanged: if (!transitionEnabled) finishPresentation()

    readonly property bool barVisible: !shell.hasFullscreen
    readonly property bool hasFullscreen: shell.outputName.length > 0 && Wm.outputHasFullscreen(shell.outputName)
    readonly property var activeWindow: {
        const focused = Wm.focusedWindow
        if (focused && (!shell.outputName || !focused.output || String(focused.output) === shell.outputName))
            return focused
        let best = null
        const wins = shell.workspaceWindows
        for (let i = 0; i < wins.length; ++i) {
            const w = wins[i]
            if (!best || (typeof w.focusOrder === "number" && w.focusOrder >= 0 && (best.focusOrder < 0 || w.focusOrder < best.focusOrder)))
                best = w
        }
        return best
    }
    readonly property string activeClass: shell.activeWindow
        ? shell.trim(shell.activeWindow.appId, "DESKTOP").toUpperCase() : "DESKTOP"
    readonly property string activeTitle: shell.activeWindow
        ? shell.trim(shell.activeWindow.title, "RYOKU") : "RYOKU"
    readonly property string workspaceDisplay: {
        if (!shell.workspace)
            return "--"
        const key = String(shell.workspace.name || shell.workspace.id || shell.workspaceKey)
        const n = Number(key)
        if (!isNaN(n) && n >= 0)
            return String(Math.floor(n)).padStart(2, "0")
        const names = shell.workspaceNames()
        const at = names.indexOf(key)
        return at >= 0 ? String(at + 1).padStart(2, "0") : "--"
    }

    // Ryoku live palette. This is the same Matugen/theme data plane used by the
    // rest of the shell, so no file poller or second theme engine exists here.
    readonly property color bg: Theme.surface
    readonly property color raised: Theme.surfaceContainerLow
    readonly property color raisedSoft: Theme.surfaceContainerHigh
    readonly property color ivory: Theme.onSurface
    readonly property color soft: Theme.onSurfaceVariant
    readonly property color mutedText: Qt.rgba(soft.r, soft.g, soft.b, 0.72)
    readonly property color accent: Theme.primary
    readonly property color accentDark: Theme.secondary
    readonly property color accentQuiet: Qt.rgba(accent.r, accent.g, accent.b, 0.58)
    readonly property color brand: Theme.primary
    readonly property color brandQuiet: Qt.rgba(brand.r, brand.g, brand.b, 0.72)
    readonly property color hairline: Qt.rgba(ivory.r, ivory.g, ivory.b, 0.26)
    readonly property color lineSoft: Qt.rgba(ivory.r, ivory.g, ivory.b, 0.13)
    readonly property color tint10: Qt.rgba(ivory.r, ivory.g, ivory.b, 0.10)
    readonly property color bone: Theme.inverseSurface
    readonly property color inkOnBone: Theme.inverseOnSurface
    readonly property color inkOnBoneDim: Qt.rgba(inkOnBone.r, inkOnBone.g, inkOnBone.b, 0.62)
    readonly property color onAccent: Theme.onPrimary
    readonly property string fontDisplay: Theme.display
    readonly property string cleanFont: Qt.fontFamilies().includes("Inter") ? "Inter" : "Sans Serif"
    readonly property string displayFont: Qt.fontFamilies().includes("Inter Display") ? "Inter Display" : cleanFont
    readonly property string serifFont: Qt.fontFamilies().includes("Noto Serif") ? "Noto Serif" : "Serif"
    readonly property string fontUi: cleanFont
    readonly property string fontMono: Theme.mono
    readonly property string fontJp: Theme.fontJp

    // Shared shell services, rather than a second MPRIS/PipeWire stack.
    readonly property var mediaPlayer: Media.player
    readonly property int volumePercent: (Audio.sink && Audio.sink.audio)
        ? Math.round(Audio.sink.audio.volume * 100) : 0
    readonly property bool muted: !!(Audio.sink && Audio.sink.audio && Audio.sink.audio.muted)
    readonly property string networkName: Network.vpnActive
        ? (Network.vpnName || "VPN")
        : Network.kind === "wifi"
            ? (Network.activeSsid || "WIFI")
            : Network.kind === "ethernet" ? "ETHERNET" : "OFFLINE"

    // The full rail's live machine telemetry is already provided by Ryoku.
    readonly property int cpuPercent: Math.round(Sysinfo.cpu * 100)
    readonly property int memoryPercent: Math.round(Sysinfo.mem * 100)
    readonly property int gpuPercent: Math.round(StatsFeed.gpuPct)
    readonly property int diskPercent: StatsFeed.diskTotalGiB > 0
        ? Math.round(StatsFeed.diskUsedGiB * 100 / StatsFeed.diskTotalGiB) : 0
    readonly property int temperature: Sysinfo.hasTemp ? Math.round(Sysinfo.tempC) : Math.round(StatsFeed.gpuTempC)
    readonly property real ramUsedGiB: Sysinfo.memUsedGiB
    readonly property real ramTotalGiB: Sysinfo.memTotalGiB
    readonly property real diskUsedGiB: StatsFeed.diskUsedGiB
    readonly property real diskTotalGiB: StatsFeed.diskTotalGiB
    readonly property string uptimeText: Session.uptimeText.toUpperCase()
    readonly property int cpuTemperature: Sysinfo.hasTemp ? Math.round(Sysinfo.tempC) : 0
    readonly property int gpuTemperature: Math.round(StatsFeed.gpuTempC)
    readonly property real gpuPowerWatts: StatsFeed.gpuPowerW
    readonly property int cavaBarCount: 24
    readonly property var cavaValues: {
        const values = AudioBars.levels || []
        const out = []

        if (values.length === 0)
            return out

        // Ryoku AudioBars exposes 40 bands. The original Default rail
        // is designed around 24, so average the spectrum down instead of
        // truncating it and losing the upper frequencies.
        for (let bar = 0; bar < shell.cavaBarCount; ++bar) {
            const start = Math.floor(bar * values.length / shell.cavaBarCount)
            const end = Math.max(
                start + 1,
                Math.floor((bar + 1) * values.length / shell.cavaBarCount)
            )

            let sum = 0
            let count = 0

            for (let i = start; i < Math.min(end, values.length); ++i) {
                sum += Number(values[i] || 0)
                count++
            }

            out.push(Math.round((count > 0 ? sum / count : 0) * 100))
        }

        return out
    }

    property string cpuName: "CPU"
    property string gpuName: "GRAPHICS"
    property string osName: "LINUX"
    property string kernelName: ""

    function trim(value, fallback) {
        const text = String(value || "").trim()
        return text.length > 0 ? text : fallback
    }

    function toggleRail() {
        if (shell.compact) {
            shell.railHidden = false
            shell.railPinned = shell.tiledCount > 0
        } else {
            shell.railHidden = true
            shell.railPinned = false
        }
    }

    function workspaceNames() {
        if (Wm.workspaceModel !== "dynamic")
            return ["1", "2", "3", "4", "5"]
        const names = []
        const rows = Wm.workspaces || []
        for (let i = 0; i < rows.length; ++i) {
            const ws = rows[i]
            if (!ws || ws.special === true)
                continue
            if (shell.outputName && ws.output && String(ws.output) !== shell.outputName)
                continue
            names.push(String(ws.name || ws.id || ""))
            if (names.length >= 5)
                break
        }
        return names
    }

    function workspaceNameAt(index) {
        const names = shell.workspaceNames()
        return index >= 0 && index < names.length ? names[index] : ""
    }

    function workspaceActive(index) {
        const name = shell.workspaceNameAt(index)
        return name.length > 0 && name === shell.workspaceKey
    }

    function focusWorkspace(index) {
        const name = shell.workspaceNameAt(index)
        if (name.length > 0)
            Wm.focusWorkspace(name)
    }

    function execCommand(argv) {
        if (!argv || !argv.length) return;
        if (argv[0] === "ryoku-shell") {
            if (argv[1] === "launcher") shell.openLauncher();
            else Bus.run(argv.slice(1).join(" "));
        } else Spawn.run(argv);
    }

    function openLauncher() {
        ShellState.requestSurface("launcher", shell.modelData ? shell.modelData.name : "", null)
    }

    function toggleMute() {
        if (Audio.sink && Audio.sink.audio)
            Audio.sink.audio.muted = !Audio.sink.audio.muted
    }

    function adjustVolume(delta) {
        if (!Audio.sink || !Audio.sink.audio)
            return
        Audio.sink.audio.volume = Math.max(0, Math.min(1.2, Audio.sink.audio.volume + delta))
    }

    function updateClaims() {
        const telemetryVisible = (!shell.compact || shell.layoutStyle === 1) && !shell.hasFullscreen && shell.showTelemetry && shell.layoutStyle !== 2 && shell.layoutStyle !== 3 && shell.layoutStyle !== 4
        Sysinfo.setActive(shell, telemetryVisible)
        StatsFeed.setActive(shell, telemetryVisible)
        AudioBars.setActive(shell, !shell.hasFullscreen && Media.present && shell.showMedia && shell.layoutStyle !== 3 && shell.layoutStyle !== 4)
    }

    onCompactChanged: { shell.updateClaims(); shell.syncPresentation() }
    onLayoutStyleChanged: {
        shell.railPinned = false
        shell.railHidden = false
        shell.updateClaims()
        shell.finishPresentation()
    }
    onTiledCountChanged: {
        if (shell.layoutStyle === 1 && shell.tiledCount > 0 && !shell.manualMode) {
            shell.railPinned = false
            shell.railHidden = false
        }
    }
    onShowMediaChanged: shell.updateClaims()
    onShowTelemetryChanged: shell.updateClaims()
    onWorkspaceKeyChanged: {
        shell.railHidden = false
        shell.railPinned = false
    }
    onHasFullscreenChanged: { shell.updateClaims(); shell.finishPresentation() }

    Connections {
        target: Media
        function onPresentChanged() { shell.updateClaims() }
    }

    Component.onCompleted: {
        shell.finishPresentation()
        shell.transitionReady = true
        Session.watchers += 1
        shell.updateClaims()
    }
    Component.onDestruction: {
        Sysinfo.setActive(shell, false)
        StatsFeed.setActive(shell, false)
        AudioBars.setActive(shell, false)
        Session.watchers = Math.max(0, Session.watchers - 1)
    }

    Timer {
        interval: 1000
        running: shell.barVisible
        repeat: true
        onTriggered: shell.now = new Date()
    }

    // Static identity reads. No compositor command, no network request, no
    // privileged access: these are local files plus Ryoku's shipped pciutils.
    FileView {
        id: cpuInfo
        path: "/proc/cpuinfo"
        blockLoading: true
        printErrors: false
        onLoaded: {
            const lines = cpuInfo.text().split("\n")
            for (let i = 0; i < lines.length; ++i) {
                const m = /^model name\s*:\s*(.+)$/.exec(lines[i])
                if (m) {
                    shell.cpuName = m[1].replace(/\s+\d+-Core Processor$/, "").trim()
                    break
                }
            }
        }
    }

    FileView {
        id: osRelease
        path: "/etc/os-release"
        blockLoading: true
        printErrors: false
        onLoaded: {
            const lines = osRelease.text().split("\n")
            for (let i = 0; i < lines.length; ++i) {
                const m = /^PRETTY_NAME=(.*)$/.exec(lines[i])
                if (m) {
                    shell.osName = m[1].replace(/^\"|\"$/g, "")
                    break
                }
            }
        }
    }

    FileView {
        id: kernelRelease
        path: "/proc/sys/kernel/osrelease"
        blockLoading: true
        printErrors: false
        onLoaded: shell.kernelName = kernelRelease.text().trim()
    }

    Process {
        id: pciProbe
        running: true
        command: ["lspci", "-mm"]
        stdout: StdioCollector {
            onStreamFinished: {
                const lines = text.split("\n")
                for (let i = 0; i < lines.length; ++i) {
                    if (!/(VGA compatible controller|3D controller|Display controller)/i.test(lines[i]))
                        continue
                    const quoted = lines[i].match(/\"([^\"]+)\"/g) || []
                    if (quoted.length >= 3) {
                        const vendor = quoted[1].replace(/^\"|\"$/g, "")
                        const model = quoted[2].replace(/^\"|\"$/g, "")
                        shell.gpuName = (vendor + " " + model).replace(/Corporation/g, "").replace(/\s+/g, " ").trim()
                        break
                    }
                }
            }
        }
    }

    PanelWindow {
        id: railWindow

        screen: shell.modelData
        readonly property var workspace: shell.workspace
        readonly property int windowCount: shell.windowCount
        readonly property int floatingCount: shell.floatingCount
        readonly property int tiledCount: shell.tiledCount
        readonly property bool compact: shell.presentedCompact

        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
        WlrLayershell.namespace: "sukunabikona-rail"
        anchors { top: true; left: true }
        margins { top: 18; left: 18 }
        implicitWidth: rail.width
        implicitHeight: rail.height
        visible: !shell.hasFullscreen && !shell.presentedCompact && shell.layoutStyle === 0
        mask: Region { item: railWindow.visible ? rail : null }

        C.RyokuRail {
            id: rail
            controller: shell
            windowData: shell
            compact: false
            enabled: !shell.transitioning
            opacity: shell.transitionAlpha
            transform: Scale {
                origin.x: 0
                origin.y: 0
                xScale: .72 + .28 * shell.transitionAlpha
                yScale: .35 + .65 * shell.transitionAlpha
            }
        }
    }

    PanelWindow {
        id: topBar
        screen: shell.modelData
        color: "transparent"
        readonly property int availableWidth: shell.modelData ? shell.modelData.width : 1920
        readonly property bool mediaShown: shell.showMedia && availableWidth >= 780
        readonly property bool spectrumShown: mediaShown && availableWidth >= 1060 && !!shell.mediaPlayer
        readonly property int mediaWidth: !shell.mediaPlayer ? 184 : spectrumShown ? 382 : 276
        implicitWidth: 242 + 198 + (mediaShown ? mediaWidth + 1 : 0) + 1
        implicitHeight: 48
        anchors { top: true }
        margins.top: 10
        exclusionMode: ExclusionMode.Normal
        exclusiveZone: visible ? 58 : 0
        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
        WlrLayershell.namespace: "sukunabikona-bar"
        visible: shell.presentedCompact && !shell.hasFullscreen && shell.layoutStyle === 0

        component Caption: Text {
            font.family: shell.cleanFont
            font.pixelSize: 12
            color: shell.ivory
            elide: Text.ElideRight
        }

        component BarButton: Rectangle {
            id: button
            property string label: ""
            property string playbackIcon: ""
            property bool selected: false
            property bool enabledAction: true
            signal tapped()
            signal alternate()
            signal scrolled(real delta)
            width: 30
            height: 30
            radius: 9
            opacity: enabledAction ? 1 : .4
            color: selected ? shell.accent : hit.containsMouse ? shell.tint10 : "transparent"
            Caption {
                anchors.centerIn: parent
                text: button.label
                visible: button.playbackIcon === ""
                font.pixelSize: 15
                font.weight: Font.Medium
                color: button.selected ? shell.onAccent : shell.ivory
            }
            Shape {
                anchors.centerIn: parent
                width: 18; height: 18
                visible: button.playbackIcon !== ""
                antialiasing: true
                ShapePath {
                    strokeWidth: -1
                    fillColor: button.selected ? shell.onAccent : shell.ivory
                    PathSvg {
                        path: {
                            switch (button.playbackIcon) {
                            case "previous": return "M 4 3 H 6 V 15 H 4 Z M 14 3 L 6.5 9 L 14 15 Z"
                            case "next": return "M 12 3 H 14 V 15 H 12 Z M 4 3 L 11.5 9 L 4 15 Z"
                            case "pause": return "M 4 3 H 7.5 V 15 H 4 Z M 10.5 3 H 14 V 15 H 10.5 Z"
                            case "play": return "M 5 2.5 L 15 9 L 5 15.5 Z"
                            default: return ""
                            }
                        }
                    }
                }
            }
            MouseArea {
                id: hit
                anchors.fill: parent
                enabled: button.enabledAction
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                onClicked: mouse => mouse.button === Qt.RightButton ? button.alternate() : button.tapped()
                onWheel: wheel => button.scrolled(wheel.angleDelta.y)
            }
            Behavior on color { ColorAnimation { duration: shell.motionDuration } }
        }

        component Divider: Rectangle {
            width: 1
            height: 26
            anchors.verticalCenter: parent.verticalCenter
            color: shell.lineSoft
        }

        Rectangle {
            anchors.fill: parent
            radius: 16
            enabled: !shell.transitioning
            opacity: shell.transitionAlpha
            transform: Scale {
                origin.x: topBar.width / 2
                origin.y: 0
                xScale: .42 + .58 * shell.transitionAlpha
                yScale: .55 + .45 * shell.transitionAlpha
            }
            color: Qt.rgba(shell.bg.r,shell.bg.g,shell.bg.b,.62)
            border.color: shell.hairline
            border.width: 1
            Rectangle {
                anchors.top: parent.top
                anchors.horizontalCenter: parent.horizontalCenter
                width: parent.width-40
                height: 1
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0; color: "transparent" }
                    GradientStop { position: .5; color: shell.accentQuiet }
                    GradientStop { position: 1; color: "transparent" }
                }
            }
            Row {
                anchors.fill: parent
                Item {
                    width: 242
                    height: parent.height
                    Row {
                        anchors.centerIn: parent
                        spacing: 6
                        BarButton {
                            width: 34
                            label: "力"
                            onTapped: shell.toggleRail()
                            onAlternate: shell.togglePicker()
                        }
                        Divider {}
                        Repeater {
                            model: 5
                            BarButton {
                                required property int index
                                readonly property string workspaceName: shell.workspaceNameAt(index)
                                readonly property bool occupied: {
                                    const name = workspaceName
                                    const rows = Wm.windows || []
                                    return !!name && rows.some(w => String(w.workspace || "") === name && (!w.output || String(w.output) === shell.outputName))
                                }
                                width: 30
                                label: String(index+1)
                                selected: shell.workspaceActive(index)
                                enabledAction: workspaceName.length > 0
                                onTapped: shell.focusWorkspace(index)
                                Rectangle {
                                    anchors.bottom: parent.bottom
                                    anchors.bottomMargin: 3
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    width: 4; height: 3; radius: 1.5
                                    visible: parent.occupied
                                    color: parent.selected ? shell.onAccent : shell.accent
                                }
                            }
                        }
                    }
                }
                Divider { visible: topBar.mediaShown }
                Item {
                    visible: topBar.mediaShown
                    width: topBar.mediaShown ? topBar.mediaWidth : 0
                    height: parent.height
                    Row {
                        anchors.fill: parent
                        anchors.leftMargin: 10
                        anchors.rightMargin: 10
                        spacing: 8
                        Rectangle {
                            width: 32; height: 32; radius: 7
                            anchors.verticalCenter: parent.verticalCenter
                            color: shell.raised
                            clip: true
                            Image {
                                id: artwork
                                anchors.fill: parent
                                source: shell.mediaPlayer ? shell.mediaPlayer.trackArtUrl : ""
                                fillMode: Image.PreserveAspectCrop
                                asynchronous: true
                            }
                            Caption { anchors.centerIn: parent; text: "♪"; visible: artwork.status !== Image.Ready; color: shell.accent }
                        }
                        Column {
                            anchors.verticalCenter: parent.verticalCenter
                            width: Math.max(1,topBar.mediaWidth-20-32-16-(shell.mediaPlayer?92:0)-(topBar.spectrumShown?66:0))
                            spacing: 2
                            Caption { width: parent.width; text: shell.mediaPlayer ? shell.trim(shell.mediaPlayer.trackTitle,"Now playing") : "Nothing playing"; font.weight: Font.DemiBold; font.pixelSize: 13 }
                            Caption { width: parent.width; text: shell.mediaPlayer ? shell.trim(shell.mediaPlayer.trackArtist,"Media") : "Media idle"; color: shell.soft; font.pixelSize: 11 }
                        }
                        Row {
                            visible: !!shell.mediaPlayer
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 2
                            BarButton { width: 28; playbackIcon: "previous"; enabledAction: !!shell.mediaPlayer && shell.mediaPlayer.canGoPrevious; onTapped: { if(shell.mediaPlayer) shell.mediaPlayer.previous() } }
                            BarButton { width: 32; playbackIcon: shell.mediaPlayer && shell.mediaPlayer.isPlaying ? "pause" : "play"; selected: true; enabledAction: !!shell.mediaPlayer && shell.mediaPlayer.canTogglePlaying; onTapped: { if(shell.mediaPlayer) shell.mediaPlayer.togglePlaying() } }
                            BarButton { width: 28; playbackIcon: "next"; enabledAction: !!shell.mediaPlayer && shell.mediaPlayer.canGoNext; onTapped: { if(shell.mediaPlayer) shell.mediaPlayer.next() } }
                        }
                        Row {
                            visible: topBar.spectrumShown
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 2
                            Repeater {
                                model: 12
                                Rectangle {
                                    required property int index
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: 3
                                    height: Math.max(3,Math.min(24,Number(shell.cavaValues[index*2]||0)*.24))
                                    radius: 1.5
                                    color: shell.accentQuiet
                                    Behavior on height { NumberAnimation { duration: Math.min(70,shell.motionDuration) } }
                                }
                            }
                        }
                    }
                }
                Divider {}
                Item {
                    width: 198
                    height: parent.height
                    Row {
                        anchors.centerIn: parent
                        spacing: 6
                        BarButton {
                            label: "◈"
                            onTapped: shell.execCommand(["ryoku-shell","quicksettings"])
                            onAlternate: shell.togglePicker()
                        }
                        BarButton {
                            width: 64
                            label: shell.muted ? "Muted" : shell.volumePercent+"%"
                            onTapped: shell.toggleMute()
                            onScrolled: delta => shell.adjustVolume(delta>0?.05:-.05)
                            Rectangle {
                                anchors.bottom: parent.bottom
                                anchors.horizontalCenter: parent.horizontalCenter
                                width: 34; height: 2; radius: 1
                                color: shell.lineSoft
                                Rectangle { width: parent.width*Math.min(1,Math.max(0,shell.volumePercent/100));height: 2;radius: 1;color: shell.accent }
                            }
                        }
                        Divider {}
                        Column {
                            anchors.verticalCenter: parent.verticalCenter
                            width: 72
                            spacing: 1
                            Caption { width: parent.width; horizontalAlignment: Text.AlignHCenter; text: Qt.formatTime(shell.now,"HH:mm"); font.pixelSize: 15; font.weight: Font.DemiBold }
                            Caption { width: parent.width; horizontalAlignment: Text.AlignHCenter; text: Qt.formatDate(shell.now,"ddd d MMM"); font.pixelSize: 10; color: shell.soft }
                        }
                    }
                }
            }
        }
    }
    readonly property var kairoSurface: kairo

    C.KairoDeck {
        id: kairo
        controller: shell
        active: shell.layoutStyle === 1
    }

    readonly property var shinkaiSurface: shinkai

    C.Shinkai {
        id: shinkai
        controller: shell
        active: shell.layoutStyle === 2
    }

    readonly property var tsukiyoSurface: tsukiyo

    C.Tsukiyo {
        id: tsukiyo
        controller: shell
        active: shell.layoutStyle === 3
    }

    readonly property var kintsugiSurface: kintsugi

    C.Kintsugi {
        id: kintsugi
        controller: shell
        active: shell.layoutStyle === 4
    }

    C.AdaptiveStylePicker {
        controller: shell
        active: shell.stylePickerOpen && !shell.hasFullscreen
    }

}
