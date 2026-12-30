pragma Singleton

import QtQuick
import Quickshell
import shell.services as Ryoku

// Upstream's recorder service on Ryoku's Recorder. Ryoku keeps the capture
// (GPU Screen Recorder behind `ryoku-shell record`) and its state, so the card
// reads that state instead of polling `pidof gpu-screen-recorder`, and its
// buttons call the Recorder instead of `caelestia record`.
Singleton {
    id: root

    // true from the start request until the clip is saved, as upstream's optimistic `running` was
    readonly property bool running: Ryoku.Recorder.active
    readonly property bool paused: Ryoku.Recorder.paused
    readonly property real elapsed: Ryoku.Recorder.elapsedSec
    // Ryoku's Recorder says nothing about a capture that is still starting or stopping.
    readonly property bool starting: false
    readonly property bool stopping: false

    function startRecording(region = false, sound = false): void {
        const args = [];
        if (region)
            args.push("--region");
        if (sound)
            args.push("--with-desktop-audio");
        Ryoku.Recorder.start(args);
    }

    function stopRecording(): void {
        Ryoku.Recorder.stop();
    }

    function togglePause(): void {
        Ryoku.Recorder.togglePause();
    }
}
