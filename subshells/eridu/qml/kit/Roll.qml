import QtQuick

// A mouse wheel or a touchpad, one step per notch. On Wayland Qt calls every wheel a touchpad,
// which a plain WheelHandler does not take; touchpads also send many small moves that add up to a step.
WheelHandler {
    property real sum: 0
    signal rolled(int by)          // 1 is down or right
    acceptedDevices: PointerDevice.AllDevices
    onWheel: e => {
        const d = Math.abs(e.angleDelta.x) > Math.abs(e.angleDelta.y) ? e.angleDelta.x : e.angleDelta.y;
        sum = sum * d < 0 ? d : sum + d;
        const n = Math.trunc(sum / 120);
        if (n) { sum -= n * 120; rolled(-n) }
    }
}
