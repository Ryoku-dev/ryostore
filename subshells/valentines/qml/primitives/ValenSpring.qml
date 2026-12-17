/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import "../theme"

Item {
    id: root
    visible: false
    width: 0
    height: 0

    property real target: 0
    property real value: 0
    property real velocity: 0
    property real stiffness: Motion.springLiquid.stiffness
    property real dampingRatio: Motion.springLiquid.dampingRatio
    property real epsilon: 0.0008
    property bool active: true
    readonly property bool running: _anim.running

    function snapTo(v) {
        _anim.running = false;
        value = v;
        velocity = 0;
    }

    function impulse(fromVal, toVal, initialVel) {
        value = fromVal;
        target = toVal;
        velocity = initialVel !== undefined ? initialVel : 0;
        if (Motion.reducedMotion || !active) {
            value = target;
            velocity = 0;
            return;
        }
        _anim.running = true;
    }

    onTargetChanged: {
        if (Motion.reducedMotion || !active) {
            _anim.running = false;
            value = target;
            velocity = 0;
            return;
        }
        if (Math.abs(target - value) >= epsilon || Math.abs(velocity) >= epsilon) {
            _anim.running = true;
        }
    }

    FrameAnimation {
        id: _anim
        running: false
        onTriggered: {
            if (Motion.reducedMotion || !root.active) {
                root.value = root.target;
                root.velocity = 0;
                running = false;
                return;
            }
            var res = Motion.stepSpring(
                root.value, root.target, root.velocity,
                root.stiffness, root.dampingRatio, frameTime, root.epsilon
            );
            root.value = res.value;
            root.velocity = res.velocity;
            if (res.settled) running = false;
        }
    }
}
