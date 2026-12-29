pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.modules.waffle.looks

// Focus, the stopwatch and the timer. The one that runs leads with its time large, how far it is, and its keys; the
// others wait beside it (medium) or under it (large), each one press from running.
WaffleWidgetFace {
    id: root

    readonly property var timers: [
        {
            id: "focus",
            name: TimerService.pomodoroBreak ? (TimerService.pomodoroLongBreak ? Translation.tr("Long break") : Translation.tr("Break")) : Translation.tr("Focus"),
            glyph: TimerService.pomodoroBreak ? "leaf" : "timer",
            time: root.widget.formatSeconds(TimerService.pomodoroSecondsLeft),
            level: 1 - TimerService.pomodoroSecondsLeft / Math.max(1, TimerService.pomodoroLapDuration),
            running: TimerService.pomodoroRunning,
            held: TimerService.pomodoroPaused ?? false
        },
        {
            id: "stopwatch",
            name: Translation.tr("Stopwatch"),
            glyph: "schedule",
            time: root.widget.formatStopwatch(TimerService.stopwatchTime),
            level: (TimerService.stopwatchTime / 100 % 60) / 60,
            running: TimerService.stopwatchRunning,
            held: TimerService.stopwatchPaused ?? false
        },
        {
            id: "countdown",
            name: Translation.tr("Timer"),
            glyph: "bell",
            time: root.widget.formatSeconds(TimerService.countdownSecondsLeft),
            level: 1 - TimerService.countdownSecondsLeft / Math.max(1, TimerService.countdownDuration),
            running: TimerService.countdownRunning,
            held: TimerService.countdownPaused ?? false
        }
    ]
    readonly property int leadIndex: {
        const running = root.timers.findIndex(item => item.running)
        if (running >= 0) return running
        const held = root.timers.findIndex(item => item.held)
        return held >= 0 ? held : 2
    }
    readonly property var lead: root.timers[root.leadIndex]
    readonly property var rest: root.timers.filter((item, index) => index !== root.leadIndex)

    function toggle(id: string): void {
        if (id === "focus") TimerService.togglePomodoro()
        else if (id === "stopwatch") TimerService.toggleStopwatch()
        else TimerService.toggleCountdown()
    }
    function nudge(id: string, steps: int): void {
        if (id === "focus") TimerService.adjustPomodoroLap(steps * 60)
        else if (id === "countdown") TimerService.adjustCountdownDuration(steps * 60)
    }
    function reset(id: string): void {
        if (id === "focus") TimerService.resetPomodoro()
        else if (id === "stopwatch") TimerService.stopwatchReset()
        else TimerService.resetCountdown()
    }

    component TimerKeys: Row {
        id: keys
        required property var timer
        spacing: root.dp(6)
        FaceKey {
            face: root
            visible: keys.timer.id === "countdown" && !keys.timer.running && !root.small && !keys.timer.held
            glyph: "remove"
            Accessible.name: Translation.tr("1 minute less")
            onClicked: TimerService.adjustCountdownDuration(-60)
        }
        FaceKey {
            face: root
            visible: keys.timer.id === "countdown" && !keys.timer.running && !root.small && !keys.timer.held
            glyph: "add"
            Accessible.name: Translation.tr("1 minute more")
            onClicked: TimerService.adjustCountdownDuration(60)
        }
        FaceKey {
            face: root
            visible: keys.timer.running || keys.timer.held
            glyph: "restart"
            Accessible.name: Translation.tr("Reset")
            onClicked: root.reset(keys.timer.id)
        }
        FaceKey {
            face: root
            glyph: keys.timer.running ? "pause" : "play"
            lit: true
            Accessible.name: keys.timer.running ? Translation.tr("Pause") : Translation.tr("Start")
            onClicked: root.toggle(keys.timer.id)
        }
    }

    // The one that leads.
    Item {
        id: leadBox
        anchors.left: parent.left
        anchors.top: parent.top
        width: root.medium ? parent.width * 0.56 : parent.width
        height: root.large ? parent.height * 0.5 : parent.height

        MouseArea {
            property real rest: 0
            anchors.fill: parent
            acceptedButtons: Qt.NoButton
            enabled: root.lead.id !== "stopwatch" && !root.lead.running && !root.lead.held
            onWheel: wheel => {
                rest += wheel.angleDelta.y !== 0 ? wheel.angleDelta.y : -wheel.angleDelta.x
                if (Math.abs(rest) < 120) return
                root.nudge(root.lead.id, rest > 0 ? 1 : -1)
                rest = 0
            }
        }
        FaceHead {
            id: head
            face: root
            glyph: root.lead.glyph
            title: root.lead.name
            trailing: root.lead.running ? "" : root.lead.held ? Translation.tr("Paused") : ""
        }
        FaceDisplay {
            anchors.left: parent.left
            anchors.top: head.bottom
            anchors.topMargin: root.dp(5)
            anchors.bottom: leadKeys.top
            anchors.bottomMargin: root.dp(5)
            width: parent.width
            text: root.lead.time
            color: root.lead.running ? root.foreground : root.foregroundSecondary
            size: Math.max(root.dp(12), Math.min(height * 0.7, parent.width / Math.max(3, root.lead.time.length * 0.58)))
        }
        FaceBar {
            anchors.left: parent.left
            anchors.right: leadKeys.left
            anchors.rightMargin: root.dp(8)
            anchors.verticalCenter: leadKeys.verticalCenter
            visible: root.lead.id !== "stopwatch" && width > root.dp(4)
            implicitHeight: root.dp(5)
            animated: root.moving
            level: root.lead.level
            foreground: root.foreground
            tint: root.accent
        }
        TimerKeys {
            id: leadKeys
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            timer: root.lead
        }
    }

    // The others: beside the lead on medium, under it on large.
    Column {
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        width: root.medium ? parent.width * 0.4 : parent.width
        height: root.large ? parent.height * 0.44 : parent.height
        visible: !root.small

        Repeater {
            model: root.small ? [] : root.rest

            delegate: Item {
                id: other
                required property var modelData
                required property int index

                width: parent.width
                height: parent.height / 2

                Rectangle {
                    visible: other.index > 0 || root.large
                    width: parent.width
                    height: 1
                    color: Qt.alpha(root.foreground, 0.08)
                }
                Column {
                    anchors.left: parent.left
                    anchors.right: otherKey.left
                    anchors.rightMargin: root.dp(6)
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: root.dp(1)
                    FaceText {
                        width: parent.width
                        text: other.modelData.name
                        font.pixelSize: root.dp(12)
                        color: root.foregroundSecondary
                    }
                    FaceText {
                        width: parent.width
                        text: other.modelData.time
                        fontSizeMode: Text.HorizontalFit
                        minimumPixelSize: Math.max(1, root.dp(12))
                        figures: true
                        font.pixelSize: root.dp(root.large ? 23 : 18)
                        font.weight: Font.Medium
                        color: other.modelData.running ? root.foreground : root.foregroundSecondary
                    }
                }
                FaceKey {
                    id: otherKey
                    face: root
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    glyph: other.modelData.running ? "pause" : "play"
                    lit: other.modelData.running
                    Accessible.name: other.modelData.running ? Translation.tr("Pause") : Translation.tr("Start")
                    onClicked: root.toggle(other.modelData.id)
                }
            }
        }
    }
}
