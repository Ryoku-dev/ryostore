import QtQuick
import Quickshell
import "../../../ryoku"
import "../../../modules/common"
import "../../../modules/tablet/sidebarDashboard"
import "../../.."

// The tablet family's notification shade as Ryoku's control menu (Super+Escape):
// the status line, the touch quick-toggle grid with its dialogs, the system
// actions and the notifications, laid out like Android's landscape shade over the
// whole screen. Upstream reveals each section with the shade's pull
// (TabletDashboardGestureController.progress), so opening drives that controller
// exactly as the bar button and the top-edge pull do; while this part is the
// open menu PanelHost leaves the shared dashboard flag to it.
Item {
    id: root

    property var screen: null
    property real us: 1
    property bool active: false
    property real availableWidth: 0
    property real availableHeight: 0
    readonly property bool ready: PanelHost.booted
    readonly property string placement: "top-center"

    signal closeRequested()

    implicitWidth: root.availableWidth
    implicitHeight: root.availableHeight

    function sync() {
        if (!root.ready)
            return;
        PanelHost.wSidebarOpen = root.active;
        if (root.active)
            TabletDashboardGestureController.open(root.screen ? root.screen.name : "");
        else if (TabletDashboardGestureController.progress > 0.001)
            TabletDashboardGestureController.close();
    }
    onActiveChanged: root.sync()
    onReadyChanged: root.sync()
    Component.onCompleted: {
        if (!root.ready)
            Qt.callLater(() => PanelHost.boot());
        else
            root.sync();
    }
    Component.onDestruction: {
        if (root.ready)
            PanelHost.wSidebarOpen = false;
    }

    // Closed from inside (a swipe, Back, a notification's action): Ryoku's panel follows
    Connections {
        target: root.ready ? GlobalStates : null
        function onDashboardPanelOpenChanged() {
            if (!GlobalStates.dashboardPanelOpen && root.active && !TabletDashboardGestureController.tracking
                    && TabletDashboardGestureController.progress < 0.999)
                root.closeRequested();
        }
    }

    Loader {
        anchors.fill: parent
        active: root.ready && (root.active || TabletDashboardGestureController.progress > 0.001)
        focus: root.active
        sourceComponent: TabletDashboardContent {
            focus: true
            onDismissRequested: root.closeRequested()
        }
    }
}
