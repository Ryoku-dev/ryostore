pragma ComponentBehavior: Bound

import QtQuick
import "../../../bar/feedback/osd"
import "../../../shared"
import "../../../shared/common"
import "../../../shared/common/widgets"
import "../../../shared/services"

// Imi's volume, microphone and brightness pill as the osd part, drawn in
// Ryoku's OSD window from the values Ryoku's OSD feed passes in. It follows
// Imi's OSD style setting (`osd.style`: the value pill, or the Material
// indicator). While Imi's own bar is loaded and no other item's OSD design is
// selected, the bar draws its full OSD itself (Runtime.barDraws), so this one
// stays empty instead of drawing twice.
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

    readonly property bool barDraws: Runtime.barDraws("osd")
    readonly property string placement: "top"
    property real reveal: root.shown && !root.barDraws ? 1 : 0
    Behavior on reveal {
        NumberAnimation {
            duration: Appearance.animation.elementMoveFast.duration
            easing.type: Easing.OutCubic
        }
    }

    readonly property real shownValue: root.muted ? 0 : root.value
    // Above 100 % (Ryoku's volume boost) the pill turns to the error colours,
    // as Imi's volume protection does, and its track runs to the boost ceiling.
    readonly property real ceiling: root.kind === "volume" ? Math.max(1, root.maxValue) : 1
    readonly property string symbol: {
        if (root.kind === "brightness") {
            if (root.shownValue <= 0.33) return "brightness_low";
            if (root.shownValue <= 0.66) return "brightness_medium";
            return "brightness_high";
        }
        if (root.kind === "mic")
            return root.muted ? "mic_off" : "mic";
        if (root.muted) return "volume_off";
        if (root.shownValue <= 0.33) return "volume_mute";
        if (root.shownValue <= 0.66) return "volume_down";
        return "volume_up";
    }
    readonly property string name: root.label !== "" ? root.label
        : root.kind === "brightness" ? Translation.tr("Brightness")
        : root.kind === "mic" ? Translation.tr("Microphone")
        : Translation.tr("Volume")
    readonly property var shape: root.kind === "brightness" ? MaterialShape.Shape.Burst : MaterialShape.Shape.Cookie7Sided

    Component.onCompleted: Runtime.componentUsers++
    Component.onDestruction: Qt.callLater(() => Runtime.componentUsers--)

    visible: !root.barDraws
    opacity: root.reveal
    implicitWidth: root.barDraws || !indicator.item ? 0 : indicator.item.implicitWidth
    implicitHeight: root.barDraws || !indicator.item ? 0 : indicator.item.implicitHeight

    Loader {
        id: indicator
        anchors.fill: parent
        active: !root.barDraws
        sourceComponent: Config.options.osd.style === "material" ? materialIndicator : valueIndicator
    }

    Component {
        id: valueIndicator
        OsdValueIndicator {
            value: root.shownValue
            icon: root.symbol
            name: root.name
            shape: root.shape
            rotateIcon: root.kind === "brightness"
            scaleIcon: root.kind === "brightness"
            maxLimit: 1.0
            to: root.ceiling
        }
    }

    Component {
        id: materialIndicator
        OsdMaterialValueIndicator {
            value: root.shownValue
            icon: root.symbol
            shape: root.shape
            maxLimit: 1.0
            to: root.ceiling
        }
    }
}
