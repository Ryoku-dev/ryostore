import QtQuick
import gokko

// MacShell's clipboard history: Spotlight opened on its Clipboard panel.
Item {
    id: clipboard

    readonly property bool shown: !!Runtime.bar && Runtime.bar.hostPop === "spot"

    function show(mon) {
        Runtime.withBar("clipboard", bar => bar.spotOpen("clip"));
    }

    function hide() {
        Runtime.withBar("clipboard", bar => {
            if (bar.hostPop === "spot")
                bar.spotOpen("home");
        });
    }

    function toggle(mon) {
        if (clipboard.shown)
            clipboard.hide();
        else
            clipboard.show(mon);
    }

    function stateDump() {
        return JSON.stringify({
            "shown": clipboard.shown,
            "history": !!Runtime.bar && Runtime.bar.clipHistory
        });
    }

    width: 0
    height: 0
    Component.onCompleted: Runtime.clipboardUsers++
    Component.onDestruction: {
        clipboard.hide();
        Qt.callLater(function() {
            Runtime.clipboardUsers--;
        });
    }
}
