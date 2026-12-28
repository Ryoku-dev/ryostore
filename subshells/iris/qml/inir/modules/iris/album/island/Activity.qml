pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Bluetooth
import inir
import inir.services
import inir.modules.common
import inir.modules.common.functions
import inir.modules.common.widgets
import inir.modules.iris.style
import inir.modules.iris.components
import inir.modules.iris.bar.island
import inir.modules.shared.mediaControls.components
import inir.modules.iris.album.kit

// What is running, in Album's Island: the timer and the recording with their figure printed large on the page, every job a
// line of its own, the song under a hairline, and who is using the microphone, the camera or the screen last.
Column {
    id: page

    property var island: null
    readonly property real d: IrisStyle.density
    readonly property var jobs: LiveActivities.list.slice().sort((a, b) => b.started - a.started)
    readonly property bool recording: page.island?.recording ?? false
    readonly property string timer: String(page.island?.timerKind ?? "")
    readonly property bool paused: page.island?.timerPaused ?? false
    readonly property bool privacy: page.island?.privacyLive ?? false
    readonly property var devices: (Bluetooth.devices?.values ?? []).filter(device => device && device.connected && device.batteryAvailable).slice(0, 2)
    readonly property int count: (page.recording ? 1 : 0) + (page.timer.length > 0 ? 1 : 0) + page.jobs.length
    spacing: Math.round(8 * page.d)

    // What it is, its figure, its keys, and its line or its steps along the foot.
    component Sleeve: Item {
        id: sleeve
        property string title: ""
        property string meta: ""
        property string figure: ""
        property bool countDown: false
        property real progress: -1
        default property alias keys: keyRow.data
        property alias steps: stepRow.data
        readonly property color ink: IrisTone.ink
        readonly property bool footed: sleeve.progress >= 0 || stepRow.children.length > 0
        width: parent.width
        height: Math.round((sleeve.footed ? 108 : 90) * page.d)
        AlbumWords { id: called; y: Math.round(2 * page.d); width: parent.width; text: sleeve.title; color: sleeve.ink }
        AlbumWords { y: called.y + called.height; width: called.width; voice: "detail"; text: sleeve.meta }
        Column {
            width: parent.width
            anchors.bottom: parent.bottom
            anchors.bottomMargin: Math.round(12 * page.d)
            spacing: Math.round(6 * page.d)
            Item {
                width: parent.width
                height: Math.round(38 * page.d)
                IrisNumber {
                    anchors.verticalCenter: parent.verticalCenter
                    text: sleeve.figure
                    countDown: sleeve.countDown
                    color: sleeve.ink
                    pixelSize: Math.round(36 * page.d)
                    weight: Font.Bold
                }
                Row { id: keyRow; anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter; spacing: Math.round(8 * page.d) }
            }
            Rectangle {
                visible: sleeve.progress >= 0
                width: parent.width
                height: Math.round(2 * page.d)
                radius: height / 2
                color: IrisTone.line
                Rectangle { width: Math.max(height, Math.round(parent.width * Math.min(1, Math.max(0, sleeve.progress)))); height: parent.height; radius: height / 2; color: sleeve.ink }
            }
            Row { id: stepRow; width: parent.width; visible: children.length > 0; spacing: Math.round(4 * page.d) }
        }
    }
    // Its key: the one that matters solid, the other bare.
    component Key: Rectangle {
        id: key
        property string glyph: ""
        property string label: ""
        property bool lead: false
        signal clicked()
        width: Math.round(38 * page.d)
        height: width
        radius: width / 2
        color: key.lead ? IrisTone.solid : tap.containsMouse ? IrisTone.hover : "transparent"
        scale: tap.pressed ? IrisStyle.pressScale(0.9) : 1
        Behavior on scale { NumberAnimation { duration: IrisStyle.duration(160); easing.type: IrisStyle.feedbackEasing } }
        activeFocusOnTab: true
        Accessible.role: Accessible.Button
        Accessible.name: key.label
        Accessible.onPressAction: key.clicked()
        Keys.onReturnPressed: key.clicked()
        Keys.onSpacePressed: key.clicked()
        Rectangle { anchors.fill: parent; anchors.margins: -Math.round(3 * page.d); visible: key.activeFocus; radius: width / 2; color: "transparent"; border.width: 2; border.color: IrisTone.ink }
        MaterialSymbol { anchors.centerIn: parent; text: key.glyph; fill: 1; iconSize: Math.round(21 * page.d); color: key.lead ? IrisTone.solidInk : IrisTone.ink }
        MouseArea { id: tap; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: key.clicked() }
    }
    // A plate's row: a mark, two lines, and what stands at its end.
    component Line: Item {
        id: line
        property string glyph: ""
        property color tint: IrisTone.ink
        property string title: ""
        property string meta: ""
        default property alias end: endRow.data
        width: parent?.width ?? 0
        height: Math.max(Math.round(36 * page.d), endRow.height)
        Rectangle {
            id: disc
            width: Math.round(34 * page.d)
            height: width
            radius: Math.round(width * 0.28) // iris-literal: a tile's corner in Album
            anchors.verticalCenter: parent.verticalCenter
            color: Qt.alpha(line.tint, 0.14) // iris-literal: a tile in its glyph's own colour
            MaterialSymbol { anchors.centerIn: parent; text: line.glyph; fill: 1; iconSize: Math.round(18 * page.d); color: line.tint }
        }
        Column {
            x: disc.width + Math.round(10 * page.d)
            width: parent.width - x - endRow.width - Math.round(10 * page.d)
            anchors.verticalCenter: parent.verticalCenter
            AlbumWords { width: parent.width; text: line.title; font.pixelSize: IrisStyle.typeLabel }
            AlbumWords { width: parent.width; visible: text.length > 0; voice: "detail"; text: line.meta }
        }
        Row { id: endRow; anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter; spacing: Math.round(6 * page.d) }
    }
    component Figure: AlbumWords { anchors.verticalCenter: parent?.verticalCenter; color: IrisTone.ink; font.features: ({ "tnum": 1 }) }

    Sleeve {
        id: clock
        readonly property bool pomodoro: page.timer === "pomodoro"
        readonly property int cycles: Math.max(1, Number(TimerService.cyclesBeforeLongBreak) || 4)
        readonly property int cycle: Math.max(0, Number(TimerService.pomodoroCycle) || 0) % clock.cycles
        visible: page.timer.length > 0
        title: String(page.island?.timerLabel ?? "")
        meta: page.paused ? Translation.tr("Paused") : clock.pomodoro ? Translation.tr("Cycle %1 of %2").arg(clock.cycle + 1).arg(clock.cycles) : Translation.tr("Running")
        figure: page.island?.clockText(page.island.timerSeconds) ?? ""
        countDown: page.timer !== "stopwatch"
        progress: page.timer === "stopwatch" || clock.pomodoro ? -1 : Number(page.island?.timerProgress ?? 0)
        Key { glyph: "close"; label: Translation.tr("Stop"); onClicked: TimerService.stopTimer(page.timer) }
        Key { lead: true; glyph: page.paused ? "play_arrow" : "pause"; label: page.paused ? Translation.tr("Resume") : Translation.tr("Pause"); onClicked: TimerService.toggleTimer(page.timer) }
        // A pomodoro's stages, a focus three times a break; the one running fills with the time spent in it.
        steps: Repeater {
            id: stages
            model: clock.pomodoro ? clock.cycles * 2 : 0
            Rectangle {
                id: stage
                required property int index
                readonly property int here: clock.cycle * 2 + (TimerService.pomodoroBreak ? 1 : 0)
                readonly property real fill: stage.index < stage.here ? 1 : stage.index === stage.here ? Number(page.island?.timerProgress ?? 0) : 0
                readonly property real unit: (clock.width - (stages.count - 1) * Math.round(4 * page.d)) / (clock.cycles * 4)
                width: Math.floor(stage.unit * (stage.index % 2 === 1 ? 1 : 3))
                height: Math.round(3 * page.d)
                radius: height / 2
                color: IrisTone.line
                Rectangle { visible: stage.fill > 0; width: Math.max(height, Math.round(parent.width * Math.min(1, stage.fill))); height: parent.height; radius: height / 2; color: IrisTone.ink }
            }
        }
    }

    Sleeve {
        id: tape
        visible: page.recording
        title: Translation.tr("Screen recording")
        meta: RecorderStatus.effectiveAudioMode === "none" ? Translation.tr("No audio")
            : RecorderStatus.effectiveAudioMode === "microphone" ? Translation.tr("Microphone")
            : RecorderStatus.effectiveAudioMode === "both" ? Translation.tr("System and microphone") : Translation.tr("System audio")
        figure: page.island?.clockText(RecorderStatus.elapsedSeconds) ?? ""
        Key {
            lead: true
            glyph: "stop"
            label: Translation.tr("Stop")
            onClicked: {
                Quickshell.execDetached(Directories.recordCommand.concat(["--stop"]))
                RecorderStatus.scheduleQuickCheck()
            }
        }
    }

    Repeater {
        model: page.jobs
        AlbumSlab {
            id: job
            required property var modelData
            required property int index
            ruled: job.index > 0
            readonly property real value: Number(job.modelData.progress ?? -1)
            readonly property bool ended: Boolean(job.modelData.ended)
            readonly property bool failed: Boolean(job.modelData.failed)
            readonly property var actions: job.ended ? [] : Array.from(job.modelData.actions ?? [])
            readonly property string app: String(job.modelData.app ?? "")
            function stops(action: var): bool { return /^(cancel|stop|abort)$/i.test(action.id) }
            width: page.width
            Column {
                width: parent.width
                spacing: Math.round(8 * page.d)
                Line {
                    glyph: job.failed ? "error" : job.ended ? "check" : String(job.modelData.glyph ?? "bolt")
                    tint: job.failed ? IrisTone.danger : IrisTone.ink
                    title: String(job.modelData.title ?? "")
                    meta: [job.app !== title ? job.app : "", String(job.modelData.detail ?? "")].filter(part => part.length > 0).join(" · ")
                    Figure {
                        visible: text.length > 0
                        text: job.ended ? "" : job.value >= 0 ? (page.island?.percentOf(job.modelData) ?? "") + "%" : page.island?.elapsedOf(job.modelData) ?? ""
                    }
                    AlbumMark { anchors.verticalCenter: parent.verticalCenter; size: Math.round(16 * page.d); ink: IrisTone.ink3; glyph: "close"; label: job.ended ? Translation.tr("Dismiss") : Translation.tr("Hide"); onClicked: LiveActivities.dismiss(String(job.modelData.id)) }
                }
                Rectangle {
                    id: rail
                    visible: !job.ended
                    width: parent.width
                    height: Math.round(2 * page.d)
                    radius: height / 2
                    color: IrisTone.line
                    clip: true
                    Rectangle {
                        id: run
                        width: job.value >= 0 ? Math.max(height, Math.round(parent.width * Math.min(1, job.value))) : Math.round(parent.width * 0.3)
                        height: parent.height
                        radius: height / 2
                        color: IrisTone.ink
                        Behavior on width { enabled: job.value >= 0; NumberAnimation { duration: IrisStyle.duration(320); easing.type: Easing.OutCubic } }
                        SequentialAnimation on x {
                            running: !job.ended && job.value < 0 && rail.visible && (page.island?.visualExpanded ?? false) && IrisStyle.motionEnabled
                            loops: Animation.Infinite
                            onRunningChanged: if (!running) run.x = 0
                            NumberAnimation { from: 0; to: rail.width * 0.7; duration: 1100; easing.type: Easing.InOutSine }
                            NumberAnimation { from: rail.width * 0.7; to: 0; duration: 1100; easing.type: Easing.InOutSine }
                        }
                    }
                }
                Flow {
                    width: parent.width
                    visible: job.actions.length > 0
                    spacing: Math.round(6 * page.d)
                    Repeater {
                        model: job.actions
                        IrisButton {
                            required property var modelData
                            readonly property bool stop: job.stops(modelData)
                            text: modelData.text.length > 0 ? modelData.text : Translation.tr("Stop")
                            danger: stop
                            emphasized: !stop && modelData === job.actions.filter(action => !job.stops(action)).pop()
                            onClicked: Notifications.attemptInvokeAction(job.modelData.notificationId, modelData.id)
                        }
                    }
                }
            }
        }
    }

    // The song goes on beside the rest: a tap opens its page.
    Item {
        id: song
        visible: page.count > 0 && (page.island?.hasMedia ?? false)
        width: parent.width
        height: Math.round(60 * page.d)
        Rectangle { width: parent.width; height: 1; color: IrisTone.line }
        PlayerBase { id: media; player: page.island?.player ?? null }
        TapHandler { onTapped: page.island.page = "media" }
        HoverHandler { cursorShape: Qt.PointingHandCursor }
        IrisArtwork { id: sleeveArt; y: Math.round(10 * page.d); width: Math.round(40 * page.d); height: width; source: MediaArtwork.displaySource; radius: Math.round(6 * page.d) }
        Column {
            x: sleeveArt.x + sleeveArt.width + Math.round(10 * page.d)
            width: songKeys.x - x - Math.round(4 * page.d)
            anchors.verticalCenter: parent.verticalCenter
            AlbumWords { width: parent.width; text: StringUtils.cleanMusicTitle(page.island?.title ?? ""); font.pixelSize: IrisStyle.typeLabel; color: IrisTone.ink }
            AlbumWords { width: parent.width; voice: "detail"; color: IrisTone.ink2; text: page.island?.ytMusic ? YtMusic.currentArtist : String(MprisController.artistOf(page.island?.player) ?? "") }
        }
        Row {
            id: songKeys
            anchors.right: parent.right
            anchors.rightMargin: -skip.air
            anchors.verticalCenter: parent.verticalCenter
            AlbumMark { ink: IrisTone.ink; size: Math.round(24 * page.d); glyph: page.island?.playing ? "pause" : "play_arrow"; label: page.island?.playing ? Translation.tr("Pause") : Translation.tr("Play"); onClicked: media.togglePlaying() }
            AlbumMark { id: skip; anchors.verticalCenter: parent.verticalCenter; ink: IrisTone.ink; size: Math.round(19 * page.d); glyph: "fast_forward"; label: Translation.tr("Next track"); enabled: media.effectiveCanGoNext; onClicked: media.next() }
        }
    }

    // What listens, looks or runs on a battery of its own.
    AlbumSlab {
        width: parent.width
        visible: page.privacy || (page.count > 0 && page.devices.length > 0)
        Column {
            width: parent.width
            spacing: Math.round(8 * page.d)
            Line {
                visible: page.island?.micTile ?? false
                glyph: "mic"
                tint: IrisStyle.identity.orange
                title: Translation.tr("Microphone")
                meta: Privacy.micApps.join(", ") || Translation.tr("An app")
                IrisButton { text: Audio.micMuted ? Translation.tr("Unmute") : Translation.tr("Mute"); selected: Audio.micMuted; onClicked: Audio.toggleMicMute() }
            }
            Line {
                visible: page.island?.cameraTile ?? false
                glyph: "photo_camera"
                tint: IrisStyle.identity.green
                title: Translation.tr("Camera")
                meta: Privacy.cameraApps.join(", ") || Translation.tr("An app")
            }
            Repeater {
                model: Privacy.casts
                Line {
                    id: cast
                    required property var modelData
                    glyph: "screen_share"
                    tint: IrisTone.ink
                    title: Translation.tr("Screen")
                    meta: [Privacy.castViewer(cast.modelData), Privacy.castTarget(cast.modelData)].filter(part => part.length > 0).join(" · ") || Translation.tr("An app")
                    IrisButton {
                        // niri can only stop PipeWire casts; a screencopy one is stopped by the app that runs it.
                        visible: cast.modelData.kind === "PipeWire"
                        text: Translation.tr("Stop")
                        danger: true
                        onClicked: NiriService.stopCast(cast.modelData.session_id)
                    }
                }
            }
            Repeater {
                model: page.count > 0 ? page.devices : []
                Line {
                    id: device
                    required property var modelData
                    readonly property real level: Number(device.modelData.battery ?? 0)
                    glyph: BluetoothStatus.iconForDevice(device.modelData)
                    tint: device.level <= 0.2 ? IrisTone.danger : IrisTone.ink
                    title: String(device.modelData.name ?? "")
                    meta: Translation.tr("Connected")
                    Figure { text: Math.round(device.level * 100) + "%" }
                }
            }
        }
    }
}
