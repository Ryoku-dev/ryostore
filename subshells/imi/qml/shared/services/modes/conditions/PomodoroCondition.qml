import stage.services as PlatformTimers
import QtQuick
import "../.."
import ".."

/**
 * The Pomodoro timer is running, in a focus lap (`phase: focus`), a
 * break (`break`) or either (`any`).
 */
ModeCondition {
    id: root
    readonly property string phase: ["focus", "break", "any"].indexOf(root.params?.phase) !== -1
        ? root.params.phase : "any"

    readonly property bool phaseOk: root.phase === "any"
        || (root.phase === "break") === PlatformTimers.TimerService.pomodoroBreak

    satisfied: PlatformTimers.TimerService.pomodoroRunning && root.phaseOk
    reason: !PlatformTimers.TimerService.pomodoroRunning ? "stopped" : (PlatformTimers.TimerService.pomodoroBreak ? "break" : "focus")
}
