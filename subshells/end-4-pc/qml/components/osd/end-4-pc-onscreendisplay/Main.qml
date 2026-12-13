import QtQuick
import "../../../end4pc/modules/common"
import "../../../end4pc/modules/ii/onScreenDisplay"

// end-4-PC's value OSD (the rounded pill with icon, slider and number) drawn in
// Ryoku's OSD window from the values Ryoku's OSD feed passes in. Upstream shows
// it under the bar, so it sits on the bar's edge.
Item {
    id: root
    property string kind: ""
    property var screen: null
    property real us: 1
    property bool shown: false
    property real value: 0
    property real maxValue: 1
    property bool muted: false
    property string icon: ""
    property url iconSource: ""
    property string label: ""

    readonly property string placement: Config.options.bar.bottom ? "bottom" : "top"
    property real reveal: root.shown ? 1 : 0
    Behavior on reveal {
        animation: Appearance.animation.elementMoveFast.numberAnimation.createObject(this)
    }

    readonly property string symbol: {
        switch (root.kind) {
        case "volume": return root.muted ? "volume_off" : "volume_up";
        case "mic": return root.muted ? "mic_off" : "mic";
        case "brightness": return "light_mode";
        default: return "tune";
        }
    }

    implicitWidth: indicator.implicitWidth
    implicitHeight: indicator.implicitHeight
    opacity: root.reveal

    OsdValueIndicator {
        id: indicator
        anchors.centerIn: parent
        value: root.maxValue > 0 ? Math.max(0, Math.min(1, root.value / root.maxValue)) : 0
        icon: root.symbol
        name: root.label
    }
}
