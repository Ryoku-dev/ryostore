import QtQuick

// Turns what a wheel or a touchpad says into whole notches: a wheel's click is
// one, a touchpad adds up to it. Two fingers moved sideways are none.
QtObject {
    property real gathered: 0

    // How many notches this one completes, up above zero.
    function take(wheel) {
        const d = wheel.angleDelta.y;
        // Turned the other way, what was gathered is worth nothing.
        if (d * gathered < 0)
            gathered = 0;
        gathered += d;
        const n = Math.trunc(gathered / 120);
        gathered -= n * 120;
        return n;
    }
}
