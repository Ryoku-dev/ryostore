// Python is based on Serpantinum by ilyamiro, AGPL-3.0-or-later.
// Ryoku adapter: Serpantinum's OSD (popouts/Osd.qml) as Ryoku's osd component.
// Ryoku makes one of these per output and kind and hands it the OSD feed.
// Serpantinum's OSD is one window that follows its OsdController, so each
// instance only feeds the controller; Runtime keeps the window while the bar is
// down, and the bar's Popouts keeps it while the bar is up.
import QtQuick
import Quickshell
import shell.services as Ryoku
import "../../.."

Item {
    id: root

    property string kind: "volume"
    property var screen: null
    property real us: 1
    property bool shown: false
    property real value: 0
    property real maxValue: 1
    property bool muted: false
    property string icon: ""
    property url iconSource: ""
    property string label: ""

    // Serpantinum's window places and reveals itself; Ryoku's host stays a point.
    readonly property string placement: "bottom"
    readonly property real reveal: 0
    implicitWidth: 1
    implicitHeight: 1

    // Every output gets the same trigger; the first one speaks for all of them.
    readonly property bool primary: (root.screen?.name ?? "") !== ""
        && root.screen.name === (Ryoku.Screens.uniqueByName(Quickshell.screens)[0]?.name ?? "")

    function focusedScreen() {
        return Compositor.focusedScreen() || undefined;
    }

    onShownChanged: {
        if (!root.shown || !root.primary) return;
        if (root.kind === "brightness")
            OsdController.show("brightness", Math.round(100 * root.value / Math.max(root.maxValue, 0.0001)), root.focusedScreen());
        else if (root.kind === "volume" || root.kind === "mic")
            OsdController.show(root.kind, undefined, root.focusedScreen());
    }

    Component.onCompleted: Runtime.acquire("osd")
    Component.onDestruction: Qt.callLater(function() { Runtime.release("osd"); })
}
