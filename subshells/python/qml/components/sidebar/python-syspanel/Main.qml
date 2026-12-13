// Python is based on Serpantinum by ilyamiro, AGPL-3.0-or-later.
// Ryoku adapter: Serpantinum's system panel (syspanel/SystemPanel.qml) as
// Ryoku's control menu (Super+Escape). Ryoku's sidebar window hosts it in place
// of the panels window Serpantinum slides it into; it keeps its own side, size,
// intro and exit. The root stands in for that window: the panel's
// ShellRouter.close("system") and dismissRequested close it.
import QtQuick
import "../../.."
import "../../../syspanel" as Syspanel

Item {
    id: masterWindow

    property var screen: null
    property real us: 1
    property bool active: false
    property real availableWidth: 0
    property real availableHeight: 0
    signal closeRequested()

    // Serpantinum slides the panel in from the side away from a right-hand bar.
    readonly property string placement: panel.isLeftAnchored ? "left" : "right"
    implicitWidth: Math.min(Scaler.s(500), masterWindow.availableWidth > 0 ? masterWindow.availableWidth : Scaler.s(500))
    implicitHeight: masterWindow.availableHeight

    function switchWidget(name, argument) {
        if (name === "hidden" || name === "") masterWindow.closeRequested();
    }

    function sync() {
        if (masterWindow.active)
            panel.visible = true;
        else if (panel.visible)
            panel.startExit(function() { panel.visible = false; });
    }
    onActiveChanged: masterWindow.sync()

    Syspanel.SystemPanel {
        id: panel
        anchors.fill: parent
        // A self-close outside an exit (HostedPanel.finishExit) asks the host.
        onDismissRequested: masterWindow.closeRequested()
    }

    Component.onCompleted: {
        Runtime.acquire("sidebar");
        // The panel's own ShellRouter.close("system") reaches this host.
        ShellRouter.registerHost("system", masterWindow);
        masterWindow.sync();
    }
    Component.onDestruction: {
        ShellRouter.unregisterHost("system", masterWindow);
        Qt.callLater(function() { Runtime.release("sidebar"); });
    }
}
