import QtQuick
import Quickshell
import inir.services
import inir.modules.common
import inir.modules.waffle.looks
import inir.modules.waffle.state

BarButton {
    id: root

    readonly property bool pomodoro: TimerService?.pomodoroRunning ?? false
    readonly property bool countdown: TimerService?.countdownRunning ?? false
    readonly property bool stopwatch: TimerService?.stopwatchRunning ?? false
    readonly property bool resting: TimerService?.pomodoroBreak ?? false
    readonly property string output: root.QsWindow.window?.screen?.name ?? ""
    readonly property bool covered: root.output.length > 0 && !NiriService.inOverview && GameMode.hasFullscreenOnOutput(root.output)

    function clock(seconds: int): string {
        return `${Math.floor(seconds / 60).toString().padStart(2, "0")}:${Math.floor(seconds % 60).toString().padStart(2, "0")}`
    }

    visible: root.pomodoro || root.countdown || root.stopwatch
    contentWidth: row.implicitWidth
    tip: {
        if (root.pomodoro) {
            const mode = (TimerService?.pomodoroLongBreak ?? false) ? Translation.tr("Long break") : root.resting ? Translation.tr("Break") : Translation.tr("Focus")
            return `Pomodoro: ${mode} (${(TimerService?.pomodoroCycle ?? 0) + 1}/${TimerService?.cyclesBeforeLongBreak ?? 4})`
        }
        return root.countdown ? Translation.tr("Countdown timer") : root.stopwatch ? Translation.tr("Stopwatch") : ""
    }
    onClicked: {
        if (root.pomodoro) TimerService.togglePomodoro()
        else if (root.countdown) TimerService.toggleCountdown()
        else if (root.stopwatch) TimerService.toggleStopwatch()
    }
    onContextRequested: {
        WaffleState.widgetsOpen = true
        if (Persistent?.states?.sidebar?.bottomGroup) Persistent.states.sidebar.bottomGroup.tab = 3
    }

    Row {
        id: row
        anchors.centerIn: parent
        spacing: Lattice.space3

        LIcon {
            id: glyph
            anchors.verticalCenter: parent.verticalCenter
            name: root.pomodoro ? (root.resting ? "drink-coffee" : "flash-on") : "timer"
            color: root.pomodoro && !root.resting ? Lattice.accentText : Lattice.text

            SequentialAnimation on opacity {
                running: root.visible && !root.covered && Lattice.motion && root.pomodoro && !root.resting
                loops: Animation.Infinite
                onStopped: glyph.opacity = 1
                NumberAnimation { to: 0.5; duration: 800; easing.type: Easing.InOutSine }
                NumberAnimation { to: 1; duration: 800; easing.type: Easing.InOutSine }
            }
        }
        LText {
            anchors.verticalCenter: parent.verticalCenter
            tabular: true
            text: root.pomodoro ? root.clock(TimerService?.pomodoroSecondsLeft ?? 0)
                : root.countdown ? root.clock(TimerService?.countdownSecondsLeft ?? 0)
                : root.stopwatch ? root.clock(Math.floor((TimerService?.stopwatchTime ?? 0) / 100)) : ""
        }
    }
}
