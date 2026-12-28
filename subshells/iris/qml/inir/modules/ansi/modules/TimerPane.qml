pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.modules.ansi.style

// Focus, countdown and stopwatch, tall.
Pane {
    id: root
    property string mode: TimerService.stopwatchRunning ? "watch" : TimerService.countdownRunning ? "count" : "focus"
    readonly property bool running: root.mode === "focus" ? TimerService.pomodoroRunning && !TimerService.pomodoroPaused : root.mode === "count" ? TimerService.countdownRunning && !TimerService.countdownPaused : TimerService.stopwatchRunning && !TimerService.stopwatchPaused
    readonly property int seconds: root.mode === "focus" ? TimerService.pomodoroSecondsLeft : root.mode === "count" ? TimerService.countdownSecondsLeft : Math.floor(TimerService.stopwatchTime / 100)
    readonly property int whole: root.mode === "focus" ? TimerService.pomodoroLapDuration : root.mode === "count" ? TimerService.countdownDuration : 0
    readonly property string written: (root.seconds >= 3600 ? Math.floor(root.seconds / 3600) + ":" : "") + String(Math.floor(root.seconds % 3600 / 60)).padStart(2, "0") + ":" + String(root.seconds % 60).padStart(2, "0")
    status: root.mode === "focus" ? (TimerService.pomodoroBreak ? Translation.tr("Break") : Translation.tr("Focus")) + " " + (TimerService.pomodoroCycle + 1) + "/" + TimerService.cyclesBeforeLongBreak : ""
    hints: "␣ " + Translation.tr("Start") + "  r " + Translation.tr("Reset") + (root.mode === "count" ? "  +/- " + Translation.tr("minute") : "")
    function flip(): void { root.mode === "focus" ? TimerService.togglePomodoro() : root.mode === "count" ? TimerService.toggleCountdown() : TimerService.toggleStopwatch() }
    function reset(): void { root.mode === "focus" ? TimerService.resetPomodoro() : root.mode === "count" ? TimerService.resetCountdown() : TimerService.stopwatchReset() }
    function add(minutes: int): void { root.mode === "focus" ? TimerService.adjustPomodoroLap(minutes * 60) : TimerService.adjustCountdownDuration(minutes * 60) }
    function key(event: var): bool {
        switch (event.key) {
        case Qt.Key_Space: case Qt.Key_Return: root.flip(); return true
        case Qt.Key_R: root.reset(); return true
        case Qt.Key_Left: case Qt.Key_H: modes.step(-1); return true
        case Qt.Key_Right: case Qt.Key_L: modes.step(1); return true
        case Qt.Key_Plus: case Qt.Key_Up: root.add(1); return true
        case Qt.Key_Minus: case Qt.Key_Down: root.add(-1); return true
        }
        return false
    }
    TSegmented {
        id: modes
        visible: root.rows >= 7 && implicitWidth <= root.width
        anchors.horizontalCenter: parent.horizontalCenter
        width: Math.min(implicitWidth, root.width)
        activeFocusOnTab: false
        accessibleName: Translation.tr("Timer")
        current: root.mode
        options: [{ value: "focus", label: Translation.tr("Focus") }, { value: "count", label: Translation.tr("Countdown") }, { value: "watch", label: Translation.tr("Stopwatch") }]
        onPicked: value => root.mode = value
    }
    Column {
        anchors.centerIn: parent
        anchors.verticalCenterOffset: modes.visible ? Tui.ch / 2 : 0
        spacing: Math.round(Tui.ch / 2)
        TBig {
            id: figure
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.written
            tone: root.running ? Tui.accent : Tui.soft
            size: figure.fit(root.width, root.height - Tui.ch * 4)
        }
        TGauge { visible: root.whole > 0; anchors.horizontalCenter: parent.horizontalCenter; width: figure.width; value: root.seconds / Math.max(1, root.whole); tone: root.running ? Tui.accent : Tui.soft }
        Row {
            visible: root.rows >= 9
            spacing: Tui.cw
            anchors.horizontalCenter: parent.horizontalCenter
            TButton { visible: root.mode !== "watch"; plain: true; raw: true; focusable: false; label: "-"; name: Translation.tr("One minute less"); onClicked: root.add(-1) }
            TButton { focusable: false; label: root.running ? Translation.tr("Pause") : Translation.tr("Start"); on: root.running; onClicked: root.flip() }
            TButton { focusable: false; label: Translation.tr("Reset"); onClicked: root.reset() }
            TButton { visible: root.mode !== "watch"; plain: true; raw: true; focusable: false; label: "+"; name: Translation.tr("One minute more"); onClicked: root.add(1) }
        }
    }
}
