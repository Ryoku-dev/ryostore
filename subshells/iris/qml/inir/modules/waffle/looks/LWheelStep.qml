import QtQuick

WheelHandler {
    id: root

    signal step(int by)
    property real gathered: 0
    property bool spent: false
    readonly property Timer quiet: Timer {
        interval: 180
        onTriggered: {
            root.gathered = 0
            root.spent = false
        }
    }

    acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
    onWheel: event => {
        const pad = event.pixelDelta.y !== 0 || event.device?.type === PointerDevice.TouchPad
        if (pad) root.quiet.restart()
        if (root.spent) return
        root.gathered += event.angleDelta.y
        if (Math.abs(root.gathered) < 120) return
        const by = root.gathered > 0 ? -1 : 1
        root.gathered = 0
        root.spent = pad
        root.step(by)
    }
}
