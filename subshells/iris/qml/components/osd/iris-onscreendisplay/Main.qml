// Shima is based on iNiR by snowarch and iNiR contributors, GPL-3.0-only.
// Ryoku adapter: iNiR's iRiS on-screen display (modules/iris/onScreenDisplay)
// as Ryoku's osd component. Ryoku makes one of these per output and kind and
// hands it the OSD feed; the iRiS OSD is one surface, so the first output's
// instance raises it through GlobalStates, the request the iRiS OSD answers
// (the volume, brightness and mic changes Ryoku's daemon reports, including
// the ones made through Ryoku rather than iNiR's own services). RyokuRuntime
// hosts the surface. While Shima's bar or complete subshell runs, its panel set
// (or the Island) shows the OSD instead.
import QtQuick
import Quickshell
import inir
import shell.services as Ryoku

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

    // The iRiS surface places and reveals itself; Ryoku's host stays a point.
    readonly property string placement: "bottom"
    readonly property real reveal: 0
    implicitWidth: 1
    implicitHeight: 1

    // Every output gets the same trigger; the first one speaks for all of them.
    readonly property bool primary: (root.screen?.name ?? "") !== ""
        && root.screen.name === (Ryoku.Screens.uniqueByName(Quickshell.screens)[0]?.name ?? "")

    onShownChanged: {
        if (!root.shown || !root.primary) return;
        // A request already up does not change, so it is dropped and raised again.
        if (root.kind === "brightness") {
            GlobalStates.osdBrightnessOpen = false;
            GlobalStates.osdBrightnessOpen = true;
        } else if (root.kind === "mic") {
            GlobalStates.osdMicOpen = false;
            GlobalStates.osdMicOpen = true;
        } else if (root.kind === "volume") {
            GlobalStates.osdVolumeOpen = false;
            GlobalStates.osdVolumeOpen = true;
        }
    }

    Component.onCompleted: RyokuRuntime.acquire("osd")
    Component.onDestruction: RyokuRuntime.release("osd")
}
