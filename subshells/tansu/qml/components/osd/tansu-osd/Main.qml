import QtQuick
import "../../../services"
import "../../../modules/common/widgets"
import "../../../modules/tansu/onScreenDisplay"

// Tansu's volume / mic / brightness flash (upstream OSDIndicator) as a Ryoku
// OSD design. Ryoku's OSD feed decides when and where it shows; this draws the
// plate and plays upstream's reveal (OSDPopup.qml's 160 ms in, 220 ms out),
// on the edge the Tansu bar sits on.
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

    readonly property string placement: {
        const edge = BarPositionService.position
        return edge === "bottom" || edge === "left" || edge === "right" ? edge : "top"
    }
    property real reveal: 0

    readonly property real uiScale: root.us * ShellScale.forScreen(root.screen)

    implicitWidth: Math.ceil(indicator.width * root.uiScale)
    implicitHeight: Math.ceil(indicator.height * root.uiScale)

    onShownChanged: {
        showAnim.stop()
        hideAnim.stop()
        if (root.shown)
            showAnim.restart()
        else
            hideAnim.restart()
    }
    Component.onCompleted: if (root.shown) showAnim.restart()

    NumberAnimation {
        id: showAnim
        target: root
        property: "reveal"
        to: 1
        duration: 160
        easing.type: Easing.OutCubic
    }

    NumberAnimation {
        id: hideAnim
        target: root
        property: "reveal"
        to: 0
        duration: 220
        easing.type: Easing.InCubic
    }

    ScaleHost {
        anchors.fill: parent
        factor: root.uiScale

        OSDIndicator {
            id: indicator
            kind: root.kind === "mic" || root.kind === "brightness" ? root.kind : "volume"
            value: root.maxValue > 0 ? root.value * 100 / root.maxValue : root.value * 100
            muted: root.muted

            opacity: root.reveal
            scale: 0.88 + 0.12 * root.reveal
            transformOrigin: root.placement === "top" ? Item.Top
                : (root.placement === "bottom" ? Item.Bottom
                : (root.placement === "left" ? Item.Left : Item.Right))
        }
    }
}
