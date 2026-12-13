import QtQuick
import Quickshell
import "../../../ryoku"
import "../../../modules/common"
import "../../../modules/ii/onScreenDisplay"
import "../../../services"

// ii's value OSD on Ryoku's feed: the same indicator upstream's volume and
// brightness OSD draws, at the top of the screen, sliding in as upstream's does.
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

    readonly property string placement: "top"

    readonly property string symbol: {
        if (root.kind === "volume")
            return root.muted || root.value <= 0 ? "volume_off" : "volume_up";
        if (root.kind === "mic")
            return root.muted ? "mic_off" : "mic";
        if (root.kind === "brightness")
            return "light_mode";
        return root.icon || "tune";
    }

    // ii's singletons build on an event-loop turn of their own (see PanelClaim);
    // the face, which reads them, loads once they have.
    readonly property bool ready: PanelHost.booted
    Component.onCompleted: {
        if (!root.ready)
            Qt.callLater(() => PanelHost.boot());
    }

    implicitWidth: face.item ? face.item.implicitWidth : 0
    implicitHeight: face.item ? face.item.implicitHeight : 0

    Loader {
        id: face
        anchors.horizontalCenter: parent.horizontalCenter
        active: root.ready
        sourceComponent: Item {
            id: body
            implicitWidth: indicator.implicitWidth
            implicitHeight: indicator.implicitHeight

            property real reveal: root.shown ? 1 : 0
            Behavior on reveal {
                animation: Appearance.animation.elementMoveFast.numberAnimation.createObject(this)
            }
            readonly property string title: root.label !== "" ? root.label
                : root.kind === "volume" ? Translation.tr("Volume")
                : root.kind === "mic" ? Translation.tr("Microphone")
                : root.kind === "brightness" ? Translation.tr("Brightness")
                : ""

            OsdValueIndicator {
                id: indicator
                y: -(1 - body.reveal) * (implicitHeight + 12)
                opacity: body.reveal
                value: root.maxValue > 0 ? Math.max(0, root.value / root.maxValue) : 0
                maxLimit: Math.max(1, root.maxValue > 0 ? root.value / root.maxValue : 1)
                icon: root.symbol
                name: body.title
            }
        }
    }
}
