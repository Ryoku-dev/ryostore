pragma Singleton

import QtQuick
import Quickshell
import stage.services as Platform
import ".."

Singleton {
    id: root
    property var alert: null

    function dismissAlert(): void { alert = null; }

    Connections {
        target: Platform.TimerService
        enabled: Runtime.subshellActive
        function onCountdownFinished(countdown): void {
            root.alert = {
                kind: "countdown",
                label: String(countdown?.label ?? "") || Platform.Translation.tr("Timer"),
                minutes: Math.round(Number(countdown?.durationSeconds ?? 0) / 60)
            };
        }
        function onPomodoroPhaseFinished(phase): void { root.alert = phase; }
    }
    Connections {
        target: Runtime
        function onSubshellActiveChanged(): void {
            if (!Runtime.subshellActive) root.alert = null;
        }
    }
}
