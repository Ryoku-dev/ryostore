import QtQuick
import Quickshell
import shell.services as Ryoku
pragma Singleton

// Ryoku adapter for minflair's RecorderService. Upstream toggled a wf-recorder
// script and polled pidof for state. In Ryoku, Ryoku.Recorder owns recording
// (GPU Screen Recorder through the daemon's record verbs) and its live state,
// so `running` and the elapsed time are read from it and `toggle()` starts or
// stops through it. Upstream's flags map onto Ryoku's record arguments:
// -s (system audio) -> --with-desktop-audio, -r (pick a region) -> --region,
// which lets ryoku-cmd-record ask for the region itself; -g is a picked one.
Singleton {
    id: root

    readonly property bool running: Ryoku.Recorder.active
    readonly property int durationInSeconds: Ryoku.Recorder.elapsedSec
    // Saving a capture: upstream's "pending" state, under the name it reads.
    readonly property bool pending: Ryoku.Recorder.stopping
    readonly property string niriState: pending ? "stopping" : "idle"
    readonly property bool busy: running || pending || Ryoku.Recorder.countingDown
    readonly property bool counting: running && !pending

    function formattedTime() {
        return Ryoku.Recorder.fmt(Ryoku.Recorder.elapsedSec);
    }

    function toggle(args) {
        if (Ryoku.Recorder.active || Ryoku.Recorder.countingDown) {
            Ryoku.Recorder.stop();
            return ;
        }
        let flags = args || [];
        let recordArgs = [];
        if (flags.indexOf("-r") !== -1)
            recordArgs.push("--region");

        // -g "x,y WxH" (a region already picked) becomes GSR's WxH+X+Y.
        const at = flags.indexOf("-g");
        const box = at !== -1 ? /^(-?\d+),(-?\d+) (\d+x\d+)$/.exec(flags[at + 1]) : null;
        if (box)
            recordArgs.push("--region", "--geometry", box[3] + "+" + box[1] + "+" + box[2]);

        if (flags.indexOf("-s") !== -1)
            recordArgs.push("--with-desktop-audio");

        Ryoku.Recorder.start(recordArgs);
    }

}
