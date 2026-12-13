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

    // true from the start request until the clip is saved, as upstream's
    // optimistic `running` was
    readonly property bool running: Ryoku.Recorder.active
    readonly property bool paused: Ryoku.Recorder.paused
    readonly property real elapsed: Ryoku.Recorder.elapsedSec
    // upstream polled while a card held a Ref; the Recorder needs no poll
    property int refCount: 0

    // upstream's `caelestia record` flags: -r region, -s sound, -sr both
    function ryokuStartArgs(extraArgs: list<string>): list<string> {
        if (extraArgs.includes("-sr"))
            return ["--region", "--with-desktop-audio"];
        if (extraArgs.includes("-r"))
            return ["--region"];
        if (extraArgs.includes("-s"))
            return ["--with-desktop-audio"];
        return [];
    }

    function start(extraArgs = []): void {
        Ryoku.Recorder.start(root.ryokuStartArgs(extraArgs));
    }

    function stop(): void {
        Ryoku.Recorder.stop();
    }

    function togglePause(): void {
        Ryoku.Recorder.togglePause();
    }
}
