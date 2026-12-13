import QtQuick
import Quickshell
import "../../../ryoku"
import "../../../modules/common"
import "../../../modules/ii/sidebarDashboard"
import "../../.."

// ii's right sidebar (the dashboard: quick toggles, sliders, notifications,
// calendar and the rest) as Ryoku's control menu, Super+Escape. Ryoku's panel
// holds it on the right edge at full height; the content is upstream's own.
// GlobalStates.sidebarRightOpen follows the panel, as upstream's window sets it.
Item {
    id: root

    property var screen: null
    property real us: 1
    property bool active: false
    property real availableWidth: 0
    property real availableHeight: 0
    // ii's singletons build on an event-loop turn of their own (see PanelClaim);
    // nothing here reads them before that.
    readonly property bool ready: PanelHost.booted
    readonly property string placement: root.ready && Config.options.sidebar.position === "left" ? "left" : "right"

    signal closeRequested()

    implicitWidth: root.ready ? Appearance.sizes.sidebarWidth : 0
    implicitHeight: root.availableHeight

    function syncOpen() {
        PanelHost.iiSidebarOpen = root.active;
        if (root.ready && GlobalStates.sidebarRightOpen !== root.active)
            GlobalStates.sidebarRightOpen = root.active;
    }
    onActiveChanged: root.syncOpen()
    onReadyChanged: {
        if (root.active)
            root.syncOpen();
    }
    Component.onCompleted: {
        if (!root.ready)
            Qt.callLater(() => PanelHost.boot());
    }
    Component.onDestruction: PanelHost.iiSidebarOpen = false

    Connections {
        target: root.ready ? GlobalStates : null
        function onSidebarRightOpenChanged() {
            if (!GlobalStates.sidebarRightOpen && root.active)
                root.closeRequested();
        }
    }

    Loader {
        anchors.fill: parent
        active: root.ready
        sourceComponent: SidebarDashboardContent {}
    }
}
