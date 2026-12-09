import QtQuick

// Drives how a piece comes and goes: `reveal` runs to 1 while `on`, back to 0
// otherwise, and the facet style's light bar crosses once on the way in. Zero
// durations (reduced motion) jump straight to the end.
Item {
    id: entrance

    required property var look
    property bool on: false
    property int inMs: 0
    property int outMs: 0

    property real reveal: 0
    property real sweep: 1
    property bool ready: false

    function run() {
        move.stop();
        light.stop();
        entrance.sweep = 1;
        const to = entrance.on ? 1 : 0;
        const ms = entrance.on ? entrance.inMs : entrance.outMs;
        if (ms <= 0) {
            entrance.reveal = to;
            return;
        }
        move.from = entrance.reveal;
        move.to = to;
        move.duration = ms;
        move.easing.type = entrance.on ? entrance.look.appearCurve : Easing.InCubic;
        move.start();
        if (entrance.on && entrance.look.facet && entrance.look.sweepMs > 0)
            light.start();
    }
    // Come in again from nothing, if it is meant to be there.
    function replay() {
        if (!entrance.on)
            return;
        entrance.reveal = 0;
        entrance.run();
    }

    onOnChanged: if (entrance.ready) entrance.run()
    Component.onCompleted: {
        entrance.ready = true;
        entrance.run();
    }

    NumberAnimation {
        id: move
        target: entrance
        property: "reveal"
    }
    SequentialAnimation {
        id: light
        PauseAnimation { duration: Math.round(entrance.inMs * 0.6) }
        NumberAnimation {
            target: entrance
            property: "sweep"
            from: 0
            to: 1
            duration: Math.max(1, entrance.look.sweepMs)
            easing.type: Easing.InOutCubic
        }
    }
}
