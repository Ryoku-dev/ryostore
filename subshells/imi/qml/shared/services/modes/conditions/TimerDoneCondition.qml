import stage.services as PlatformTimers
import QtQuick
import "../.."
import ".."

/**
 * Event: a countdown timer reaches zero.
 */
ModeCondition {
    id: root

    readonly property Connections link: Connections {
        target: PlatformTimers.TimerService
        function onCountdownFinished(countdown) {
            root.pulse(String(countdown?.label ?? "timer"));
        }
    }
}
