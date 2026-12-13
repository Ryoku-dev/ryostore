pragma ComponentBehavior: Bound

import QtQuick
import "../../../modules/theme"
import "../../../modules/components"
import "../../../modules/globals"
import "../../../modules/services"
import "../../../modules/widgets/dashboard/widgets"
import "../../../config"

// 0xta's dashboard widgets tab (media player, quick controls, calendar,
// notification history and the brightness, volume and microphone dials) as
// Ryoku's control menu. In the whole 0xta desktop, with this part selected,
// the route opens upstream's dashboard in the island instead and hands Ryoku's
// panel straight back. Elsewhere the tab sits on the island's dashboard plate,
// at the size the dashboard gives it.
Item {
    id: root
    property var screen: null
    property real us: 1
    property bool active: false
    property real availableWidth: 0
    property real availableHeight: 0
    signal closeRequested()

    readonly property string screenName: root.screen?.name ?? (AxctlService.focusedMonitor?.name ?? "")
    readonly property bool inline: Visibilities.opensInline("dashboard", root.screenName)

    // The island drops from the top edge unless the notch sits at the bottom.
    readonly property string placement: (Config.notchPosition ?? "top") === "bottom" ? "center" : "top-center"

    // Upstream's dashboard: 600 wide with the 48 px tab rail and its gaps taken
    // off, 430 tall, inside the island's 16 px padding.
    readonly property int tabWidth: 598
    readonly property int tabHeight: 430
    implicitWidth: root.inline ? 1 : Math.min(root.availableWidth, root.tabWidth + 32)
    implicitHeight: root.inline ? 1 : Math.min(root.availableHeight, root.tabHeight + 32)

    // The tab stays built while Ryoku's panel fades out, then unloads.
    property bool lingering: false
    Timer {
        id: linger
        interval: Math.max(250, Config.animDuration)
        onTriggered: root.lingering = false
    }

    // One island toggle per opening of Ryoku's panel.
    property bool routed: false

    function route(): void {
        if (!root.active || !root.inline || root.routed)
            return;
        root.routed = true;
        if (Visibilities.moduleShown("dashboard", root.screenName)) {
            Visibilities.closeModule("dashboard");
        } else {
            GlobalStates.dashboardCurrentTab = 0;
            Visibilities.openModule("dashboard", root.screenName);
        }
        Qt.callLater(() => root.closeRequested());
    }

    onActiveChanged: {
        if (root.active) {
            linger.stop();
            root.lingering = false;
            root.route();
        } else {
            root.routed = false;
            root.lingering = true;
            linger.restart();
        }
    }
    Component.onCompleted: root.route()

    StyledRect {
        id: plate
        variant: "bg"
        anchors.fill: parent
        visible: !root.inline
        radius: Styling.radius(20)

        layer.enabled: content.active
        layer.effect: Shadow {}

        Loader {
            id: content
            anchors.fill: parent
            anchors.margins: 16
            active: !root.inline && (root.active || root.lingering)
            sourceComponent: WidgetsTab {}
        }
    }
}
