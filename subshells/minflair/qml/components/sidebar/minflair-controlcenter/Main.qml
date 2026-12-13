import QtQuick
import QtQuick.Layouts
import "../../../Core"
import "../../../Core/Services"
import "../../../Modules/ControlCenter"

// Ryoku control menu (Super+Escape) as minflair's control center: quick
// settings tiles, sliders and the performance card. With the minflair bar on
// screen the route opens the bar's own control center, as upstream does, and
// hands Ryoku's panel straight back. With another bar the content sits on a
// minflair plate inside Ryoku's panel, at the size it asks for; it is built
// only while the panel shows.
Item {
    id: root

    property var screen: null
    property real us: 1
    property bool active: false
    property real availableWidth: 0
    property real availableHeight: 0
    // ControlCenterContent follows its widget's isOpen and resets on fullyClosed.
    readonly property bool isOpen: root.active
    // The same rule as WidgetLoader: the minflair bar draws the control center itself.
    readonly property bool inBar: SettingsService.barPresent && AppState.isBarOverlayWidget("controlCenter")
        && (DisplayProfileService.gameModeActive || SettingsService.barIslandMode || SettingsService.barConvexMode)
    readonly property string placement: "top-right"
    readonly property int padding: Constants.sizeLg
    property bool lingering: false
    // One bar toggle per opening of Ryoku's panel.
    property bool routed: false

    signal closeRequested()
    signal fullyClosed()

    function route() {
        if (!root.active || !root.inBar || root.routed)
            return ;

        root.routed = true;
        if (AppState.isWidgetOpen("controlCenter"))
            AppState.closeWidget("controlCenter");
        else
            AppState.openWidget("controlCenter");
        Qt.callLater(() => root.closeRequested());
    }

    implicitWidth: root.inBar || !plate.item ? 1 : Math.min(root.availableWidth, plate.item.implicitWidth)
    implicitHeight: root.inBar || !plate.item ? 1 : Math.min(root.availableHeight, plate.item.implicitHeight)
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

    // The content stays built while Ryoku's panel fades out, then unloads.
    Timer {
        id: linger

        interval: Math.max(250, Constants.animNormal)
        onTriggered: {
            root.lingering = false;
            root.fullyClosed();
        }
    }

    Loader {
        id: plate

        anchors.fill: parent
        active: !root.inBar && (root.active || root.lingering)

        sourceComponent: Rectangle {
            implicitWidth: content.implicitWidth + root.padding * 2
            implicitHeight: content.implicitHeight + root.padding * 2
            color: Theme.bg
            radius: Constants.sizeLg * 2

            NotificationService {
                id: notifications
            }

            ControlCenterContent {
                id: content

                anchors.fill: parent
                anchors.margins: root.padding
                widget: root
                notificationService: notifications
            }

        }

    }

}
