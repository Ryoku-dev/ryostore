// Nomarchy is based on Omarchy by 37signals LLC and Omarchy contributors, MIT.
// Ryoku adapter: Omarchy's OSD plugin (plugins/osd) as Ryoku's osd component.
// Ryoku makes one of these per output and kind and hands it the OSD feed.
// Omarchy's OSD is one overlay that follows the focused output, so each
// instance only forwards its reading in the payload omarchy-osd builds;
// Runtime keeps the overlay while the complete subshell's Host does not show
// its own.
import QtQuick
import Quickshell
import nomarchy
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

    // Omarchy's overlay places and reveals itself; Ryoku's host stays a point.
    readonly property string placement: "bottom"
    readonly property real reveal: 0
    implicitWidth: 1
    implicitHeight: 1

    // Every output gets the same trigger; the first one speaks for all of them.
    readonly property bool primary: (root.screen?.name ?? "") !== ""
        && root.screen.name === (Ryoku.Screens.uniqueByName(Quickshell.screens)[0]?.name ?? "")

    function iconName() {
        if (root.kind === "mic") return root.muted ? "microphone-muted" : "microphone";
        if (root.kind === "brightness") return "brightness";
        // Volume picks its glyph from the level, as omarchy-osd leaves it.
        return root.muted ? "volume-muted" : "";
    }

    function forward() {
        if (!root.shown || !root.primary || !Runtime.osd) return;
        const percent = Math.round(100 * root.value / Math.max(root.maxValue, 0.0001));
        Runtime.osd.open(JSON.stringify({
            icon: root.iconName(),
            message: "",
            value: String(percent),
            max: "100",
            progressText: percent + "%",
            duration: "1200"
        }));
    }

    onShownChanged: root.forward()
    onValueChanged: root.forward()
    onMutedChanged: root.forward()

    Component.onCompleted: Runtime.acquire("osd")
    Component.onDestruction: Runtime.release("osd")
}
