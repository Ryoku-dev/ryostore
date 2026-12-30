// Ryoku adapter for minflair's PanelFocusGrab: the shared focus grab where the
// compositor has one, and upstream's "lost focus" watch where it does not.
import QtQuick
import QtQuick.Window
import shell.barkit as Kit

Item {
    id: root

    required property var panel
    required property bool needsFocus
    readonly property bool tracking: !grab.available && needsFocus && panel.visible
    readonly property bool panelActive: !!panel.contentItem.Window.window?.active
    property bool receivedFocus: false

    signal cleared()

    onTrackingChanged: {
        receivedFocus = tracking && panelActive;
        lostFocus.stop();
    }
    onPanelActiveChanged: {
        if (!tracking)
            return;
        if (panelActive) {
            receivedFocus = true;
            lostFocus.stop();
        } else if (receivedFocus) {
            lostFocus.restart();
        }
    }

    Kit.FocusGrab {
        id: grab

        active: root.panel.focusable
        windows: [root.panel]
        onCleared: root.cleared()
    }

    Timer {
        id: lostFocus

        interval: 120
        onTriggered: {
            if (root.tracking && !root.panelActive)
                root.cleared();
        }
    }
}
