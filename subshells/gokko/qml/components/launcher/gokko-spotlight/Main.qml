import QtQuick
import gokko

// MacShell's Spotlight as a Ryoku launcher. Spotlight lives on MacBar's
// per-output windows and opens on the focused output; "home" closes it from
// any panel, as its own key does.
Item {
    id: launcher

    readonly property bool shown: !!Runtime.bar && Runtime.bar.hostPop === "spot"

    function show(mon) {
        Runtime.withBar("launcher", bar => {
            if (bar.hostPop !== "spot")
                bar.spotOpen("home");
        });
    }

    function hide() {
        Runtime.withBar("launcher", bar => {
            if (bar.hostPop === "spot")
                bar.spotOpen("home");
        });
    }

    function toggle(mon) {
        if (launcher.shown)
            launcher.hide();
        else
            launcher.show(mon);
    }

    function stateDump() {
        return JSON.stringify({
            "shown": launcher.shown,
            "spotlight": !!Runtime.bar && Runtime.bar.spotlightEnabled
        });
    }

    width: 0
    height: 0
    Component.onCompleted: Runtime.launcherUsers++
    Component.onDestruction: {
        launcher.hide();
        Qt.callLater(function() {
            Runtime.launcherUsers--;
        });
    }
}
