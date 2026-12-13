pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Ryoku.Ui.Singletons
import shell.services as Platform
import "Singletons"

/**
 * One pill surface offered as a desktop part of its own: the controller
 * contract (shown, show, hide, toggle, stateDump) over one `surface`.
 *
 * While Ricelin's bar runs, the surface opens in that bar's pill, exactly as
 * the bar's own button opens it (Runtime.router). Without the bar the part
 * builds a pill of its own on the monitor it opens on (PillOverlay, solo),
 * grown straight into the surface, and lets it go once the surface has faded.
 */
Scope {
    id: root

    required property string surface

    readonly property var router: Runtime.router
    property bool soloOpen: false
    property string soloMon: ""
    // the surface the solo pill shows now: the part's own, or one its pages lead to
    property string soloSurface: ""
    property bool soloLeaving: false

    readonly property bool shown: root.router !== null
        ? root.router.openSurface === root.surface
        : root.soloOpen

    function show(mon) {
        const target = mon && mon.length > 0 ? mon : Wm.focusedOutput;
        if (root.router !== null) {
            root.router.openSurfaceOn(target, root.surface);
            return;
        }
        root.soloMon = target;
        root.soloSurface = root.surface;
        root.soloLeaving = false;
        root.soloOpen = true;
    }

    function hide() {
        if (root.router !== null) {
            if (root.router.openSurface === root.surface)
                root.router.close();
            return;
        }
        if (!root.soloOpen)
            return;
        root.soloOpen = false;
        root.soloLeaving = true;
        leave.restart();
    }

    function toggle(mon) {
        if (root.shown)
            root.hide();
        else
            root.show(mon);
    }

    function stateDump() {
        return ({
            shown: root.shown,
            surface: root.surface,
            host: root.router !== null ? "bar" : "solo",
            monitor: root.router !== null ? root.router.openMon : root.soloMon,
            showing: root.router !== null ? root.router.openSurface : root.soloSurface
        });
    }

    // A page of the solo pill asked for another surface: the launcher and the
    // other parts open through Ryoku's routes, the rest stay in this pill.
    function navigate(name) {
        if (name === "launcher") {
            Platform.ShellState.requestSurfaceActive("launcher", root.soloMon);
            root.hide();
            return;
        }
        if (Runtime.routeAway(name, root.soloMon)) {
            root.hide();
            return;
        }
        root.soloSurface = name;
    }

    // the solo pill lingers for its fade, then is dropped
    Timer {
        id: leave
        interval: Motion.morph
        onTriggered: root.soloLeaving = false
    }

    Component.onDestruction: root.soloOpen = false

    LazyLoader {
        active: root.router === null && (root.soloOpen || root.soloLeaving)

        PillOverlay {
            modelData: Quickshell.screens.find(s => s.name === root.soloMon) || Quickshell.screens[0]
            solo: true
            surface: root.soloOpen ? root.soloSurface : ""
            onRequestSurface: (name) => root.navigate(name)
            onRequestClose: root.hide()
        }
    }
}
