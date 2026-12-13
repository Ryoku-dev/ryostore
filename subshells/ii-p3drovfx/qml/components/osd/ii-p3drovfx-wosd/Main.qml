import QtQuick
import Quickshell
import "../../../ryoku"
import "../../../modules/common"
import "../../../modules/waffle/onScreenDisplay"

// Waffle's volume and brightness flyout on Ryoku's feed: upstream's OSDValue (the
// rotating cookie icon, the Fluent progress bar and the number) at the taskbar's
// edge, sliding in and out as upstream's does. Ryoku decides when it shows and
// for how long, so upstream's own auto-close timer stays off.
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

    readonly property bool ready: PanelHost.booted
    readonly property string placement: root.ready && Config.options.waffles.bar.bottom ? "bottom" : "top"
    readonly property real reveal: root.shown ? 1 : 0

    readonly property string symbol: {
        if (root.kind === "volume") {
            if (root.muted)
                return "volume_off";
            const v = root.maxValue > 0 ? root.value / root.maxValue : 0;
            return v <= 0.33 ? "volume_mute" : v <= 0.66 ? "volume_down" : "volume_up";
        }
        if (root.kind === "mic")
            return root.muted ? "mic_off" : "mic";
        if (root.kind === "brightness")
            return "light_mode";
        return root.icon || "tune";
    }

    Component.onCompleted: {
        if (!root.ready)
            Qt.callLater(() => PanelHost.boot());
    }

    implicitWidth: face.item ? face.item.implicitWidth : 0
    implicitHeight: face.item ? face.item.implicitHeight : 0

    // Built when shown, closed with upstream's slide when hidden, unloaded once closed
    property bool open: false
    onShownChanged: {
        if (root.shown)
            root.open = true;
        else if (face.item)
            face.item.close();
    }

    Loader {
        id: face
        anchors.horizontalCenter: parent.horizontalCenter
        active: root.ready && root.open
        sourceComponent: OSDValue {
            iconName: ""
            materialSymbol: root.symbol
            value: root.maxValue > 0 ? Math.max(0, root.value / root.maxValue) : 0
            timer: Timer {
                running: false
            }
            onClosed: {
                if (!root.shown)
                    root.open = false;
            }
        }
    }
}
