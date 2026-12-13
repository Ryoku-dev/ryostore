import QtQuick
import Ryoku.Ui.Singletons
import shell.services as Ryoku
import "../../../end4pc"
import "../../../end4pc/modules/common"
import "../../../end4pc/modules/ii/sidebarRight"
import "../../../ryoku"

// end-4-PC's right sidebar (quick toggles, sliders, notifications, calendar,
// media) as Ryoku's control menu. Ryoku's window hosts it on Super+Escape; the
// upstream open flag mirrors that window, so the item's own buttons that open or
// close the sidebar go through the same route.
Item {
    id: root
    property var screen: null
    property real us: 1
    property bool active: false
    property real availableWidth: 0
    property real availableHeight: 0
    signal closeRequested()

    readonly property string placement: "right"
    implicitWidth: Math.min(root.availableWidth, Appearance.sizes.sidebarWidth)
    implicitHeight: root.availableHeight

    onActiveChanged: Panels.set("sidebarRightOpen", root.active)

    Connections {
        target: GlobalStates
        function onSidebarRightOpenChanged() {
            if (Panels.writing)
                return;
            if (GlobalStates.sidebarRightOpen && !root.active)
                Ryoku.ShellState.requestSurfaceActive("sidebar-left", Wm.focusedOutput);
            else if (!GlobalStates.sidebarRightOpen && root.active)
                root.closeRequested();
        }
    }

    Loader {
        anchors.fill: parent
        active: root.active || Config.options.sidebar.keepRightSidebarLoaded
        focus: root.active
        Keys.onPressed: event => {
            if (event.key === Qt.Key_Escape)
                root.closeRequested();
        }
        sourceComponent: SidebarRightContent {}
    }

    Component.onCompleted: {
        Panels.acquire("sidebar", {
            sidebarEqualizer: Qt.resolvedUrl("../../../end4pc/modules/ii/equalizer/EqualizerPopup.qml")
        });
        Panels.set("sidebarRightOpen", root.active);
    }
    Component.onDestruction: {
        Panels.set("sidebarRightOpen", false);
        Panels.release("sidebar");
    }
}
