//@ pragma UseQApplication

import QtQuick
import Quickshell
import "../../../launcher" as PythonVariant
import "../../.."

Scope {
    id: root

    Component.onCompleted: Runtime.launcherUsers++
    Component.onDestruction: Qt.callLater(function() { Runtime.launcherUsers--; })
    property bool openRequested: false
    readonly property bool shown: openRequested || closing
    property string monitor: ""
    property bool closing: false

    // The host bridge the surface binds against (the surface reads
    // host.hostScreen / host.hostVisible through these).
    property var hostScreen: null
    property alias hostVisible: root.openRequested

    function screenFor(mon) {
        if (mon && mon !== "") {
            const list = Quickshell.screens || [];
            for (let i = 0; i < list.length; i++)
                if (list[i].name === mon) return list[i];
        }
        return Quickshell.primaryScreen ?? (Quickshell.screens && Quickshell.screens.length > 0 ? Quickshell.screens[0] : null);
    }

    function show(mon) {
        closeSettler.stop();
        root.closing = false;
        if (mon) root.monitor = mon;
        root.hostScreen = root.screenFor(root.monitor);
        surfaceLoader.active = true;
        root.openRequested = true;
    }
    function hide() {
        if (!root.openRequested)
            return;
        root.closing = true;
        root.openRequested = false;
        closeSettler.restart();
    }
    function toggle(mon) { root.openRequested ? root.hide() : root.show(mon); }
    function stateDump() {
        const s = surfaceLoader.item;
        return {
            open: root.openRequested,
            query: s ? s.query : "",
            resultCount: s ? s.resultCount : 0,
            tab: s ? s.currentTabIndex : 0
        };
    }

    Timer {
        id: closeSettler
        interval: 700
        onTriggered: root.closing = false
    }

    Loader {
        id: surfaceLoader
        // Born closed: the surface animates its reveal on a visibility change,
        // so it must exist before the first show flips hostVisible.
        active: false
        asynchronous: false
        sourceComponent: Component {
            PythonVariant.LauncherSurface {
                host: root
                onCloseRequested: root.hide()
            }
        }
    }
}
