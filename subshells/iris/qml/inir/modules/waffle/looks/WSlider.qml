pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import inir.modules.waffle.looks

Slider {
    id: root

    property real trackWidth: Lattice.s(5)
    property string tooltipContent: String(Math.round(value * 100))
    property bool scrollable: false
    property bool _userInteracting: false
    property real thumbSize: Lattice.s(22)
    readonly property real trackInset: root.thumbSize / 2

    implicitHeight: Lattice.s(32)
    implicitWidth: Lattice.s(160)
    padding: 0
    stepSize: 0.02
    wheelEnabled: false
    onPressedChanged: {
        root._userInteracting = true
        if (!root.pressed) settle.restart()
        else settle.stop()
    }
    Timer {
        id: settle
        interval: 220
        onTriggered: root._userInteracting = false
    }
    WheelHandler {
        enabled: root.scrollable && root.enabled
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        onWheel: event => {
            const delta = event.angleDelta.y || event.angleDelta.x
            if (!delta) return
            root._userInteracting = true
            settle.restart()
            const step = root.stepSize > 0 ? root.stepSize : (root.to - root.from) / 50
            root.value = Math.max(root.from, Math.min(root.to, root.value + (delta > 0 ? step : -step)))
            root.moved()
            event.accepted = true
        }
    }

    background: Item {
        anchors.fill: parent
        Rectangle {
            x: root.trackInset
            width: Math.max(0, parent.width - root.trackInset * 2)
            anchors.verticalCenter: parent.verticalCenter
            height: root.trackWidth
            radius: height / 2
            color: Lattice.track
            LFill {
                anchors.left: parent.left
                width: parent.width * root.visualPosition
                height: parent.height
                tone: root.enabled ? Lattice.accent : Lattice.textDisabled
            }
        }
    }

    handle: Rectangle {
        x: Math.round(root.leftPadding + root.visualPosition * Math.max(0, root.availableWidth - width))
        y: Math.round((root.height - height) / 2)
        implicitWidth: root.thumbSize
        implicitHeight: root.thumbSize
        radius: width / 2
        color: Lattice.dark ? Lattice.neutral(0.29, 1) : Lattice.neutral(0.99, 1)
        border.width: 1
        border.color: Lattice.strokeSurface

        Rectangle {
            anchors.centerIn: parent
            width: Lattice.s(root.pressed ? 10 : root.hovered ? 15 : 12)
            height: width
            radius: width / 2
            color: root.enabled ? Lattice.accent : Lattice.textDisabled
            Behavior on width { NumberAnimation { duration: Lattice.quick } }
        }

        WToolTip {
            extraVisibleCondition: root.pressed
            text: root.tooltipContent
        }
    }

    WFocusVisual { shown: root.visualFocus; radius: Lattice.radiusControl }
}
