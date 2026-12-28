pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import inir.modules.common
import shell.services as Ryoku

Singleton {
    id: root

    // Ryoku's Recorder keeps the capture and reads its state (recorder-status.json,
    // GPU Screen Recorder's socket) for every surface; this service forwards it, so
    // nothing here watches the file or polls.
    readonly property bool isRecording: Ryoku.Recorder.active
    readonly property bool available: Ryoku.Recorder.available
    readonly property int recorderPid: Ryoku.Recorder.recorderPid
    readonly property string activeAudioMode: root.isRecording ? root.normalizeAudioMode(Ryoku.Recorder.activeAudioMode) : "none"
    readonly property string requestedAudioMode: root.activeAudioMode
    readonly property bool audioFallback: Ryoku.Recorder.audioFallback
    readonly property bool hasAudioMetadata: Ryoku.Recorder.live
    property bool hasStoredAudioMode: false
    property bool hasStoredSystemAudioSource: false
    property bool hasStoredMicrophoneSource: false
    property string legacyAudioSource: ""
    readonly property string configuredAudioMode: root.hasStoredAudioMode
        ? root.normalizeAudioMode(Config.options?.screenRecord?.audioMode ?? "system")
        : root.audioModeFromLegacySource(root.legacyAudioSource)
    readonly property string configuredSystemAudioSource: {
        const configured = String(Config.options?.screenRecord?.systemAudioSource ?? "")
        if (root.hasStoredSystemAudioSource)
            return configured
        return root.legacyAudioSource.endsWith(".monitor") ? root.legacyAudioSource : configured
    }
    readonly property string configuredMicrophoneSource: {
        const configured = String(Config.options?.screenRecord?.microphoneSource ?? "")
        if (root.hasStoredMicrophoneSource)
            return configured
        return root.legacyAudioSource.length > 0 && !root.legacyAudioSource.endsWith(".monitor")
            ? root.legacyAudioSource : configured
    }
    readonly property string effectiveAudioMode: isRecording && hasAudioMetadata ? activeAudioMode : configuredAudioMode
    // Timestamp (ms since epoch) when recording started, 0 when not recording
    readonly property real recordingStartTime: Ryoku.Recorder.startedAt * 1000
    // Seconds recorded, pauses left out, updated every second while recording
    readonly property int elapsedSeconds: Ryoku.Recorder.elapsedSec

    function normalizeAudioMode(mode: string): string {
        switch (mode) {
        case "none":
        case "system":
        case "microphone":
        case "both":
            return mode
        default:
            return "system"
        }
    }

    function audioModeFromLegacySource(source: string): string {
        if (source.length > 0 && !source.endsWith(".monitor"))
            return "microphone"
        return "system"
    }

    function setConfiguredAudioMode(mode: string): void {
        Config.setNestedValue("screenRecord.audioMode", root.normalizeAudioMode(mode))
        root.hasStoredAudioMode = true
    }

    function setConfiguredSystemAudioSource(source): void {
        Config.setNestedValue("screenRecord.systemAudioSource", String(source ?? ""))
        root.hasStoredSystemAudioSource = true
    }

    function setConfiguredMicrophoneSource(source): void {
        Config.setNestedValue("screenRecord.microphoneSource", String(source ?? ""))
        root.hasStoredMicrophoneSource = true
    }

    function resetStoredAudioConfig(): void {
        root.hasStoredAudioMode = false
        root.hasStoredSystemAudioSource = false
        root.hasStoredMicrophoneSource = false
        root.legacyAudioSource = ""
    }

    function parseStoredAudioConfig(payloadText: string): void {
        try {
            const payload = JSON.parse(payloadText.trim() || "{}")
            const screenRecord = payload?.inir?.screenRecord
            if (screenRecord === null || typeof screenRecord !== "object" || Array.isArray(screenRecord)) {
                root.resetStoredAudioConfig()
                return
            }
            root.hasStoredAudioMode = Object.prototype.hasOwnProperty.call(screenRecord, "audioMode")
            root.hasStoredSystemAudioSource = Object.prototype.hasOwnProperty.call(screenRecord, "systemAudioSource")
            root.hasStoredMicrophoneSource = Object.prototype.hasOwnProperty.call(screenRecord, "microphoneSource")
            root.legacyAudioSource = typeof screenRecord.audioSource === "string"
                ? screenRecord.audioSource : ""
        } catch (error) {
            root.resetStoredAudioConfig()
        }
    }

    function refreshStoredAudioConfig(): void {
        if (Config.ready && !storedConfigProcess.running)
            storedConfigProcess.running = true
    }

    // Ryoku's recorder keeps no replay buffer and offers no codec probe to the pages.
    readonly property bool replay: false
    readonly property var recordingVideoCodecs: []
    function requestRecordingCapabilities(): void {}

    // Upstream's profiles, kept in Config for the pages and sent to the recorder's own settings.
    function applyQualityPreset(preset: string): void {
        const [fps, video, audio, quality] = ({
            compact: [30, 6000, 128, "medium"], balanced: [60, 12000, 192, "high"],
            quality: [60, 16000, 192, "very_high"], master: [60, 28000, 256, "ultra"]
        })[preset] ?? []
        if (!fps) {
            Config.setNestedValue("screenRecord.qualityPreset", "custom")
            return
        }
        const values = { accelerationMode: "auto", videoCodec: "auto", audioCodec: "aac", fps: fps, videoBitrateKbps: video,
            audioBitrateKbps: audio, videoQuality: quality, bitrateMode: "qp", frameRateMode: "vfr", pixelFormat: "yuv420p", qualityPreset: preset }
        for (const key in values)
            Config.setNestedValue("screenRecord." + key, values[key])
        const recorder = { fps: fps, quality: quality, bitrateMode: "quality", bitrate: video, framerateMode: "vfr", audioCodec: "aac", audioBitrate: audio }
        for (const key in recorder)
            Ryoku.Recorder.setSetting(key, recorder[key])
    }

    // Kept for upstream's callers: the Recorder sees a start or a stop on its own.
    function refreshStatus(): void {
        Ryoku.Recorder.refreshStatus()
    }
    function scheduleQuickCheck(): void {
    }

    Connections {
        target: Config
        function onReadyChanged(): void {
            if (Config.ready)
                Qt.callLater(root.refreshStoredAudioConfig)
        }
    }

    Component.onCompleted: Qt.callLater(root.refreshStoredAudioConfig)

    Process {
        id: storedConfigProcess
        command: ["cat", Config.filePath]
        stdout: StdioCollector {
            id: storedConfigCollector
        }
        stderr: StdioCollector {}
        onExited: (exitCode, exitStatus) => {
            if (exitCode === 0)
                root.parseStoredAudioConfig(storedConfigCollector.text)
            else
                root.resetStoredAudioConfig()
        }
    }
}
