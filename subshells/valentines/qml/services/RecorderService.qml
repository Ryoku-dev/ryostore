/* SPDX-License-Identifier: GPL-3.0-only */
pragma Singleton
import QtQuick

QtObject {
    id: rec

    property var hostRecorder: null
    readonly property bool active: hostRecorder ? !!(hostRecorder.recording || hostRecorder.active) : false
    readonly property int elapsedSeconds: hostRecorder ? Number(hostRecorder.elapsed || hostRecorder.elapsedSeconds || 0) : 0

    function formattedElapsed() {
        var total = Math.max(0, Math.floor(elapsedSeconds));
        var m = Math.floor(total / 60);
        var s = total % 60;
        return (m < 10 ? "0" + m : m) + ":" + (s < 10 ? "0" + s : s);
    }

    function stop() {
        if (hostRecorder && typeof hostRecorder.stop === "function") {
            hostRecorder.stop();
        }
    }
}
