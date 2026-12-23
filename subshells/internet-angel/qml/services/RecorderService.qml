/* SPDX-License-Identifier: GPL-3.0-only */
pragma Singleton
import QtQuick
import Quickshell

QtObject {
    id: rec

    property var hostRecorder: null

    readonly property bool recording: !!(hostRecorder && (hostRecorder.recording || hostRecorder.active))
    readonly property string elapsed: hostRecorder && hostRecorder.elapsed
        ? String(hostRecorder.elapsed) : "00:00"

    function stop() {
        if (hostRecorder && typeof hostRecorder.stop === "function") {
            hostRecorder.stop();
        } else {
            Quickshell.execDetached(["ryoku-shell", "record", "stop"]);
        }
    }
}
