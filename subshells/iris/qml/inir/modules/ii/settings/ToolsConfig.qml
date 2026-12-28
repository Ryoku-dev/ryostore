import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import inir.services
import inir.modules.common
import inir.modules.common.functions
import inir.modules.common.widgets
import inir.modules.ii.kit

ContentPage {
    id: root
    settingsPageIndex: 6
    settingsPageName: Translation.tr("Tools")
    // Under iRiS, what iRiS Settings › Screenshots & Recording already sets (notifications, text language, Japanese
    // lookup, Anki and its deck, snapping to windows) is not shown twice.
    readonly property bool irisFamily: (Config.options?.panelFamily ?? "ii") === "iris"
    property string activeSection: "recording"

    function activateSettingsSearchSection(section: string): bool {
        const label = String(section || "").toLowerCase().trim()
        const sections = {
            "screen recording": "recording",
            "region selector (screen snipping/google lens)": "snipping",
            "snipping & ocr": "snipping",
            "crosshair overlay": "crosshair",
            "overlay: discord": "discord",
            "on-screen display": "osd"
        }
        const target = sections[label] ?? ""
        if (!target)
            return false
        root.activeSection = target
        return true
    }

    SettingsTaskNavigator {
        icon: "build"
        title: Translation.tr("Tools")
        description: Translation.tr("Configure capture, OCR and utility tools without mixing unrelated controls.")
        summary: Translation.tr("Recording · snipping & OCR · crosshair · Discord · OSD")
        currentValue: root.activeSection
        onSelected: value => root.activeSection = value
        options: [
            { displayName: Translation.tr("Recording"), icon: "screen_record", value: "recording" },
            { displayName: Translation.tr("Snipping"), icon: "screenshot_frame_2", value: "snipping" },
            { displayName: Translation.tr("Crosshair"), icon: "point_scan", value: "crosshair" },
            { displayName: Translation.tr("Discord"), icon: "forum", value: "discord" },
            { displayName: Translation.tr("OSD"), icon: "voting_chip", value: "osd" }
        ]
    }

    property bool recordingCapabilitiesLoaded: false
    property var detectedVideoCodecs: []
    property var detectedAudioCodecs: []
    property var detectedAudioSources: []
    property string detectedDefaultSink: ""
    property string detectedDefaultSource: ""
    property bool audioMixAvailable: false
    property string captureFolderTarget: "recordings"
    property bool showAdvancedOcr: false
    property bool showAdvancedJapanese: false
    property bool showAdvancedAnki: false
    property bool showAnki: false
    readonly property bool japaneseOn: Config.options?.regionSelector?.japaneseLookup?.enabled ?? true

    readonly property string recordingAudioMode: RecorderStatus.configuredAudioMode
    readonly property string effectiveRecordingPath: {
        const configured = String(Config.getNestedValue("screenRecord.savePath", ""))
        return configured.length > 0 ? configured : Directories.videosPath
    }
    readonly property string effectiveScreenshotPath: Directories.screenshotsPath
    readonly property string detectedDefaultAudioSource: detectedDefaultSink.length > 0 ? `${detectedDefaultSink}.monitor` : ""
    readonly property var ocrLanguageOptions: [
        { value: "auto", displayName: Translation.tr("Auto (system language)") },
        { value: "eng", displayName: Translation.tr("English") },
        { value: "spa", displayName: Translation.tr("Spanish") },
        { value: "rus", displayName: Translation.tr("Russian") },
        { value: "jpn", displayName: Translation.tr("Japanese") },
        { value: "jpn_vert", displayName: Translation.tr("Japanese (vertical)") },
        { value: "chi_sim", displayName: Translation.tr("Chinese (Simplified)") },
        { value: "chi_sim_vert", displayName: Translation.tr("Chinese (Simplified, vertical)") },
        { value: "chi_tra", displayName: Translation.tr("Chinese (Traditional)") },
        { value: "chi_tra_vert", displayName: Translation.tr("Chinese (Traditional, vertical)") },
        { value: "eng+spa", displayName: Translation.tr("English + Spanish") },
        { value: "jpn+eng", displayName: Translation.tr("Japanese + English") }
    ]

    readonly property var ocrTranslationTargetOptions: [
        { value: "auto", displayName: Translation.tr("Auto (UI/system language)") },
        { value: "en", displayName: Translation.tr("English") },
        { value: "es", displayName: Translation.tr("Spanish") }
    ]

    readonly property var recordingAudioModeOptions: [
        { value: "none", displayName: Translation.tr("No audio") },
        { value: "system", displayName: Translation.tr("System audio") },
        { value: "microphone", displayName: Translation.tr("Microphone") },
        { value: "both", displayName: Translation.tr("System + microphone") }
    ]

    function openCaptureFolderDialog(target: string): void {
        root.captureFolderTarget = target
        captureFolderDialog.open()
    }

    FilePickerDialog {

        selectFolder: true
        id: captureFolderDialog
        title: root.captureFolderTarget === "screenshots"
            ? Translation.tr("Select screenshots folder")
            : Translation.tr("Select recordings folder")
        currentFolder: `file://${root.captureFolderTarget === "screenshots"
            ? root.effectiveScreenshotPath : root.effectiveRecordingPath}`
        onAccepted: {
            const path = FileUtils.trimFileProtocol(String(selectedFolder))
            Config.setNestedValue(root.captureFolderTarget === "screenshots"
                ? "regionSelector.savePath" : "screenRecord.savePath", path)
        }
    }

    SettingsNativeDialogGuard {
        dialog: captureFolderDialog
        dialogKey: "tools-capture-folder"
    }

    FilePickerDialog {
        id: japaneseDictionaryDialog
        title: Translation.tr("Import Yomitan Japanese dictionary")
        nameFilters: [Translation.tr("Yomitan dictionaries") + " (*.zip)", Translation.tr("All files") + " (*)"]
        onAccepted: JapaneseDictionary.importArchive(FileUtils.trimFileProtocol(String(selectedFile)))
    }

    SettingsNativeDialogGuard {
        dialog: japaneseDictionaryDialog
        dialogKey: "tools-japanese-dictionary"
    }
    property bool gpuRecordingAvailable: false
    property bool softwareRecordingAvailable: false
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

    function choiceIndex(options, value) {
        for (let i = 0; i < options.length; ++i) {
            if (options[i].value === value)
                return i
        }
        return options.length > 0 ? 0 : -1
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
        } catch (e) {
            detectedVideoCodecs = []
            detectedAudioCodecs = []
            detectedAudioSources = []
            detectedDefaultSink = ""
            detectedDefaultSource = ""
            audioMixAvailable = false
            gpuRecordingAvailable = false
            softwareRecordingAvailable = false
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


    // One setting = one tile in the page's segmented list, painted and padded like ConfigSpinBox's.
    component SettingTile: Item {
        id: tile
        default property alias content: tileRow.data
        readonly property string settingsTileRole: "tile"
        property bool tileTop: true
        property bool tileBottom: true
        Layout.fillWidth: true
        implicitHeight: Math.max(SettingsMaterialPreset.rowMinHeight, tileRow.implicitHeight + SettingsMaterialPreset.tilePaddingY * 2)

        Rectangle {
            anchors.fill: parent
            color: SettingsMaterialPreset.tileColor
            topLeftRadius: tile.tileTop ? SettingsMaterialPreset.tileOuterRadius : SettingsMaterialPreset.tileInnerRadius
            topRightRadius: topLeftRadius
            bottomLeftRadius: tile.tileBottom ? SettingsMaterialPreset.tileOuterRadius : SettingsMaterialPreset.tileInnerRadius
            bottomRightRadius: bottomLeftRadius
        }
        RowLayout {
            id: tileRow
            anchors {
                fill: parent
                leftMargin: SettingsMaterialPreset.tilePaddingX
                rightMargin: SettingsMaterialPreset.tilePaddingX
                topMargin: SettingsMaterialPreset.tilePaddingY
                bottomMargin: SettingsMaterialPreset.tilePaddingY
            }
            spacing: SettingsMaterialPreset.tilePaddingX
        }
    }

    // A folder is one row: its name and path, then what you can do with it. Two half-width slabs under the path
    // read as the setting itself.
    component FolderRow: SettingTile {
        id: folderRow
        required property string title
        required property string path
        required property string openLabel
        property var setting: ""
        readonly property RyokuGate ryoku: RyokuGate { setting: folderRow.setting; row: folderRow } // Ryoku: see RyokuGate
        signal changeRequested()

        MaterialSymbol {
            text: "folder"
            iconSize: SettingsMaterialPreset.iconSize
            color: SettingsMaterialPreset.supportingColor
        }
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2
            StyledText {
                text: folderRow.title
                font.pixelSize: SettingsMaterialPreset.labelSize
                color: SettingsMaterialPreset.labelColor
            }
            StyledText {
                Layout.fillWidth: true
                text: Directories.shortHomePath(folderRow.path)
                font.pixelSize: SettingsMaterialPreset.supportingSize
                color: SettingsMaterialPreset.supportingColor
                elide: Text.ElideMiddle
            }
        }
        SettingResetMark { setting: folderRow.setting }
        RowLayout {
            spacing: 8
            RippleButtonWithIcon {
                materialIcon: "folder_open"
                mainText: Translation.tr("Open")
                onClicked: ShellExec.openDirectory(folderRow.path, folderRow.openLabel)
            }
            RippleButtonWithIcon {
                materialIcon: "drive_file_move"
                mainText: Translation.tr("Change")
                onClicked: folderRow.changeRequested()
            }
        }
    }

    // A choice from a list is a row like every other setting: what it is on the left, the menu on the right.
    // Full-width menus under their labels turned the page into a stack of slabs.
    component RecordingDropdownField: SettingTile {
        id: field
        required property string title
        required property string description
        required property var options
        required property var currentValue
        property bool fieldEnabled: true
        // The option it sets, taken the way a pick from the list is.
        property var setting: ""
        readonly property RyokuGate ryoku: RyokuGate { setting: field.setting; row: field } // Ryoku: see RyokuGate
        readonly property SettingDefault factoryState: SettingDefault {
            setting: field.setting
            apply: value => field.selected(value)
            describe: value => field.options[root.choiceIndex(field.options, value)]?.displayName ?? ""
        }
        signal selected(var newValue)

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2

            StyledText {
                Layout.fillWidth: true
                text: field.title
                font.pixelSize: SettingsMaterialPreset.labelSize
                color: SettingsMaterialPreset.labelColor
                wrapMode: Text.WordWrap
            }
            StyledText {
                Layout.fillWidth: true
                visible: field.description.length > 0
                text: field.description
                color: SettingsMaterialPreset.supportingColor
                font.pixelSize: SettingsMaterialPreset.supportingSize
                wrapMode: Text.WordWrap
            }
        }

        SettingResetMark {
            Layout.alignment: Qt.AlignVCenter
            states: [field.factoryState]
        }

        StyledComboBox {
            Layout.preferredWidth: Math.round(240 * Appearance.fontSizeScale)
            Layout.alignment: Qt.AlignVCenter
            enabled: field.fieldEnabled
            model: field.options
            textRole: "displayName"
            currentIndex: root.choiceIndex(field.options, field.currentValue)
            onActivated: index => {
                if (index >= 0 && index < field.options.length)
                    field.selected(field.options[index].value)
            }
        }
    }

    Process {
        id: recordingCapabilityProbe
        running: true
        command: Directories.recordCommand.concat(["--probe-capabilities"])
        stdout: StdioCollector {
            id: recordingCapabilityCollector
            onStreamFinished: root.updateRecordingCapabilities(recordingCapabilityCollector.text)
        }
        onExited: (exitCode) => {
            if (exitCode !== 0 && !root.recordingCapabilitiesLoaded)
                root.recordingCapabilitiesLoaded = true
        }
    }

    function applyRecordingPreset(preset) {
        RecorderStatus.applyQualityPreset(preset)
    }

    SettingsTaskLoader {
        requested: root.activeSection === "recording"
        sourceComponent: Component {
            SettingsCardSection {
                id: screenRecordSection
                settingsTaskSection: "recording"
                expanded: true
                icon: "screen_record"
                title: Translation.tr("Screen recording")

        readonly property bool isCustomPreset: true // Ryoku: its recorder has no presets, the details always count

        SettingsGroup {
            SettingsSwitch {
                setting: "screenRecord.showOsd"
                buttonIcon: "pip"
                text: Translation.tr("Show recording overlay")
                checked: Config.options?.screenRecord?.showOsd ?? false
                onCheckedChanged: {
                    Config.setNestedValue("screenRecord.showOsd", checked)
                    let panels = [...(Config.options?.enabledPanels ?? [])]
                    const idx = panels.indexOf("iiRecordingOsd")
                    if (checked && idx === -1) {
                        panels.push("iiRecordingOsd")
                        Config.setNestedValue("enabledPanels", panels)
                    } else if (!checked && idx !== -1) {
                        panels.splice(idx, 1)
                        Config.setNestedValue("enabledPanels", panels)
                    }
                }
            }

            SettingsSwitch {
                setting: "screenRecord.recordingOsd.autoHide"
                buttonIcon: "mouse"
                text: Translation.tr("Auto-hide recording OSD")
                checked: Config.options?.screenRecord?.recordingOsd?.autoHide ?? false
                onCheckedChanged: Config.setNestedValue("screenRecord.recordingOsd.autoHide", checked)
            }

            SettingsSwitch {
                setting: "screenRecord.showNotifications"
                visible: !root.irisFamily
                buttonIcon: "notifications"
                text: Translation.tr("Recording notifications")
                checked: Config.options?.screenRecord?.showNotifications ?? true
                onCheckedChanged: Config.setNestedValue("screenRecord.showNotifications", checked)
            }

            FolderRow {
                setting: "screenRecord.savePath"
                title: Translation.tr("Recording folder")
                path: root.effectiveRecordingPath
                openLabel: Translation.tr("Open recordings folder")
                onChangeRequested: root.openCaptureFolderDialog("recordings")
            }

            ConfigRow {
                uniform: true

                RecordingDropdownField {
                    setting: "screenRecord.qualityPreset"
                    title: Translation.tr("Quality preset")
                    description: Translation.tr("Tradeoff between file size and quality.")
                    options: root.recordingQualityPresetOptions
                    currentValue: Config.options?.screenRecord?.qualityPreset ?? "balanced"
                    onSelected: newValue => {
                        if (newValue === "custom")
                            Config.setNestedValue("screenRecord.qualityPreset", "custom")
                        else
                            root.applyRecordingPreset(newValue)
                    }
                }

                RecordingDropdownField {
                    setting: "screenRecord.accelerationMode"
                    title: Translation.tr("Acceleration")
                    description: !root.recordingCapabilitiesLoaded ? Translation.tr("Detecting available encoders…")
                        : root.gpuRecordingAvailable ? Translation.tr("GPU recording available. Hardware acceleration will be used when possible.")
                        : root.softwareRecordingAvailable ? Translation.tr("Software encoding available.") : Translation.tr("GPU Screen Recorder unavailable.")
                    options: root.recordingAccelerationOptions
                    currentValue: Config.options?.screenRecord?.accelerationMode ?? "auto"
                    onSelected: newValue => root.setRecordingConfig("screenRecord.accelerationMode", newValue)
                }
            }

            SettingsSwitch {
                setting: "screenRecord.enableFallback"
                buttonIcon: "swap_horiz"
                text: Translation.tr("Allow H.264 software encoding fallback")
                checked: Config.options?.screenRecord?.enableFallback ?? true
                onToggledByUser: checked => root.setRecordingConfig("screenRecord.enableFallback", checked)
            }

            ContentSubsection {
                title: Translation.tr("Audio capture")

                RecordingDropdownField {
                    setting: "screenRecord.audioMode"
                    title: Translation.tr("Recording audio")
                    description: Translation.tr("Choose whether recordings include system audio, microphone, both, or no audio.")
                    options: root.recordingAudioModeOptions
                    currentValue: root.recordingAudioMode
                    onSelected: newValue => RecorderStatus.setConfiguredAudioMode(newValue)
                }

                NoticeBox {
                    Layout.fillWidth: true
                    visible: root.recordingAudioMode === "both"
                    materialIcon: root.audioMixAvailable ? "instant_mix" : "warning"
                    text: root.audioMixAvailable
                        ? Translation.tr("GPU Screen Recorder mixes system audio and microphone directly.")
                        : Translation.tr("System and microphone audio cannot be combined on this setup. Recording will continue with whichever source is available.")
                }

                RecordingDropdownField {
                    setting: "screenRecord.systemAudioSource"
                    visible: root.recordingAudioMode === "system" || root.recordingAudioMode === "both"
                    title: Translation.tr("System audio source")
                    description: Translation.tr("Auto follows the current default output device.")
                    options: root.availableSystemAudioSourceOptions()
                    currentValue: RecorderStatus.configuredSystemAudioSource
                    onSelected: newValue => RecorderStatus.setConfiguredSystemAudioSource(newValue)
                }

                RecordingDropdownField {
                    setting: "screenRecord.microphoneSource"
                    visible: root.recordingAudioMode === "microphone" || root.recordingAudioMode === "both"
                    title: Translation.tr("Microphone source")
                    description: Translation.tr("Auto follows the current default microphone.")
                    options: root.availableMicrophoneSourceOptions()
                    currentValue: RecorderStatus.configuredMicrophoneSource
                    onSelected: newValue => RecorderStatus.setConfiguredMicrophoneSource(newValue)
                }
            }

            ContentSubsection {
                title: Translation.tr("Discord compression")

                SettingsSwitch {
                    setting: "screenRecord.discordCompress.enabled"
                    buttonIcon: "compress"
                    text: Translation.tr("Compress recordings for Discord")
                    checked: Config.options?.screenRecord?.discordCompress?.enabled ?? false
                    onCheckedChanged: Config.setNestedValue("screenRecord.discordCompress.enabled", checked)
                    StyledToolTip {
                        text: Translation.tr("Creates a separate Discord-ready copy after recording")
                    }
                }

                NoticeBox {
                    visible: Config.options?.screenRecord?.discordCompress?.enabled ?? false
                    Layout.fillWidth: true
                    materialIcon: "info"
                    text: Translation.tr("Uses two-pass H.264 compression and keeps the original recording untouched. Your CPU gets exercise, not a demolition derby.")
                }

                ConfigRow {
                    visible: Config.options?.screenRecord?.discordCompress?.enabled ?? false
                    uniform: true

                    RecordingDropdownField {
                        setting: "screenRecord.discordCompress.targetSizeMb"
                        title: Translation.tr("Target size")
                        description: Translation.tr("10 MB fits Discord Free. A safety margin is applied automatically.")
                        options: root.recordingDiscordTargetSizeOptions
                        currentValue: Config.options?.screenRecord?.discordCompress?.targetSizeMb ?? 10
                        onSelected: newValue => Config.setNestedValue("screenRecord.discordCompress.targetSizeMb", newValue)
                    }

                    RecordingDropdownField {
                        setting: "screenRecord.discordCompress.maxDimension"
                        title: Translation.tr("Max dimension")
                        description: Translation.tr("Lower values help long clips fit without turning into soup.")
                        options: root.recordingDiscordDimensionOptions
                        currentValue: Config.options?.screenRecord?.discordCompress?.maxDimension ?? 1280
                        onSelected: newValue => Config.setNestedValue("screenRecord.discordCompress.maxDimension", newValue)
                    }
                }

                ConfigRow {
                    visible: Config.options?.screenRecord?.discordCompress?.enabled ?? false
                    uniform: true

                    RecordingDropdownField {
                        setting: "screenRecord.discordCompress.preset"
                        title: Translation.tr("Encoder speed")
                        description: Translation.tr("Slower is smaller and cleaner, because physics remains annoying.")
                        options: root.recordingSoftwarePresetOptions
                        currentValue: Config.options?.screenRecord?.discordCompress?.preset ?? "slow"
                        onSelected: newValue => Config.setNestedValue("screenRecord.discordCompress.preset", newValue)
                    }

                    RecordingDropdownField {
                        setting: "screenRecord.discordCompress.audioBitrateKbps"
                        title: Translation.tr("Audio bitrate")
                        description: Translation.tr("Automatically reduced if the clip needs more video budget.")
                        options: root.recordingAudioBitrateOptions
                        currentValue: Config.options?.screenRecord?.discordCompress?.audioBitrateKbps ?? 96
                        onSelected: newValue => Config.setNestedValue("screenRecord.discordCompress.audioBitrateKbps", newValue)
                    }
                }

                SettingsSwitch {
                    setting: "screenRecord.discordCompress.onlyIfNeeded"
                    visible: Config.options?.screenRecord?.discordCompress?.enabled ?? false
                    buttonIcon: "done_all"
                    text: Translation.tr("Skip compression when already under target")
                    checked: Config.options?.screenRecord?.discordCompress?.onlyIfNeeded ?? true
                    onCheckedChanged: Config.setNestedValue("screenRecord.discordCompress.onlyIfNeeded", checked)
                }
            }

            ContentSubsection {
                visible: screenRecordSection.isCustomPreset
                title: Translation.tr("Video")

                ConfigRow {
                    uniform: true

                    RecordingDropdownField {
                        setting: "screenRecord.videoCodec"
                        title: Translation.tr("Codec")
                        description: ""
                        options: root.availableVideoCodecOptions()
                        currentValue: Config.options?.screenRecord?.videoCodec ?? "auto"
                        onSelected: newValue => root.setRecordingConfig("screenRecord.videoCodec", newValue)
                    }

                    RecordingDropdownField {
                        setting: "screenRecord.fps"
                        title: Translation.tr("Frame rate")
                        description: ""
                        options: root.recordingFpsOptions
                        currentValue: Config.options?.screenRecord?.fps ?? 60
                        onSelected: newValue => root.setRecordingConfig("screenRecord.fps", newValue)
                    }
                }

                ConfigRow {
                    uniform: true

                    RecordingDropdownField {
                        setting: "screenRecord.bitrateMode"
                        title: Translation.tr("Bitrate mode")
                        description: ""
                        options: root.recordingBitrateModeOptions
                        currentValue: Config.options?.screenRecord?.bitrateMode ?? "qp"
                        onSelected: newValue => root.setRecordingConfig("screenRecord.bitrateMode", newValue)
                    }

                    RecordingDropdownField {
                        setting: "screenRecord.frameRateMode"
                        title: Translation.tr("Frame rate mode")
                        description: ""
                        options: root.recordingFrameRateModeOptions
                        currentValue: Config.options?.screenRecord?.frameRateMode ?? "vfr"
                        onSelected: newValue => root.setRecordingConfig("screenRecord.frameRateMode", newValue)
                    }
                }

                ConfigRow {
                    uniform: true

                    RecordingDropdownField {
                        setting: "screenRecord.videoQuality"
                        title: Translation.tr("Quality")
                        description: ""
                        options: root.recordingQualityOptions
                        currentValue: Config.options?.screenRecord?.videoQuality ?? "high"
                        onSelected: newValue => root.setRecordingConfig("screenRecord.videoQuality", newValue)
                        visible: (Config.options?.screenRecord?.bitrateMode ?? "qp") !== "cbr"
                    }

                    RecordingDropdownField {
                        setting: "screenRecord.videoBitrateKbps"
                        title: Translation.tr("Bitrate")
                        description: Translation.tr("Higher = better quality, bigger file.")
                        options: root.recordingVideoBitrateOptions
                        currentValue: Config.options?.screenRecord?.videoBitrateKbps ?? 12000
                        onSelected: newValue => root.setRecordingConfig("screenRecord.videoBitrateKbps", newValue)
                        visible: (Config.options?.screenRecord?.bitrateMode ?? "qp") === "cbr"
                    }

                    RecordingDropdownField {
                        setting: "screenRecord.pixelFormat"
                        title: Translation.tr("Pixel format")
                        description: ""
                        options: root.recordingPixelFormatOptions
                        currentValue: Config.options?.screenRecord?.pixelFormat ?? "yuv420p"
                        onSelected: newValue => root.setRecordingConfig("screenRecord.pixelFormat", newValue)
                    }
                }

            }

            ContentSubsection {
                visible: screenRecordSection.isCustomPreset
                title: Translation.tr("Audio encoding")

                ConfigRow {
                    uniform: true

                    RecordingDropdownField {
                        setting: "screenRecord.audioCodec"
                        title: Translation.tr("Codec")
                        description: ""
                        options: root.availableAudioCodecOptions()
                        currentValue: Config.options?.screenRecord?.audioCodec ?? "aac"
                        onSelected: newValue => root.setRecordingConfig("screenRecord.audioCodec", newValue)
                    }

                    RecordingDropdownField {
                        setting: "screenRecord.audioBitrateKbps"
                        title: Translation.tr("Bitrate")
                        description: ""
                        options: root.recordingAudioBitrateOptions
                        currentValue: Config.options?.screenRecord?.audioBitrateKbps ?? 192
                        onSelected: newValue => root.setRecordingConfig("screenRecord.audioBitrateKbps", newValue)
                    }
                }

            }

            ContentSubsection {
                title: Translation.tr("File naming")

                ContentSubsectionLabel {
                    text: Translation.tr("Recording filename format (date tokens)")
                }
                MaterialTextField {
                    setting: "screenRecord.recordingNameFormat"
                    Layout.fillWidth: true
                    placeholderText: "recording_%Y-%m-%d_%H.%M.%S"
                    text: Config.options?.screenRecord?.recordingNameFormat ?? "recording_%Y-%m-%d_%H.%M.%S"
                    onEditingFinished: Config.setNestedValue("screenRecord.recordingNameFormat", text)
                }
            }
            }
        }
    }
    }

    SettingsTaskLoader {
        requested: root.activeSection === "snipping"
        sourceComponent: Component {
            SettingsCardSection {
                settingsTaskSection: "snipping"
                expanded: true
                icon: "screenshot_frame_2"
                title: Translation.tr("Snipping & OCR")

        SettingsGroup {
            ContentSubsection {
                title: Translation.tr("Snip behavior")

                SettingsSwitch {
                    setting: "regionSelector.saveToDisk"
                    buttonIcon: "save"
                    text: Translation.tr("Save screenshots as files")
                    checked: Config.options?.regionSelector?.saveToDisk ?? true
                    onCheckedChanged: Config.setNestedValue("regionSelector.saveToDisk", checked)
                    StyledToolTip {
                        text: Translation.tr("Off, a shot only goes to the clipboard.")
                    }
                }
                SettingsSwitch {
                    setting: "regionSelector.rememberSnipChoice"
                    buttonIcon: "history"
                    text: Translation.tr("Remember last snip choice")
                    checked: Config.options?.regionSelector?.rememberSnipChoice ?? true
                    onCheckedChanged: Config.setNestedValue("regionSelector.rememberSnipChoice", checked)
                    StyledToolTip {
                        text: Translation.tr("Super+Shift+S reopens the unified snip menu with the action and shape last picked in its toolbar. Explicit OCR/search actions still force their requested tool. Recording is never remembered. When off, Super+Shift+S opens as a rectangle screenshot.")
                    }
                }
            }

            ContentSubsection {
                title: Translation.tr("Text recognition (OCR)")

                RecordingDropdownField {
                    setting: "regionSelector.ocrLanguage"
                    visible: !root.irisFamily
                    title: Translation.tr("Text language")
                    description: Translation.tr("Pick the language you expect to capture. Auto follows the system language. Use the vertical Japanese/Chinese choices for vertical writing.")
                    readonly property string configuredLanguage: Config.options?.regionSelector?.ocrLanguage ?? "auto"
                    options: root.ensureOption(root.ocrLanguageOptions, configuredLanguage,
                        `${Translation.tr("Custom")}: ${configuredLanguage}`)
                    currentValue: configuredLanguage
                    onSelected: newValue => Config.setNestedValue("regionSelector.ocrLanguage", newValue)
                }

                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: ocrHelpRow.implicitHeight + 18
                    radius: Appearance.rounding.small
                    color: Appearance.colors.colLayer2
                    RowLayout {
                        id: ocrHelpRow
                        anchors.fill: parent
                        anchors.margins: 9
                        spacing: 9
                        MaterialSymbol {
                            text: "crop_free"
                            iconSize: 20
                            color: Appearance.colors.colPrimary
                        }
                        StyledText {
                            Layout.fillWidth: true
                            text: Translation.tr("OCR reads pixels, not selectable app text. Tight selections around one word or one line are most accurate; small captures are enlarged automatically before recognition. Missing language data is downloaded once when needed.")
                            color: Appearance.colors.colOnLayer2
                            font.pixelSize: Appearance.font.pixelSize.small
                            wrapMode: Text.WordWrap
                        }
                    }
                }

                SettingsFold {
                    glyph: "tune"
                    text: Translation.tr("Advanced OCR options")
                    summary: Translation.tr("Custom Tesseract language code")
                    open: root.showAdvancedOcr
                    onClicked: root.showAdvancedOcr = !root.showAdvancedOcr
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    visible: root.showAdvancedOcr
                    spacing: Appearance.sizes.spacingSmall
                    // A search landing inside opens it (SettingsSearchRegistry.expandSectionForControl).
                    property bool expanded: root.showAdvancedOcr
                    function focusFromSettingsSearch() { root.showAdvancedOcr = true }
                    ContentSubsectionLabel { text: Translation.tr("Custom Tesseract language code") }
                    Item {
                        Layout.fillWidth: true
                        implicitHeight: customOcrLanguageField.implicitHeight
                        MaterialTextField {
                            id: customOcrLanguageField
                            setting: "regionSelector.ocrLanguage"
                            anchors.left: parent.left
                            anchors.right: parent.right
                            placeholderText: "deu  ·  fra  ·  kor  ·  eng+deu"
                            text: Config.options?.regionSelector?.ocrLanguage ?? "auto"
                            onEditingFinished: {
                                const value = text.trim()
                                if (value.length > 0) Config.setNestedValue("regionSelector.ocrLanguage", value)
                            }
                        }
                    }
                    StyledText {
                        Layout.fillWidth: true
                        text: Translation.tr("Advanced: use a Tesseract model code only when it is not listed above. Combine languages with + only for genuinely mixed-language captures; more models usually reduce recognition accuracy.")
                        color: Appearance.colors.colSubtext
                        font.pixelSize: Appearance.font.pixelSize.smallie
                        wrapMode: Text.WordWrap
                    }
                }
            }

            ContentSubsection {
                title: Translation.tr("Japanese study assistant")

                SettingsSwitch {
                    setting: "regionSelector.japaneseLookup.enabled"
                    visible: !root.irisFamily
                    buttonIcon: "dictionary"
                    text: Translation.tr("Open study card after Japanese OCR")
                    checked: Config.options?.regionSelector?.japaneseLookup?.enabled ?? true
                    onCheckedChanged: Config.setNestedValue("regionSelector.japaneseLookup.enabled", checked)
                    StyledToolTip {
                        text: Translation.tr("After Japanese OCR, Shima finds a useful word in the captured text and opens a local dictionary card. Expand the card to inspect the full OCR text and translation.")
                    }
                }

                SettingsFold {
                    visible: root.japaneseOn
                    glyph: "translate"
                    text: Translation.tr("More dictionary options")
                    summary: JapaneseDictionary.jitendexInstalled ? Translation.tr("Japanese dictionary ready") : Translation.tr("One-time dictionary setup")
                    open: root.showAdvancedJapanese
                    onClicked: root.showAdvancedJapanese = !root.showAdvancedJapanese
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    visible: root.japaneseOn && root.showAdvancedJapanese
                    spacing: Appearance.sizes.spacingSmall
                    property bool expanded: root.showAdvancedJapanese
                    function focusFromSettingsSearch() { root.showAdvancedJapanese = true }

                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: japaneseStatusRow.implicitHeight + 18
                    radius: Appearance.rounding.small
                    color: Appearance.colors.colLayer2
                    RowLayout {
                        id: japaneseStatusRow
                        anchors.fill: parent
                        anchors.margins: 9
                        spacing: 9
                        MaterialSymbol {
                            text: JapaneseDictionary.jitendexInstalled ? "check_circle" : "download"
                            iconSize: 21
                            color: JapaneseDictionary.jitendexInstalled ? Appearance.colors.colPrimary : Appearance.colors.colSubtext
                        }
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 1
                            StyledText {
                                Layout.fillWidth: true
                                text: JapaneseDictionary.jitendexInstalled ? Translation.tr("Japanese dictionary ready") : Translation.tr("One-time dictionary setup")
                                color: Appearance.colors.colOnLayer2
                                font.weight: Font.Medium
                            }
                            StyledText {
                                Layout.fillWidth: true
                                text: JapaneseDictionary.jitendexInstalled
                                    ? Translation.tr("Jitendex is indexed locally; dictionary lookups work offline.")
                                    : Translation.tr("Install Jitendex once. Shima downloads and indexes it automatically; you do not need to find or import a ZIP.")
                                color: Appearance.colors.colSubtext
                                font.pixelSize: Appearance.font.pixelSize.small
                                wrapMode: Text.WordWrap
                            }
                        }
                    }
                }

                RippleButtonWithIcon {
                    Layout.fillWidth: true
                    enabled: !JapaneseDictionary.busy
                    materialIcon: JapaneseDictionary.jitendexInstalled ? "system_update_alt" : "download"
                    mainText: JapaneseDictionary.busy
                        ? Translation.tr("Preparing Japanese dictionary…")
                        : (JapaneseDictionary.jitendexInstalled
                            ? Translation.tr("Update Japanese dictionary")
                            : Translation.tr("Install Japanese dictionary (~37 MB)"))
                    onClicked: JapaneseDictionary.installRecommended()
                }

                RecordingDropdownField {
                    setting: "regionSelector.japaneseLookup.translationTarget"
                    title: Translation.tr("Translate to")
                    description: Translation.tr("Translation is optional and uses the existing translate-shell service, so it needs an internet connection. Dictionary definitions remain local after Jitendex is installed.")
                    options: root.ocrTranslationTargetOptions
                    currentValue: Config.options?.regionSelector?.japaneseLookup?.translationTarget ?? "auto"
                    onSelected: newValue => Config.setNestedValue("regionSelector.japaneseLookup.translationTarget", newValue)
                }

                StyledText {
                    Layout.fillWidth: true
                    visible: JapaneseDictionary.status.length > 0
                    text: JapaneseDictionary.status
                    color: Appearance.colors.colSubtext
                    wrapMode: Text.WordWrap
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: Appearance.sizes.spacingSmall
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Appearance.sizes.spacingSmall
                        RippleButtonWithIcon {
                            Layout.fillWidth: true
                            materialIcon: "library_add"
                            mainText: Translation.tr("Import another Yomitan dictionary")
                            onClicked: japaneseDictionaryDialog.open()
                        }
                        RippleButtonWithIcon {
                            Layout.fillWidth: true
                            materialIcon: "refresh"
                            mainText: Translation.tr("Refresh index")
                            onClicked: JapaneseDictionary.refresh()
                        }
                    }
                    StyledText {
                        Layout.fillWidth: true
                        text: JapaneseDictionary.dictionaryCount === 1
                            ? Translation.tr("1 local Japanese dictionary indexed")
                            : Translation.tr("%1 local Japanese dictionaries indexed").arg(JapaneseDictionary.dictionaryCount)
                        color: Appearance.colors.colSubtext
                        wrapMode: Text.WordWrap
                    }
                }
                }

                SettingsFold {
                    visible: root.japaneseOn
                    glyph: "style"
                    text: Translation.tr("Anki (optional)")
                    summary: Translation.tr("Ready-made Japanese study decks")
                    open: root.showAnki
                    onClicked: root.showAnki = !root.showAnki
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                visible: root.japaneseOn && root.showAnki
                spacing: Appearance.sizes.spacingSmall
                property bool expanded: root.showAnki
                function focusFromSettingsSearch() { root.showAnki = true }

            ContentSubsection {
                title: ""

                StyledText {
                    Layout.fillWidth: true
                    text: Translation.tr("Anki turns a recognized word into a spaced-repetition flashcard. You do not need Anki for OCR, dictionary lookup or translation. To save cards, Anki Desktop must be open with the AnkiConnect add-on enabled.")
                    color: Appearance.colors.colSubtext
                    wrapMode: Text.WordWrap
                }

                SettingsSwitch {
                    setting: "regionSelector.japaneseLookup.anki.enabled"
                    visible: !root.irisFamily
                    buttonIcon: "school"
                    text: Translation.tr("Show Anki actions in the study card")
                    checked: Config.options?.regionSelector?.japaneseLookup?.anki?.enabled ?? false
                    onCheckedChanged: {
                        Config.setNestedValue("regionSelector.japaneseLookup.anki.enabled", checked)
                        if (checked) JapaneseDictionary.checkAnki()
                    }
                    Component.onCompleted: if (checked) JapaneseDictionary.checkAnki()
                }

                Rectangle {
                    Layout.fillWidth: true
                    visible: Config.options?.regionSelector?.japaneseLookup?.anki?.enabled ?? false
                    implicitHeight: ankiStatusRow.implicitHeight + 18
                    radius: Appearance.rounding.small
                    color: Appearance.colors.colLayer2
                    RowLayout {
                        id: ankiStatusRow
                        anchors.fill: parent
                        anchors.margins: 9
                        spacing: 9
                        MaterialSymbol {
                            text: JapaneseDictionary.ankiAvailable ? "check_circle"
                                : (JapaneseDictionary.ankiState === "app_closed" ? "play_circle" : "info")
                            iconSize: 21
                            color: JapaneseDictionary.ankiAvailable ? Appearance.colors.colPrimary : Appearance.colors.colSubtext
                        }
                        StyledText {
                            Layout.fillWidth: true
                            text: JapaneseDictionary.ankiConnectionStatus
                            color: Appearance.colors.colOnLayer2
                            wrapMode: Text.WordWrap
                        }
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    visible: Config.options?.regionSelector?.japaneseLookup?.anki?.enabled ?? false
                    spacing: Appearance.sizes.spacingSmall
                    RippleButtonWithIcon {
                        Layout.fillWidth: true
                        visible: JapaneseDictionary.ankiState === "app_closed"
                        materialIcon: "play_arrow"
                        mainText: Translation.tr("Open Anki")
                        onClicked: JapaneseDictionary.launchAnki()
                    }
                    RippleButtonWithIcon {
                        Layout.fillWidth: true
                        visible: JapaneseDictionary.ankiState === "not_installed"
                        materialIcon: "download"
                        mainText: Translation.tr("Get Anki Desktop")
                        onClicked: ShellExec.execDetachedArgs(["xdg-open", "https://apps.ankiweb.net/"], "Open link")
                    }
                    RippleButtonWithIcon {
                        Layout.fillWidth: true
                        visible: JapaneseDictionary.ankiState === "connect_unavailable"
                        materialIcon: "extension"
                        mainText: Translation.tr("Install / check AnkiConnect")
                        onClicked: ShellExec.execDetachedArgs(["xdg-open", "https://ankiweb.net/shared/info/2055492159"], "Open link")
                    }
                    RippleButtonWithIcon {
                        Layout.fillWidth: true
                        materialIcon: "refresh"
                        mainText: Translation.tr("Check connection")
                        onClicked: JapaneseDictionary.checkAnki()
                    }
                }

                SettingsFold {
                    visible: Config.options?.regionSelector?.japaneseLookup?.anki?.enabled ?? false
                    glyph: "settings"
                    text: Translation.tr("Advanced Anki settings")
                    summary: Translation.tr("AnkiConnect endpoint") + ", " + Translation.tr("Deck name")
                    open: root.showAdvancedAnki
                    onClicked: root.showAdvancedAnki = !root.showAdvancedAnki
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    property bool expanded: root.showAdvancedAnki
                    function focusFromSettingsSearch() { root.showAdvancedAnki = true }
                    visible: (Config.options?.regionSelector?.japaneseLookup?.anki?.enabled ?? false) && root.showAdvancedAnki
                    spacing: Appearance.sizes.spacingSmall
                    ContentSubsectionLabel { text: Translation.tr("AnkiConnect endpoint") }
                    Item {
                        Layout.fillWidth: true; implicitHeight: ankiEndpointField.implicitHeight
                        MaterialTextField { id: ankiEndpointField; setting: "regionSelector.japaneseLookup.anki.endpoint"; anchors.left: parent.left; anchors.right: parent.right; text: Config.options?.regionSelector?.japaneseLookup?.anki?.endpoint ?? "http://127.0.0.1:8765"; onEditingFinished: { Config.setNestedValue("regionSelector.japaneseLookup.anki.endpoint", text.trim()); JapaneseDictionary.checkAnki() } }
                    }
                    ContentSubsectionLabel { text: Translation.tr("Deck name") }
                    Item {
                        visible: !root.irisFamily
                        Layout.fillWidth: true; implicitHeight: ankiDeckField.implicitHeight
                        MaterialTextField { id: ankiDeckField; setting: "regionSelector.japaneseLookup.anki.deck"; anchors.left: parent.left; anchors.right: parent.right; text: Config.options?.regionSelector?.japaneseLookup?.anki?.deck ?? "Default"; onEditingFinished: Config.setNestedValue("regionSelector.japaneseLookup.anki.deck", text.trim()) }
                    }
                    ContentSubsectionLabel { text: Translation.tr("Note model") }
                    Item {
                        Layout.fillWidth: true; implicitHeight: ankiModelField.implicitHeight
                        MaterialTextField { id: ankiModelField; setting: "regionSelector.japaneseLookup.anki.model"; anchors.left: parent.left; anchors.right: parent.right; text: Config.options?.regionSelector?.japaneseLookup?.anki?.model ?? "Basic"; onEditingFinished: Config.setNestedValue("regionSelector.japaneseLookup.anki.model", text.trim()) }
                    }
                    ContentSubsectionLabel { text: Translation.tr("Front / back field names") }
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Appearance.sizes.spacingSmall
                        Item { Layout.fillWidth: true; implicitHeight: ankiFrontField.implicitHeight; MaterialTextField { id: ankiFrontField; setting: "regionSelector.japaneseLookup.anki.frontField"; anchors.left: parent.left; anchors.right: parent.right; text: Config.options?.regionSelector?.japaneseLookup?.anki?.frontField ?? "Front"; onEditingFinished: Config.setNestedValue("regionSelector.japaneseLookup.anki.frontField", text.trim()) } }
                        Item { Layout.fillWidth: true; implicitHeight: ankiBackField.implicitHeight; MaterialTextField { id: ankiBackField; setting: "regionSelector.japaneseLookup.anki.backField"; anchors.left: parent.left; anchors.right: parent.right; text: Config.options?.regionSelector?.japaneseLookup?.anki?.backField ?? "Back"; onEditingFinished: Config.setNestedValue("regionSelector.japaneseLookup.anki.backField", text.trim()) } }
                    }
                }
            }

            ContentSubsection {
                title: Translation.tr("Ready-made Japanese study decks")

                StyledText {
                    Layout.fillWidth: true
                    text: Translation.tr("These are optional Anki decks from their original upstream projects. Shima downloads the latest .apkg to Downloads and opens it for import; the deck files are not bundled with Shima.")
                    color: Appearance.colors.colSubtext
                    wrapMode: Text.WordWrap
                }

                RippleButtonWithIcon {
                    Layout.fillWidth: true
                    enabled: !JapaneseDictionary.deckBusy
                    materialIcon: "download"
                    mainText: Translation.tr("Kaishi 1.5k · Japanese → English · beginner vocabulary")
                    onClicked: JapaneseDictionary.downloadStudyDeck("kaishi")
                }
                RippleButtonWithIcon {
                    Layout.fillWidth: true
                    enabled: !JapaneseDictionary.deckBusy
                    materialIcon: "download"
                    mainText: Translation.tr("Manabi 2.7k · Japanese → English · vocabulary + sentences")
                    onClicked: JapaneseDictionary.downloadStudyDeck("manabi")
                }
                RippleButtonWithIcon {
                    Layout.fillWidth: true
                    enabled: !JapaneseDictionary.deckBusy
                    materialIcon: "download"
                    mainText: Translation.tr("Niponismo · Japanese → Spanish · grammar")
                    onClicked: JapaneseDictionary.downloadStudyDeck("niponismo")
                }

                StyledText {
                    Layout.fillWidth: true
                    visible: JapaneseDictionary.studyDeckStatus.length > 0
                    text: JapaneseDictionary.studyDeckStatus
                    color: Appearance.colors.colSubtext
                    wrapMode: Text.WordWrap
                }
                RippleButtonWithIcon {
                    Layout.fillWidth: true
                    materialIcon: "travel_explore"
                    mainText: Translation.tr("Browse more shared decks")
                    onClicked: ShellExec.execDetachedArgs(["xdg-open", "https://ankiweb.net/shared/decks?search=japanese"], "Open link")
                }
            }

            }

            FolderRow {
                visible: Config.options?.regionSelector?.saveToDisk ?? true
                setting: "regionSelector.savePath"
                title: Translation.tr("Screenshots folder")
                path: root.effectiveScreenshotPath
                openLabel: Translation.tr("Open screenshots folder")
                onChangeRequested: root.openCaptureFolderDialog("screenshots")
            }

            ContentSubsection {
                title: Translation.tr("Hint target regions")
                ConfigRow {
                    uniform: true
                    SettingsSwitch {
                        setting: "regionSelector.targetRegions.windows"
                        visible: !root.irisFamily
                        buttonIcon: "select_window"
                        text: Translation.tr('Windows')
                        checked: Config.options?.regionSelector?.targetRegions?.windows ?? true
                        onCheckedChanged: {
                            Config.setNestedValue("regionSelector.targetRegions.windows", checked);
                        }
                        StyledToolTip {
                            text: Translation.tr("Highlight open windows as selectable regions")
                        }
                    }
                    SettingsSwitch {
                        setting: "regionSelector.targetRegions.layers"
                        buttonIcon: "right_panel_open"
                        text: Translation.tr('Layers')
                        checked: Config.options?.regionSelector?.targetRegions?.layers ?? true
                        onCheckedChanged: {
                            Config.setNestedValue("regionSelector.targetRegions.layers", checked);
                        }
                        StyledToolTip {
                            text: Translation.tr("Highlight UI layers as selectable regions")
                        }
                    }
                    SettingsSwitch {
                        setting: "regionSelector.targetRegions.content"
                        buttonIcon: "nearby"
                        text: Translation.tr('Content')
                        checked: Config.options?.regionSelector?.targetRegions?.content ?? false
                        onCheckedChanged: {
                            Config.setNestedValue("regionSelector.targetRegions.content", checked);
                        }
                        StyledToolTip {
                            text: Translation.tr("Could be images or parts of the screen that have some containment.\nMight not always be accurate.\nThis is done with an image processing algorithm run locally and no AI is used.")
                        }
                    }
                }
            }

            ContentSubsection {
                title: Translation.tr("Google Lens")

                ConfigSelectionArray {
                    setting: "search.imageSearch.useCircleSelection"
                    currentValue: (Config.options?.search?.imageSearch?.useCircleSelection ?? false) ? "circle" : "rectangles"
                    onSelected: newValue => {
                        Config.setNestedValue("search.imageSearch.useCircleSelection", newValue === "circle");
                    }
                    options: [
                        { icon: "activity_zone", value: "rectangles", displayName: Translation.tr("Rectangular selection") },
                        { icon: "gesture", value: "circle", displayName: Translation.tr("Circle to Search") }
                    ]
                }
            }

            ContentSubsection {
                title: Translation.tr("Element appearance")

                ConfigSpinBox {
                    setting: "regionSelector.borderSize"
                    icon: "border_style"
                    text: Translation.tr("Border size (px)")
                    value: Config.options?.regionSelector?.borderSize ?? 2
                    from: 1
                    to: 10
                    stepSize: 1
                    onValueModified: {
                        Config.setNestedValue("regionSelector.borderSize", value);
                    }
                    StyledToolTip {
                        text: Translation.tr("Thickness of the selection region border")
                    }
                }
                ConfigSpinBox {
                    setting: "regionSelector.numSize"
                    icon: "format_size"
                    text: Translation.tr("Numbers size (px)")
                    value: Config.options?.regionSelector?.numSize ?? 30
                    from: 10
                    to: 100
                    stepSize: 2
                    onValueModified: {
                        Config.setNestedValue("regionSelector.numSize", value);
                    }
                    StyledToolTip {
                        text: Translation.tr("Font size of the region index numbers")
                    }
                }
            }

            ContentSubsection {
                title: Translation.tr("Rectangular selection")

                SettingsSwitch {
                    setting: "regionSelector.rect.showAimLines"
                    buttonIcon: "point_scan"
                    text: Translation.tr("Show aim lines")
                    checked: Config.options?.regionSelector?.rect?.showAimLines ?? true
                    onCheckedChanged: {
                        Config.setNestedValue("regionSelector.rect.showAimLines", checked);
                    }
                    StyledToolTip {
                        text: Translation.tr("Show crosshair lines when selecting a region")
                    }
                }
            }

            ContentSubsection {
                title: Translation.tr("Circle selection")

                ConfigSpinBox {
                    setting: "regionSelector.circle.strokeWidth"
                    icon: "eraser_size_3"
                    text: Translation.tr("Stroke width")
                    unit: "px"
                    value: Config.options?.regionSelector?.circle?.strokeWidth ?? 3
                    from: 1
                    to: 20
                    stepSize: 1
                    onValueModified: {
                        Config.setNestedValue("regionSelector.circle.strokeWidth", value);
                    }
                    StyledToolTip {
                        text: Translation.tr("Thickness of the circle selection stroke")
                    }
                }

                ConfigSpinBox {
                    setting: "regionSelector.circle.padding"
                    icon: "screenshot_frame_2"
                    text: Translation.tr("Padding")
                    unit: "px"
                    value: Config.options?.regionSelector?.circle?.padding ?? 20
                    from: 0
                    to: 100
                    stepSize: 5
                    onValueModified: {
                        Config.setNestedValue("regionSelector.circle.padding", value);
                    }
                    StyledToolTip {
                        text: Translation.tr("Padding around the selected circle region")
                    }
                }
            }

            ContentSubsection {
                visible: Config.options?.regionSelector?.saveToDisk ?? true
                title: Translation.tr("File naming")

                ContentSubsectionLabel {
                    text: Translation.tr("Screenshot filename format (date tokens)")
                }
                MaterialTextField {
                    setting: "regionSelector.screenshotNameFormat"
                    Layout.fillWidth: true
                    placeholderText: "ss-%Y%m%d-%H%M%S"
                    text: Config.options?.regionSelector?.screenshotNameFormat ?? "ss-%Y%m%d-%H%M%S"
                    onEditingFinished: Config.setNestedValue("regionSelector.screenshotNameFormat", text)
                }
            }
            }
        }
    }
    }

    SettingsTaskLoader {
        requested: root.activeSection === "crosshair"
        sourceComponent: Component {
            SettingsCardSection {
                settingsTaskSection: "crosshair"
                expanded: true
                icon: "point_scan"
                title: Translation.tr("Crosshair overlay")

        SettingsGroup {
            MaterialTextArea {
                setting: "crosshair.code"
                Layout.fillWidth: true
                placeholderText: Translation.tr("Crosshair code (in Valorant's format)")
                text: Config.options?.crosshair?.code ?? ""
                wrapMode: TextEdit.Wrap
                onTextChanged: {
                    Config.setNestedValue("crosshair.code", text);
                }
            }

            RowLayout {
                StyledText {
                    Layout.leftMargin: 10
                    color: Appearance.colors.colOnLayer1
                    font.pixelSize: Appearance.font.pixelSize.small
                    text: Translation.tr("Floating tools (Super+G)")
                }
                Item {
                    Layout.fillWidth: true
                }
                RippleButtonWithIcon {
                    id: editorButton
                    buttonRadius: Appearance.rounding.full
                    materialIcon: "open_in_new"
                    mainText: Translation.tr("Open editor")
                    onClicked: {
                        Qt.openUrlExternally(`https://www.vcrdb.net/builder?c=${Config.options?.crosshair?.code ?? ""}`);
                    }
                    StyledToolTip {
                        text: "www.vcrdb.net"
                    }
                }
            }
            }
        }
    }
    }

    SettingsTaskLoader {
        requested: root.activeSection === "discord"
        sourceComponent: Component {
            SettingsCardSection {
                settingsTaskSection: "discord"
                expanded: true
                icon: "forum"
                title: Translation.tr("Overlay: Discord")

        SettingsGroup {
            MaterialTextArea {
                setting: "apps.discord"
                Layout.fillWidth: true
                placeholderText: Translation.tr("Discord launch command (e.g., discord, vesktop, webcord)")
                text: Config.options?.apps?.discord ?? ""
                wrapMode: TextEdit.NoWrap
                onTextChanged: {
                    Config.setNestedValue("apps.discord", text);
                }
            }
            }
        }
    }
    }

    SettingsTaskLoader {
        requested: root.activeSection === "osd"
        sourceComponent: Component {
            SettingsCardSection {
                settingsTaskSection: "osd"
                expanded: true
                icon: "voting_chip"
                title: Translation.tr("On-screen display")

        SettingsGroup {
            ConfigSwitch {
                setting: "osd.mediaEnabled"
                buttonIcon: "music_note"
                text: Translation.tr("Media OSD")
                checked: Config.options?.osd?.mediaEnabled ?? true
                onCheckedChanged: {
                    Config.setNestedValue("osd.mediaEnabled", checked);
                }
                StyledToolTip {
                    text: Translation.tr("Show feedback for explicit media controls and Pill track changes. During games, explicit skips stay visible while automatic track progression stays hidden.")
                }
            }

            ConfigSpinBox {
                setting: "osd.timeout"
                icon: "av_timer"
                text: Translation.tr("Timeout (ms)")
                value: Config.options?.osd?.timeout ?? 1500
                from: 100
                to: 5000
                stepSize: 100
                onValueModified: {
                    Config.setNestedValue("osd.timeout", value);
                }
                StyledToolTip {
                    text: Translation.tr("How long the volume, brightness and media indicators stay visible")
                }
            }
            }

        SettingsGroup {
            ConfigSwitch {
                setting: "osd.connections.enable"
                buttonIcon: "cable"
                text: Translation.tr("Connection notices")
                checked: Config.options?.osd?.connections?.enable ?? true
                onCheckedChanged: Config.setNestedValue("osd.connections.enable", checked)
                StyledToolTip {
                    text: Translation.tr("A short notice when something is plugged in, connected, unplugged or lost")
                }
            }

            ConfigSwitch {
                setting: "osd.connections.network"
                visible: Config.options?.osd?.connections?.enable ?? true
                buttonIcon: "lan"
                text: Translation.tr("Network")
                checked: Config.options?.osd?.connections?.network ?? true
                onCheckedChanged: Config.setNestedValue("osd.connections.network", checked)
                StyledToolTip { text: Translation.tr("Wi-Fi or cable connected and dropped") }
            }

            ConfigSwitch {
                setting: "osd.connections.internet"
                visible: Config.options?.osd?.connections?.enable ?? true
                buttonIcon: "cloud_off"
                text: Translation.tr("Internet")
                checked: Config.options?.osd?.connections?.internet ?? true
                onCheckedChanged: Config.setNestedValue("osd.connections.internet", checked)
                StyledToolTip { text: Translation.tr("Lost and back online") }
            }

            ConfigSwitch {
                setting: "osd.connections.bluetooth"
                visible: Config.options?.osd?.connections?.enable ?? true
                buttonIcon: "bluetooth_connected"
                text: Translation.tr("Bluetooth devices")
                checked: Config.options?.osd?.connections?.bluetooth ?? true
                onCheckedChanged: Config.setNestedValue("osd.connections.bluetooth", checked)
                StyledToolTip { text: Translation.tr("Headphones, keyboards, controllers") }
            }

            ConfigSwitch {
                setting: "osd.connections.usb"
                visible: Config.options?.osd?.connections?.enable ?? true
                buttonIcon: "mouse"
                text: Translation.tr("USB devices")
                checked: Config.options?.osd?.connections?.usb ?? true
                onCheckedChanged: Config.setNestedValue("osd.connections.usb", checked)
                StyledToolTip { text: Translation.tr("Mice, keyboards, controllers, cameras, phones, by name") }
            }

            ConfigSwitch {
                setting: "osd.connections.power"
                visible: Config.options?.osd?.connections?.enable ?? true
                buttonIcon: "battery_charging_full"
                text: Translation.tr("Charger")
                checked: Config.options?.osd?.connections?.power ?? true
                onCheckedChanged: Config.setNestedValue("osd.connections.power", checked)
                StyledToolTip { text: Translation.tr("Plugged in and on battery") }
            }

            ConfigSwitch {
                setting: "osd.connections.audio"
                visible: Config.options?.osd?.connections?.enable ?? true
                buttonIcon: "headphones"
                text: Translation.tr("Sound output")
                checked: Config.options?.osd?.connections?.audio ?? true
                onCheckedChanged: Config.setNestedValue("osd.connections.audio", checked)
                StyledToolTip { text: Translation.tr("Headphones or speakers take over") }
            }

            ConfigSwitch {
                setting: "osd.connections.displays"
                visible: Config.options?.osd?.connections?.enable ?? true
                buttonIcon: "desktop_windows"
                text: Translation.tr("Displays")
                checked: Config.options?.osd?.connections?.displays ?? true
                onCheckedChanged: Config.setNestedValue("osd.connections.displays", checked)
                StyledToolTip { text: Translation.tr("A monitor plugged in or removed") }
            }

            ConfigSwitch {
                setting: "osd.connections.drives"
                visible: Config.options?.osd?.connections?.enable ?? true
                buttonIcon: "usb"
                text: Translation.tr("Drives and memory cards")
                checked: Config.options?.osd?.connections?.drives ?? true
                onCheckedChanged: Config.setNestedValue("osd.connections.drives", checked)
                StyledToolTip { text: Translation.tr("Pendrives, external disks and SD cards, with their name and size") }
            }
            }
        }
    }
    }
}
