import QtQuick
import Quickshell
import Quickshell.Wayland
import Ryoku.Ui.Singletons
import "lib/strings.js" as Strings

// Yu Launcher: apps, files and the web in the active yu-panda style, centred or
// fullscreen, with the user's image, weather, music and Bluetooth beside them.
Scope {
    id: root

    // ── the contract the shell's launcher host drives ───────────────────
    property bool openRequested: false
    // the window stays up while the close animation plays
    property bool mapped: false
    readonly property bool shown: root.mapped
    property string monitor: ""

    function show(mon) {
        root.monitor = mon || "";
        appSession.reset();
        leave.stop();
        root.mapped = true;
        root.openRequested = true;
    }
    function hide() {
        if (!root.openRequested)
            return;
        root.openRequested = false;
        if (appLook.exitMs > 0)
            leave.restart();
        else
            root.mapped = false;
    }
    function toggle(mon) {
        root.openRequested ? root.hide() : root.show(mon);
    }
    function stateDump() {
        return { open: root.openRequested, query: appSession.query, resultCount: appSession.total,
            mode: appPrefs.value.mode, style: appLook.style.id };
    }

    // the output the host named, else the focused one
    readonly property var output: {
        const screens = Quickshell.screens;
        const wanted = root.monitor.length > 0 ? root.monitor : Wm.focusedOutput;
        for (let i = 0; i < screens.length; i++)
            if (screens[i].name === wanted)
                return screens[i];
        return screens.length > 0 ? screens[0] : null;
    }

    Timer {
        id: leave
        interval: appLook.exitMs
        onTriggered: root.mapped = false
    }

    Prefs { id: appPrefs }
    Look { id: appLook; catalog: Strings.CATALOG }
    Session {
        id: appSession
        prefs: appPrefs
        onDone: root.hide()
    }

    LazyLoader {
        active: root.mapped && root.output !== null

        PanelWindow {
            screen: root.output
            color: "transparent"
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "launcher"
            // let go of the keyboard at once, so the app being opened gets it
            WlrLayershell.keyboardFocus: root.openRequested ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
            anchors {
                top: true
                bottom: true
                left: true
                right: true
            }

            Stage {
                anchors.fill: parent
                look: appLook
                prefs: appPrefs
                session: appSession
                open: root.openRequested
                live: root.openRequested
                onDismiss: root.hide()
            }
        }
    }
}
