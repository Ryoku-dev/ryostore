pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import inir
import inir.services
import inir.modules.common
import inir.modules.waffle.looks
import inir.modules.waffle.settings

WSettingsPage {
    id: root
    settingsPageIndex: 6
    pageTitle: Translation.tr("Interface")
    pageIcon: "apps"
    pageDescription: Translation.tr("Notifications, OSD, and other UI elements")

    property bool recordingCapabilitiesLoaded: false
    property var detectedVideoCodecs: []
    property var detectedAudioCodecs: []
    property var detectedAudioSources: []
    property string detectedDefaultSink: ""
    property string detectedDefaultSource: ""
    property bool audioMixAvailable: false
    property string preferredVideoCodec: "h264"
    property bool gpuRecordingAvailable: false
    property bool softwareRecordingAvailable: false

    readonly property string recordingAudioMode: RecorderStatus.configuredAudioMode
    readonly property string detectedDefaultAudioSource: detectedDefaultSink.length > 0 ? `${detectedDefaultSink}.monitor` : ""
    readonly property bool customRecordingPreset: true // Ryoku: its recorder has no presets, the details always count

    function floatingToolsEnabled(): bool {
        return (Config.options?.enabledPanels ?? []).includes("iiOverlay")
    }

    function setFloatingToolsEnabled(enabled: bool): void {
        const panels = [...(Config.options?.enabledPanels ?? [])]
        const index = panels.indexOf("iiOverlay")
        if (enabled && index === -1)
            panels.push("iiOverlay")
        else if (!enabled && index !== -1)
            panels.splice(index, 1)
        Config.setNestedValue("enabledPanels", panels)
    }

    function openFloatingTools(): void {
        GlobalStates.settingsOverlayOpen = false
        GlobalStates.overlayOpen = true
    }

    function gamePerformanceBackgroundOpacity(): real {
        const localValue = Number(Config.options?.overlay?.gamePerformance?.backgroundOpacity ?? -1)
        const globalValue = Number(Config.options?.overlay?.backgroundOpacity ?? 0.9)
        const value = isFinite(localValue) && localValue >= 0 ? localValue : globalValue
        return Math.max(0, Math.min(1, isFinite(value) ? value : 0.9))
    }

    readonly property var recordingAudioModeOptions: [
        { value: "none", displayName: Translation.tr("No audio") },
        { value: "system", displayName: Translation.tr("System audio") },
        { value: "microphone", displayName: Translation.tr("Microphone") },
        { value: "both", displayName: Translation.tr("System + microphone") }
    ]
    readonly property var recordingQualityPresetOptions: [
        { value: "compact", displayName: Translation.tr("Compact") },
        { value: "balanced", displayName: Translation.tr("Balanced") },
        { value: "quality", displayName: Translation.tr("Quality") },
        { value: "master", displayName: Translation.tr("Master") },
        { value: "custom", displayName: Translation.tr("Custom") }
    ]
    readonly property var recordingAccelerationOptions: [
        { value: "auto", displayName: Translation.tr("Auto") },
        { value: "gpu", displayName: Translation.tr("Prefer GPU") },
        { value: "software", displayName: Translation.tr("Software only") }
    ]
    readonly property var recordingQualityOptions: [
        { value: "medium", displayName: Translation.tr("Compact") },
        { value: "high", displayName: Translation.tr("Balanced") },
        { value: "very_high", displayName: Translation.tr("Quality") },
        { value: "ultra", displayName: Translation.tr("Master") }
    ]
    readonly property var recordingBitrateModeOptions: [
        { value: "qp", displayName: Translation.tr("Constant quality") },
        { value: "cbr", displayName: Translation.tr("Constant bitrate") }
    ]
    readonly property var recordingFrameRateModeOptions: [
        { value: "vfr", displayName: Translation.tr("Variable frame rate") },
        { value: "cfr", displayName: Translation.tr("Constant frame rate") }
    ]
    readonly property var recordingFpsOptions: [24, 30, 45, 60, 90, 120, 144].map(value => ({ value: value, displayName: `${value} FPS` }))
    readonly property var recordingVideoBitrateOptions: [4000, 6000, 8000, 10000, 12000, 16000, 20000, 28000].map(value => ({ value: value, displayName: `${value} kbps` }))
    readonly property var recordingAudioBitrateOptions: [96, 128, 160, 192, 256, 320].map(value => ({ value: value, displayName: `${value} kbps` }))
    readonly property var recordingSoftwarePresetOptions: ["ultrafast", "superfast", "veryfast", "faster", "fast", "medium", "slow", "slower", "veryslow"].map(value => ({ value: value, displayName: value }))
    readonly property var recordingPixelFormatOptions: [
        { value: "yuv420p", displayName: Translation.tr("yuv420p — smaller files") },
        { value: "yuv444p", displayName: Translation.tr("yuv444p — sharper text, bigger files") }
    ]
    readonly property var recordingDiscordTargetSizeOptions: [
        { value: 8, displayName: Translation.tr("8 MB") },
        { value: 10, displayName: Translation.tr("10 MB") },
        { value: 25, displayName: Translation.tr("25 MB") },
        { value: 50, displayName: Translation.tr("50 MB") }
    ]
    readonly property var recordingDiscordDimensionOptions: [540, 720, 960, 1280, 1440, 1920].map(value => ({ value: value, displayName: `${value}px` }))

    function setRecordingConfig(path, value) {
        Config.setNestedValue(path, value)
        if (path !== "screenRecord.qualityPreset" && (Config.options?.screenRecord?.qualityPreset ?? "balanced") !== "custom")
            Config.setNestedValue("screenRecord.qualityPreset", "custom")
    }

    function ensureOption(options, value, displayName) {
        const normalized = String(value ?? "")
        const result = Array.isArray(options) ? options.slice() : []
        if (normalized.length === 0)
            return result
        if (!result.some(option => String(option.value) === normalized))
            result.push({ value: value, displayName: displayName })
        return result
    }

    function videoCodecDisplayName(codec) {
        switch (codec) {
        case "auto": return Translation.tr("Auto")
        case "h264": return "H.264"
        case "hevc": return "H.265 / HEVC"
        case "av1": return "AV1"
        default: return codec
        }
    }

    function audioCodecDisplayName(codec) {
        switch (codec) {
        case "aac": return Translation.tr("AAC")
        case "opus": return Translation.tr("Opus")
        default: return codec
        }
    }

    function systemAudioSourceDisplayName(source) {
        if (source === "")
            return detectedDefaultAudioSource.length > 0
                ? `${Translation.tr("Default output monitor")} (${detectedDefaultAudioSource})`
                : Translation.tr("Default output monitor")
        if (source === detectedDefaultAudioSource)
            return `${Translation.tr("Default output monitor")} (${source})`
        return `${Translation.tr("Output monitor")} (${source})`
    }

    function microphoneSourceDisplayName(source) {
        if (source === "")
            return detectedDefaultSource.length > 0
                ? `${Translation.tr("Default microphone")} (${detectedDefaultSource})`
                : Translation.tr("Default microphone")
        if (source === detectedDefaultSource)
            return `${Translation.tr("Default microphone")} (${source})`
        return source
    }


    function updateRecordingCapabilities(payloadText) {
        try {
            const payload = JSON.parse((payloadText ?? "").trim() || "{}")
            detectedVideoCodecs = payload.videoCodecs ?? []
            detectedAudioCodecs = payload.audioCodecs ?? []
            detectedAudioSources = payload.audioSources ?? []
            detectedDefaultSink = payload.defaultSink ?? ""
            detectedDefaultSource = payload.defaultSource ?? ""
            audioMixAvailable = payload.audioMixAvailable ?? false
            gpuRecordingAvailable = payload.gpuAvailable ?? false
            softwareRecordingAvailable = payload.softwareAvailable ?? false
            preferredVideoCodec = payload.preferredCodec ?? "h264"
        } catch (e) {
            detectedVideoCodecs = []
            detectedAudioCodecs = []
            detectedAudioSources = []
            detectedDefaultSink = ""
            detectedDefaultSource = ""
            audioMixAvailable = false
            gpuRecordingAvailable = false
            softwareRecordingAvailable = false
            preferredVideoCodec = "h264"
        }
        recordingCapabilitiesLoaded = true
    }

    function availableVideoCodecOptions() {
        let options = [{ value: "auto", displayName: Translation.tr("Auto") }].concat(detectedVideoCodecs.map(codec => ({ value: codec, displayName: videoCodecDisplayName(codec) })))
        options = ensureOption(options, Config.options?.screenRecord?.videoCodec ?? "auto", `${Translation.tr("Configured")}: ${Config.options?.screenRecord?.videoCodec ?? "auto"}`)
        return options
    }

    function availableAudioCodecOptions() {
        let options = detectedAudioCodecs.map(codec => ({ value: codec, displayName: audioCodecDisplayName(codec) }))
        options = ensureOption(options, Config.options?.screenRecord?.audioCodec ?? "aac", `${Translation.tr("Configured")}: ${Config.options?.screenRecord?.audioCodec ?? "aac"}`)
        return options
    }

    function availableSystemAudioSourceOptions() {
        let options = [{ value: "", displayName: systemAudioSourceDisplayName("") }]
        options = options.concat(detectedAudioSources
            .filter(source => String(source).endsWith(".monitor"))
            .map(source => ({ value: source, displayName: systemAudioSourceDisplayName(source) })))
        const configured = RecorderStatus.configuredSystemAudioSource
        options = ensureOption(options, configured, `${Translation.tr("Configured source")}: ${configured}`)
        return options
    }

    function availableMicrophoneSourceOptions() {
        let options = [{ value: "", displayName: microphoneSourceDisplayName("") }]
        options = options.concat(detectedAudioSources
            .filter(source => !String(source).endsWith(".monitor"))
            .map(source => ({ value: source, displayName: microphoneSourceDisplayName(source) })))
        const configured = RecorderStatus.configuredMicrophoneSource
        options = ensureOption(options, configured, `${Translation.tr("Configured source")}: ${configured}`)
        return options
    }


    function applyRecordingPreset(preset) {
        RecorderStatus.applyQualityPreset(preset)
    }

    Process {
        id: recordingCapabilityProbe
        running: true
        command: Directories.recordCommand.concat(["--probe-capabilities"])
        stdout: StdioCollector {
            id: recordingCapabilityCollector
            onStreamFinished: root.updateRecordingCapabilities(recordingCapabilityCollector.text)
        }
        onExited: exitCode => {
            if (exitCode !== 0 && !root.recordingCapabilitiesLoaded)
                root.recordingCapabilitiesLoaded = true
        }
    }
    
    WSettingsCard {
        title: Translation.tr("Display scaling")
        icon: "screenshot"

        WSettingsSpinBox {
            id: scaleSpinBox
            label: Translation.tr("UI scale")
            icon: "screenshot"
            description: Translation.tr("Takes effect immediately")
            suffix: "%"
            from: 50; to: 200; stepSize: 5
            value: Math.round((Config.options?.appearance?.typography?.sizeScale ?? 1.0) * 100)
            onValueChanged: Config.setNestedValue("appearance.typography.sizeScale", value / 100)
        }

        WSettingsButton {
            visible: Math.abs((Config.options?.appearance?.typography?.sizeScale ?? 1.0) - 1.0) > 0.01
            label: Translation.tr("Reset to 100%")
            icon: "arrow-counterclockwise"
            buttonText: Translation.tr("Reset")
            onButtonClicked: {
                Config.setNestedValue("appearance.typography.sizeScale", 1.0)
                scaleSpinBox.value = 100
            }
        }
    }

    WSettingsCard {
        title: Translation.tr("Display")
        icon: "screenshot"
        
        WSettingsDropdown {
            label: Translation.tr("Fake rounded corners")
            icon: "screenshot"
            description: Translation.tr("Add rounded corners to flat screens")
            currentValue: Config.options?.appearance?.fakeScreenRounding ?? 0
            options: [
                { value: 0, displayName: Translation.tr("None") },
                { value: 1, displayName: Translation.tr("Always") },
                { value: 2, displayName: Translation.tr("When not fullscreen") }
            ]
            onSelected: newValue => Config.setNestedValue("appearance.fakeScreenRounding", newValue)
        }
    }

    WSettingsCard {
        title: Translation.tr("Floating tools (Super+G)")
        icon: "board"

        WSettingsInfoBar {
            severity: WSettingsInfoBar.Severity.Info
            message: Translation.tr("Floating image and widgets panel (Super+G)")
        }

        WSettingsSwitch {
            label: Translation.tr("Enable")
            icon: "apps"
            checked: root.floatingToolsEnabled()
            onToggled: checked => root.setFloatingToolsEnabled(checked)
        }

        WSettingsButton {
            label: Translation.tr("Floating tools (Super+G)")
            icon: "board"
            description: "Super+G"
            buttonText: Translation.tr("Open")
            buttonIcon: "open"
            enabled: root.floatingToolsEnabled()
            onButtonClicked: root.openFloatingTools()
        }

        WSettingsSwitch {
            label: Translation.tr("Darken screen behind overlay")
            icon: "weather-moon"
            description: Translation.tr("Add a dark scrim behind overlay panels for better visibility")
            checked: Config.options?.overlay?.darkenScreen ?? false
            onToggled: checked => Config.setNestedValue("overlay.darkenScreen", checked)
        }

        WSettingsSpinBox {
            label: Translation.tr("Overlay scrim dim (%)")
            icon: "brightness-high"
            suffix: "%"
            from: 0; to: 100; stepSize: 5
            enabled: Config.options?.overlay?.darkenScreen ?? false
            value: Config.options?.overlay?.scrimDim ?? 30
            onValueChanged: Config.setNestedValue("overlay.scrimDim", value)
        }

        WSettingsSpinBox {
            label: Translation.tr("Overlay background opacity (%)")
            icon: "eye"
            suffix: "%"
            from: 20; to: 100; stepSize: 5
            value: Math.round((Config.options?.overlay?.backgroundOpacity ?? 0.9) * 100)
            onValueChanged: Config.setNestedValue("overlay.backgroundOpacity", value / 100)
        }

        WSettingsSpinBox {
            label: Translation.tr("Pinned tools when clicks pass through (%)")
            icon: "pin"
            suffix: "%"
            from: 20; to: 100; stepSize: 5
            value: Math.round((Config.options?.overlay?.clickthroughOpacity ?? 0.8) * 100)
            onValueChanged: Config.setNestedValue("overlay.clickthroughOpacity", value / 100)
        }

        WSettingsSpinBox {
            label: Translation.tr("Game Performance background opacity (%)")
            icon: "pulse"
            suffix: "%"
            from: 0; to: 100; stepSize: 5
            value: Math.round(root.gamePerformanceBackgroundOpacity() * 100)
            enabled: !(Config.options?.overlay?.gamePerformance?.transparentBackground ?? false)
            onValueChanged: {
                if (value !== Math.round(root.gamePerformanceBackgroundOpacity() * 100))
                    Config.setNestedValue("overlay.gamePerformance.backgroundOpacity", value / 100)
            }
        }

        WSettingsSwitch {
            label: Translation.tr("Transparent Game Performance background")
            icon: "eye"
            description: Translation.tr("Set panel opacity to 0%; metrics remain visible")
            checked: Config.options?.overlay?.gamePerformance?.transparentBackground ?? false
            onToggled: checked => Config.setNestedValue(
                "overlay.gamePerformance.transparentBackground", checked)
        }

        WSettingsSwitch {
            label: Translation.tr("Enable opening zoom animation")
            icon: "play"
            checked: Config.options?.overlay?.openingZoomAnimation ?? true
            onToggled: checked => Config.setNestedValue("overlay.openingZoomAnimation", checked)
        }

        WSettingsSpinBox {
            label: Translation.tr("Overlay animation duration (ms)")
            icon: "timer"
            suffix: "ms"
            from: 0; to: 1000; stepSize: 20
            value: Config.options?.overlay?.animationDurationMs ?? 180
            onValueChanged: Config.setNestedValue("overlay.animationDurationMs", value)
        }

        WSettingsSpinBox {
            label: Translation.tr("Background dim animation (ms)")
            icon: "schedule"
            suffix: "ms"
            from: 0; to: 1000; stepSize: 20
            value: Config.options?.overlay?.scrimAnimationDurationMs ?? 140
            onValueChanged: Config.setNestedValue("overlay.scrimAnimationDurationMs", value)
        }
    }

    WSettingsCard {
        title: Translation.tr("On-Screen Display")
        icon: "pulse"

        WSettingsSwitch {
            label: Translation.tr("Media OSD")
            icon: "music-note-2"
            description: Translation.tr("Show feedback for explicit media controls. Pill also announces automatic track changes outside games.")
            checked: Config.options?.osd?.mediaEnabled ?? true
            onToggled: checked => Config.setNestedValue("osd.mediaEnabled", checked)
        }
        
        WSettingsSpinBox {
            label: Translation.tr("OSD timeout")
            icon: "arrow-clockwise"
            description: Translation.tr("How long volume, brightness and media OSD stays visible")
            suffix: "ms"
            from: 500; to: 5000; stepSize: 250
            value: Config.options?.osd?.timeout ?? 1000
            onValueChanged: Config.setNestedValue("osd.timeout", value)
        }
    }

    WSettingsCard {
        collapsible: true
        expanded: false
        title: Translation.tr("Connection notices")
        icon: "arrow-sync"
        description: Translation.tr("A short notice when something is plugged in, connected, unplugged or lost")
        toggle: true
        checked: Config.options?.osd?.connections?.enable ?? true
        onToggled: on => Config.setNestedValue("osd.connections.enable", on)

        WSettingsSwitch {
            label: Translation.tr("Network")
            icon: "ethernet"
            description: Translation.tr("Wi-Fi or cable connected and dropped")
            checked: Config.options?.osd?.connections?.network ?? true
            onToggled: checked => Config.setNestedValue("osd.connections.network", checked)
        }
        WSettingsSwitch {
            label: Translation.tr("Internet")
            icon: "wifi-warning"
            description: Translation.tr("Lost and back online")
            checked: Config.options?.osd?.connections?.internet ?? true
            onToggled: checked => Config.setNestedValue("osd.connections.internet", checked)
        }
        WSettingsSwitch {
            label: Translation.tr("Bluetooth devices")
            icon: "bluetooth-connected"
            description: Translation.tr("Headphones, keyboards, controllers")
            checked: Config.options?.osd?.connections?.bluetooth ?? true
            onToggled: checked => Config.setNestedValue("osd.connections.bluetooth", checked)
        }
        WSettingsSwitch {
            label: Translation.tr("USB devices")
            icon: "keyboard"
            description: Translation.tr("Mice, keyboards, controllers, cameras, phones, by name")
            checked: Config.options?.osd?.connections?.usb ?? true
            onToggled: checked => Config.setNestedValue("osd.connections.usb", checked)
        }
        WSettingsSwitch {
            label: Translation.tr("Charger")
            icon: "battery-charge"
            description: Translation.tr("Plugged in and on battery")
            checked: Config.options?.osd?.connections?.power ?? true
            onToggled: checked => Config.setNestedValue("osd.connections.power", checked)
        }
        WSettingsSwitch {
            label: Translation.tr("Sound output")
            icon: "headphones"
            description: Translation.tr("Headphones or speakers take over")
            checked: Config.options?.osd?.connections?.audio ?? true
            onToggled: checked => Config.setNestedValue("osd.connections.audio", checked)
        }
        WSettingsSwitch {
            label: Translation.tr("Displays")
            icon: "desktop"
            description: Translation.tr("A monitor plugged in or removed")
            checked: Config.options?.osd?.connections?.displays ?? true
            onToggled: checked => Config.setNestedValue("osd.connections.displays", checked)
        }
        WSettingsSwitch {
            label: Translation.tr("Drives and memory cards")
            icon: "folder"
            description: Translation.tr("Pendrives, external disks and SD cards, with their name and size")
            checked: Config.options?.osd?.connections?.drives ?? true
            onToggled: checked => Config.setNestedValue("osd.connections.drives", checked)
        }
    }
    
    WSettingsCard {
        title: Translation.tr("Lock Screen")
        icon: "lock-closed"

        WSettingsSwitch {
            setting: "lock.enableAnimation" // Ryoku: see WSettingsRow
            label: Translation.tr("Play live wallpapers on the lock screen")
            icon: "image"
            checked: Config.options?.lock?.enableAnimation ?? false
            onToggled: checked => Config.setNestedValue("lock.enableAnimation", checked)
        }
        WSettingsSwitch {
            setting: "lock.launchOnStartup" // Ryoku: see WSettingsRow
            label: Translation.tr("Lock when the session starts")
            icon: "lock-closed"
            checked: Config.options?.lock?.launchOnStartup ?? false
            onToggled: checked => Config.setNestedValue("lock.launchOnStartup", checked)
        }
        WSettingsSwitch {
            setting: "lock.security.requirePasswordToPower" // Ryoku: see WSettingsRow
            label: Translation.tr("Require password to power off/restart")
            icon: "power"
            checked: Config.options?.lock?.security?.requirePasswordToPower ?? false
            onToggled: checked => Config.setNestedValue("lock.security.requirePasswordToPower", checked)
        }
        WSettingsSwitch {
            setting: "lock.security.unlockKeyring" // Ryoku: see WSettingsRow
            label: Translation.tr("Unlock the keyring")
            icon: "key"
            checked: Config.options?.lock?.security?.unlockKeyring ?? true
            onToggled: checked => Config.setNestedValue("lock.security.unlockKeyring", checked)
        }
        
        WSettingsSwitch {
            setting: "waffles.lock.blur.enable" // Ryoku: see WSettingsRow
            label: Translation.tr("Enable blur")
            icon: "eye"
            description: Translation.tr("Blur background on lock screen")
            checked: Config.options?.waffles?.lock?.blur?.enable ?? true
            onToggled: checked => Config.setNestedValue("waffles.lock.blur.enable", checked)
        }
        
        WSettingsSpinBox {
            setting: "waffles.lock.blur.radius" // Ryoku: see WSettingsRow
            visible: Config.options?.waffles?.lock?.blur?.enable ?? true
            label: Translation.tr("Blur radius")
            icon: "eyedropper"
            from: 0; to: 200; stepSize: 10
            value: Config.options?.waffles?.lock?.blur?.radius ?? 100
            onValueChanged: Config.setNestedValue("waffles.lock.blur.radius", value)
        }
        
        WSettingsSwitch {
            setting: "waffles.lock.centerClock" // Ryoku: see WSettingsRow
            label: Translation.tr("Center clock")
            icon: "panel-left-contract"
            checked: Config.options?.waffles?.lock?.centerClock ?? true
            onToggled: checked => Config.setNestedValue("waffles.lock.centerClock", checked)
        }
        
        WSettingsSwitch {
            setting: "waffles.lock.showLockedText" // Ryoku: see WSettingsRow
            label: Translation.tr("Show 'Locked' text")
            icon: "lock-closed"
            checked: Config.options?.waffles?.lock?.showLockedText ?? true
            onToggled: checked => Config.setNestedValue("waffles.lock.showLockedText", checked)
        }

        WSettingsSwitch {
            setting: "waffles.lock.widgets.weather" // Ryoku: see WSettingsRow
            label: Translation.tr("Weather")
            icon: "weather-sunny"
            checked: Config.options?.waffles?.lock?.widgets?.weather ?? true
            onToggled: checked => Config.setNestedValue("waffles.lock.widgets.weather", checked)
        }

        WSettingsSwitch {
            setting: "waffles.lock.widgets.media" // Ryoku: see WSettingsRow
            label: Translation.tr("Media player")
            icon: "music-note-2"
            description: Translation.tr("While something plays or is paused")
            checked: Config.options?.waffles?.lock?.widgets?.media ?? true
            onToggled: checked => Config.setNestedValue("waffles.lock.widgets.media", checked)
        }

        WSettingsSwitch {
            setting: "waffles.lock.widgets.lyrics" // Ryoku: see WSettingsRow
            visible: Config.options?.waffles?.lock?.widgets?.media ?? true
            label: Translation.tr("Synced lyrics")
            icon: "text-font"
            description: Translation.tr("Under the player, once the song has them.")
            checked: Config.options?.waffles?.lock?.widgets?.lyrics ?? false
            onToggled: checked => Config.setNestedValue("waffles.lock.widgets.lyrics", checked)
        }

        WSettingsSwitch {
            setting: "waffles.lock.widgets.powerButtons" // Ryoku: see WSettingsRow
            label: Translation.tr("Power buttons")
            icon: "power"
            checked: Config.options?.waffles?.lock?.widgets?.powerButtons ?? true
            onToggled: checked => Config.setNestedValue("waffles.lock.widgets.powerButtons", checked)
        }
    }

    WSettingsCard {
        setting: "waffles.lock.notifications.enable" // Ryoku: see WSettingsRow
        collapsible: true
        expanded: false
        title: Translation.tr("Show notifications")
        icon: "alert"
        description: Translation.tr("Display recent notifications on the lock screen")
        toggle: true
        checked: Config.options?.waffles?.lock?.notifications?.enable ?? false
        onToggled: on => Config.setNestedValue("waffles.lock.notifications.enable", on)

        WSettingsSwitch {
            setting: "waffles.lock.notifications.showBody" // Ryoku: see WSettingsRow
            label: Translation.tr("Show notification body")
            icon: "eye"
            description: Translation.tr("Display message content. Disable for privacy.")
            checked: Config.options?.waffles?.lock?.notifications?.showBody ?? true
            onToggled: checked => Config.setNestedValue("waffles.lock.notifications.showBody", checked)
        }
        WSettingsSpinBox {
            setting: "waffles.lock.notifications.maxCount" // Ryoku: see WSettingsRow
            label: Translation.tr("Max notifications shown")
            icon: "list"
            from: 1; to: 10; stepSize: 1
            value: Config.options?.waffles?.lock?.notifications?.maxCount ?? 3
            onValueChanged: Config.setNestedValue("waffles.lock.notifications.maxCount", value)
        }
        WSettingsDropdown {
            setting: "waffles.lock.notifications.position" // Ryoku: see WSettingsRow
            label: Translation.tr("Notification position")
            icon: "panel-left-expand"
            description: Translation.tr("Where notifications appear on the lock screen")
            currentValue: Config.options?.waffles?.lock?.notifications?.position ?? "auto"
            options: [
                { value: "auto", displayName: Translation.tr("Auto") },
                { value: "center", displayName: Translation.tr("Center") },
                { value: "left", displayName: Translation.tr("Left") },
                { value: "right", displayName: Translation.tr("Right") }
            ]
            onSelected: newValue => Config.setNestedValue("waffles.lock.notifications.position", newValue)
        }
    }

    WSettingsCard {
        WSettingsDropdown {
            setting: "waffles.lock.clock.style" // Ryoku: see WSettingsRow
            label: Translation.tr("Clock style")
            icon: "arrow-clockwise"
            description: Translation.tr("Visual style for the lock screen clock")
            currentValue: Config.options?.waffles?.lock?.clock?.style ?? "default"
            options: [
                { value: "default", displayName: Translation.tr("Default") },
                { value: "minimal", displayName: Translation.tr("Minimal") },
                { value: "analog", displayName: Translation.tr("Analog") }
            ]
            onSelected: newValue => Config.setNestedValue("waffles.lock.clock.style", newValue)
        }

        WSettingsDropdown {
            setting: "waffles.lock.clock.position" // Ryoku: see WSettingsRow
            label: Translation.tr("Clock position")
            icon: "pin"
            description: Translation.tr("Where the clock appears on the lock screen")
            currentValue: Config.options?.waffles?.lock?.clock?.position ?? "topCenter"
            options: [
                { value: "topCenter", displayName: Translation.tr("Top center") },
                { value: "center", displayName: Translation.tr("Center") },
                { value: "topLeft", displayName: Translation.tr("Top Left") },
                { value: "bottomLeft", displayName: Translation.tr("Bottom Left") }
            ]
            onSelected: newValue => Config.setNestedValue("waffles.lock.clock.position", newValue)
        }

        WSettingsSwitch {
            setting: "waffles.lock.status.enable" // Ryoku: see WSettingsRow
            label: Translation.tr("Show status indicators")
            icon: "info"
            description: Translation.tr("Show WiFi, Bluetooth, volume and battery on the lock screen")
            checked: Config.options?.waffles?.lock?.status?.enable ?? true
            onToggled: checked => Config.setNestedValue("waffles.lock.status.enable", checked)
        }

        WSettingsSwitch {
            setting: "waffles.lock.dim.enable" // Ryoku: see WSettingsRow
            label: Translation.tr("Dim wallpaper")
            icon: "dark-theme"
            description: Translation.tr("Apply a dark overlay to the wallpaper for better contrast")
            checked: Config.options?.waffles?.lock?.dim?.enable ?? false
            onToggled: checked => Config.setNestedValue("waffles.lock.dim.enable", checked)
        }

        WSettingsSlider {
            setting: "waffles.lock.dim.opacity" // Ryoku: see WSettingsRow
            visible: Config.options?.waffles?.lock?.dim?.enable ?? false
            label: Translation.tr("Dim amount")
            icon: "brightness-high"
            description: Translation.tr("How much to dim the wallpaper")
            from: 10
            to: 80
            stepSize: 5
            value: Math.round((Config.options?.waffles?.lock?.dim?.opacity ?? 0.3) * 100)
            onMoved: Config.setNestedValue("waffles.lock.dim.opacity", value / 100)
            suffix: "%"
        }
    }

    WSettingsCard {
        id: loginCard
        title: Translation.tr("Login screen")
        icon: "key"
        readonly property string missingTheme: Translation.tr("Not installed yet: run Shima's setup and choose Extras, Install ii-pixel-sddm.")
        // Ryoku draws the login screen and keeps its editor.
        WSettingsDropdown {
            setting: "lock.loginScreen" // Ryoku: see WSettingsRow
            enabled: MaterialThemeLoader.loginScreenInstalled
            label: Translation.tr("Login screen")
            icon: "key"
            description: MaterialThemeLoader.loginScreenInstalled
                ? "SDDM · " + Translation.tr("Where you sign in after starting the computer. Automatic wears the look of the family you use.")
                : loginCard.missingTheme
            currentValue: Config.options?.lock?.loginScreen ?? "auto"
            options: [
                { value: "auto", displayName: Translation.tr("Automatic") },
                { value: "classic", displayName: Translation.tr("Classic") },
                { value: "iris", displayName: Translation.tr("Shima") },
                { value: "waffle", displayName: Translation.tr("Waffle") },
                { value: "nihil", displayName: Translation.tr("NiHiL") },
                { value: "ansi", displayName: "ANSi" }
            ]
            onSelected: newValue => Config.setNestedValue("lock.loginScreen", newValue)
        }

        WSettingsDropdown {
            setting: "lock.loginStyle" // Ryoku: see WSettingsRow
            readonly property string look: Config.options?.lock?.loginScreen ?? "auto"
            visible: MaterialThemeLoader.loginScreenInstalled
                && (look === "iris" || (look === "auto" && (Config.options?.panelFamily ?? "ii") === "iris"))
            label: Translation.tr("Login style")
            icon: "image"
            description: Translation.tr("Cover shows your picture sharp, Frame hangs it in a mat, Lens cuts the time out of it.")
            currentValue: Config.options?.lock?.loginStyle ?? "lens"
            options: [
                { value: "cover", displayName: Translation.tr("Cover") },
                { value: "frame", displayName: Translation.tr("Frame") },
                { value: "lens", displayName: Translation.tr("Lens") }
            ]
            onSelected: newValue => Config.setNestedValue("lock.loginStyle", newValue)
        }
    }

    WSettingsCard {
        title: Translation.tr("Screen Recording")
        icon: "record"

        WSettingsRow {
            label: !root.recordingCapabilitiesLoaded ? Translation.tr("Detecting recorder capabilities")
                : root.gpuRecordingAvailable ? Translation.tr("Hardware acceleration available")
                : root.softwareRecordingAvailable ? Translation.tr("Software encoding available.")
                : Translation.tr("GPU Screen Recorder unavailable.")
            icon: !root.recordingCapabilitiesLoaded ? "settings" : (root.gpuRecordingAvailable ? "desktop" : "record")
            description: "GPU Screen Recorder"
        }

        WSettingsRow {
            label: Translation.tr("Preferred codec")
            icon: "record"
            description: Translation.tr("Auto currently resolves to %1").arg(root.videoCodecDisplayName(root.preferredVideoCodec))
        }

        WSettingsDropdown {
            setting: "screenRecord.qualityPreset" // Ryoku: see WSettingsRow
            label: Translation.tr("Quality preset")
            icon: "options"
            description: Translation.tr("Trade off file size and output quality")
            currentValue: Config.options?.screenRecord?.qualityPreset ?? "balanced"
            options: root.recordingQualityPresetOptions
            onSelected: newValue => {
                if (newValue === "custom")
                    Config.setNestedValue("screenRecord.qualityPreset", "custom")
                else
                    root.applyRecordingPreset(newValue)
            }
        }

        WSettingsDropdown {
            label: Translation.tr("Acceleration")
            icon: "flash-on"
            description: Translation.tr("Auto picks the best path for your hardware")
            currentValue: Config.options?.screenRecord?.accelerationMode ?? "auto"
            options: root.recordingAccelerationOptions
            onSelected: newValue => root.setRecordingConfig("screenRecord.accelerationMode", newValue)
        }

        WSettingsDropdown {
            label: Translation.tr("Recording audio")
            icon: "speaker"
            description: Translation.tr("Choose whether recordings include system audio, microphone, both, or no audio")
            currentValue: root.recordingAudioMode
            options: root.recordingAudioModeOptions
            onSelected: newValue => RecorderStatus.setConfiguredAudioMode(newValue)
        }

        WSettingsRow {
            visible: root.recordingAudioMode === "both"
            label: Translation.tr("System + microphone")
            icon: root.audioMixAvailable ? "speaker-settings" : "info"
            description: root.audioMixAvailable
                ? Translation.tr("GPU Screen Recorder mixes system audio and microphone directly.")
                : Translation.tr("System and microphone audio cannot be combined on this setup. Recording will continue with whichever source is available")
        }

        WSettingsDropdown {
            visible: root.recordingAudioMode === "system" || root.recordingAudioMode === "both"
            label: Translation.tr("System audio source")
            icon: "speaker"
            description: Translation.tr("Auto follows the current default output device")
            currentValue: RecorderStatus.configuredSystemAudioSource
            options: root.availableSystemAudioSourceOptions()
            onSelected: newValue => RecorderStatus.setConfiguredSystemAudioSource(newValue)
        }

        WSettingsDropdown {
            visible: root.recordingAudioMode === "microphone" || root.recordingAudioMode === "both"
            label: Translation.tr("Microphone source")
            icon: "mic"
            description: Translation.tr("Auto follows the current default microphone")
            currentValue: RecorderStatus.configuredMicrophoneSource
            options: root.availableMicrophoneSourceOptions()
            onSelected: newValue => RecorderStatus.setConfiguredMicrophoneSource(newValue)
        }

        WSettingsTextField {
            label: Translation.tr("Recordings folder")
            icon: "folder"
            description: Translation.tr("Leave empty to use the Videos folder")
            placeholderText: Translation.tr("e.g. /home/you/Videos/Recordings")
            text: Config.options?.screenRecord?.savePath ?? ""
            onTextEdited: newText => root.setRecordingConfig("screenRecord.savePath", newText)
        }

        WSettingsSwitch {
            label: Translation.tr("Save screenshots as files")
            icon: "image"
            description: Translation.tr("Off, a shot only goes to the clipboard.")
            checked: Config.options?.regionSelector?.saveToDisk ?? true
            onToggled: checked => Config.setNestedValue("regionSelector.saveToDisk", checked)
        }

        WSettingsTextField {
            visible: Config.options?.regionSelector?.saveToDisk ?? true
            label: Translation.tr("Screenshots folder")
            icon: "image"
            description: Translation.tr("Leave empty to use Pictures/Screenshots")
            placeholderText: Translation.tr("e.g. /home/you/Pictures/Screenshots")
            text: Config.options?.regionSelector?.savePath ?? ""
            onTextEdited: newText => Config.setNestedValue("regionSelector.savePath", newText)
        }

        WSettingsTextField {
            setting: "screenRecord.recordingNameFormat" // Ryoku: see WSettingsRow
            label: Translation.tr("Filename format")
            icon: "text-font"
            description: Translation.tr("date(1) tokens for recording filenames (without extension)")
            placeholderText: "recording_%Y-%m-%d_%H.%M.%S"
            text: Config.options?.screenRecord?.recordingNameFormat ?? "recording_%Y-%m-%d_%H.%M.%S"
            onTextEdited: newText => Config.setNestedValue("screenRecord.recordingNameFormat", newText)
        }

        WSettingsSwitch {
            setting: "screenRecord.enableFallback" // Ryoku: see WSettingsRow
            label: Translation.tr("Allow H.264 software encoding fallback")
            icon: "arrow-sync"
            description: Translation.tr("Allow H.264 software encoding when GPU encoding is unavailable.")
            checked: Config.options?.screenRecord?.enableFallback ?? true
            onToggled: checked => root.setRecordingConfig("screenRecord.enableFallback", checked)
        }
    }

    WSettingsCard {
        setting: "screenRecord.discordCompress.enabled" // Ryoku: see WSettingsRow
        collapsible: true
        expanded: false
        title: Translation.tr("Compress recordings for Discord")
        icon: "record"
        description: Translation.tr("Creates a separate H.264 copy that fits Discord upload limits")
        toggle: true
        checked: Config.options?.screenRecord?.discordCompress?.enabled ?? false
        onToggled: on => Config.setNestedValue("screenRecord.discordCompress.enabled", on)

        WSettingsDropdown {
            setting: "screenRecord.discordCompress.targetSizeMb" // Ryoku: see WSettingsRow
            label: Translation.tr("Discord target size")
            icon: "pulse"
            description: Translation.tr("10 MB fits Discord Free")
            currentValue: Config.options?.screenRecord?.discordCompress?.targetSizeMb ?? 10
            options: root.recordingDiscordTargetSizeOptions
            onSelected: newValue => Config.setNestedValue("screenRecord.discordCompress.targetSizeMb", newValue)
        }
        WSettingsDropdown {
            setting: "screenRecord.discordCompress.maxDimension" // Ryoku: see WSettingsRow
            label: Translation.tr("Discord max dimension")
            icon: "screenshot"
            description: Translation.tr("Lower values help long clips fit without becoming a pixel smoothie")
            currentValue: Config.options?.screenRecord?.discordCompress?.maxDimension ?? 1280
            options: root.recordingDiscordDimensionOptions
            onSelected: newValue => Config.setNestedValue("screenRecord.discordCompress.maxDimension", newValue)
        }
        WSettingsDropdown {
            setting: "screenRecord.discordCompress.preset" // Ryoku: see WSettingsRow
            label: Translation.tr("Discord encoder speed")
            icon: "arrow-clockwise"
            description: Translation.tr("Slower is smaller and cleaner")
            currentValue: Config.options?.screenRecord?.discordCompress?.preset ?? "slow"
            options: root.recordingSoftwarePresetOptions
            onSelected: newValue => Config.setNestedValue("screenRecord.discordCompress.preset", newValue)
        }
        WSettingsDropdown {
            setting: "screenRecord.discordCompress.audioBitrateKbps" // Ryoku: see WSettingsRow
            label: Translation.tr("Discord audio bitrate")
            icon: "speaker"
            description: Translation.tr("Automatically reduced when video needs the budget")
            currentValue: Config.options?.screenRecord?.discordCompress?.audioBitrateKbps ?? 96
            options: root.recordingAudioBitrateOptions
            onSelected: newValue => Config.setNestedValue("screenRecord.discordCompress.audioBitrateKbps", newValue)
        }
        WSettingsSwitch {
            setting: "screenRecord.discordCompress.onlyIfNeeded" // Ryoku: see WSettingsRow
            label: Translation.tr("Skip compression when already under target")
            icon: "checkmark"
            checked: Config.options?.screenRecord?.discordCompress?.onlyIfNeeded ?? true
            onToggled: checked => Config.setNestedValue("screenRecord.discordCompress.onlyIfNeeded", checked)
        }
    }

    WSettingsCard {
        WSettingsDropdown {
            visible: root.customRecordingPreset
            label: Translation.tr("Video codec")
            icon: "record"
            currentValue: Config.options?.screenRecord?.videoCodec ?? "auto"
            options: root.availableVideoCodecOptions()
            onSelected: newValue => root.setRecordingConfig("screenRecord.videoCodec", newValue)
        }

        WSettingsDropdown {
            visible: root.customRecordingPreset
            label: Translation.tr("Frame rate")
            icon: "arrow-clockwise"
            currentValue: Config.options?.screenRecord?.fps ?? 60
            options: root.recordingFpsOptions
            onSelected: newValue => root.setRecordingConfig("screenRecord.fps", newValue)
        }

        WSettingsDropdown {
            visible: root.customRecordingPreset
            label: Translation.tr("Bitrate mode")
            icon: "pulse"
            currentValue: Config.options?.screenRecord?.bitrateMode ?? "qp"
            options: root.recordingBitrateModeOptions
            onSelected: newValue => root.setRecordingConfig("screenRecord.bitrateMode", newValue)
        }

        WSettingsDropdown {
            visible: root.customRecordingPreset && (Config.options?.screenRecord?.bitrateMode ?? "qp") !== "cbr"
            label: Translation.tr("Quality")
            icon: "pulse"
            currentValue: Config.options?.screenRecord?.videoQuality ?? "high"
            options: root.recordingQualityOptions
            onSelected: newValue => root.setRecordingConfig("screenRecord.videoQuality", newValue)
        }

        WSettingsDropdown {
            visible: root.customRecordingPreset && (Config.options?.screenRecord?.bitrateMode ?? "qp") === "cbr"
            label: Translation.tr("Video bitrate")
            icon: "pulse"
            currentValue: Config.options?.screenRecord?.videoBitrateKbps ?? 12000
            options: root.recordingVideoBitrateOptions
            onSelected: newValue => root.setRecordingConfig("screenRecord.videoBitrateKbps", newValue)
        }

        WSettingsDropdown {
            visible: root.customRecordingPreset
            label: Translation.tr("Frame rate mode")
            icon: "pulse"
            currentValue: Config.options?.screenRecord?.frameRateMode ?? "vfr"
            options: root.recordingFrameRateModeOptions
            onSelected: newValue => root.setRecordingConfig("screenRecord.frameRateMode", newValue)
        }

        WSettingsDropdown {
            setting: "screenRecord.pixelFormat" // Ryoku: see WSettingsRow
            visible: root.customRecordingPreset
            label: Translation.tr("Pixel format")
            icon: "pulse"
            currentValue: Config.options?.screenRecord?.pixelFormat ?? "yuv420p"
            options: root.recordingPixelFormatOptions
            onSelected: newValue => root.setRecordingConfig("screenRecord.pixelFormat", newValue)
        }

        WSettingsDropdown {
            visible: root.customRecordingPreset
            label: Translation.tr("Audio codec")
            icon: "mic"
            currentValue: Config.options?.screenRecord?.audioCodec ?? "aac"
            options: root.availableAudioCodecOptions()
            onSelected: newValue => root.setRecordingConfig("screenRecord.audioCodec", newValue)
        }

        WSettingsDropdown {
            visible: root.customRecordingPreset
            label: Translation.tr("Audio bitrate")
            icon: "pulse"
            currentValue: Config.options?.screenRecord?.audioBitrateKbps ?? 192
            options: root.recordingAudioBitrateOptions
            onSelected: newValue => root.setRecordingConfig("screenRecord.audioBitrateKbps", newValue)
        }

    }
}
