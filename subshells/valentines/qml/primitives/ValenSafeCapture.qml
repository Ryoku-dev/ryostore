/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import Quickshell
import Quickshell.Wayland
import "CaptureGate.js" as Gate

ScreencopyView {
    id: sc

    property var want: null
    property bool wantLive: false
    property int graceMs: 240
    property bool hold: false

    property var held: null
    property bool dead: false
    property bool reviving: false
    property bool pulse: false
    readonly property bool armed: want !== null && held !== null && !dead && !reviving && hasContent === true

    captureSource: held
    live: (wantLive || pulse) && !reviving && !dead && want !== null && held !== null

    function snap() {
        if (!armed) return;
        pulse = true;
        pulse = false;
    }

    property int tries: 0
    readonly property int maxTries: 3
    property bool hadContent: false
    property real lastRebuild: 0
    property real heldAt: 0
    property bool ended: false
    property int missTicks: 0

    function recover(fast) {
        if (want === null || held === null || reviving || dead || hold) return;
        if (++tries > maxTries) {
            dead = true;
            wakeTimer.restart();
            return;
        }
        Gate.noteFail();
        reviving = true;
        lastRebuild = Date.now();
        reviveA.interval = (fast && ended) ? 60 : 150;
        reviveA.restart();
    }

    function kick() {
        if (held === null || want === null || reviving || dead) return;
        if (hasContent === true) return;
        if (Date.now() - lastRebuild < 350) return;
        if (!ended && Date.now() - heldAt < 500) return;
        recover(true);
    }

    function heal() {
        if (held === null) return;
        dead = false;
        tries = 0;
        missTicks = 0;
        if (hasContent === false && !reviving) missTicks = 2;
    }

    function lostPicture() {
        if (!hadContent) return;
        hadContent = false;
        ended = true;
        Gate.noteFail();
        if (held !== null && want !== null) recover(true);
    }

    function attach() {
        if (want === null) return;
        var d = Gate.slotDelay();
        if (d <= 0) {
            held = want;
            return;
        }
        attachTimer.interval = d;
        attachTimer.restart();
    }

    onHasContentChanged: {
        if (hasContent === true) {
            hadContent = true;
            ended = false;
            tries = 0;
            missTicks = 0;
            dead = false;
        } else {
            lostPicture();
        }
    }

    onImplicitWidthChanged: {
        if (implicitWidth <= 0 && hadContent) lostPicture();
    }

    onHeldChanged: {
        hadContent = false;
        ended = false;
        missTicks = 0;
        heldAt = Date.now();
    }

    onWidthChanged: heal()
    onHeightChanged: heal()

    onWantChanged: {
        tries = 0;
        missTicks = 0;
        dead = false;
        if (want !== null) {
            releaseTimer.stop();
            if (held !== want) attach();
            else attachTimer.stop();
        } else {
            attachTimer.stop();
            if (held !== null) releaseTimer.restart();
        }
    }

    Component.onCompleted: {
        if (want !== null) attach();
    }

    Timer {
        id: attachTimer
        onTriggered: { if (sc.want !== null) sc.held = sc.want; }
    }

    Timer {
        id: releaseTimer
        interval: sc.graceMs
        onTriggered: { if (sc.want === null) sc.held = null; }
    }

    Timer {
        id: reviveA
        onTriggered: {
            if (sc.want !== null) sc.held = null;
            reviveB.interval = Math.min(2000, 150 * Math.pow(2, Math.max(0, sc.tries - 1)));
            reviveB.restart();
        }
    }

    Timer {
        id: reviveB
        onTriggered: {
            sc.reviving = false;
            if (sc.want !== null) sc.attach();
        }
    }

    Timer {
        id: wakeTimer
        interval: 20000
        onTriggered: {
            if (sc.dead && sc.want !== null) {
                sc.dead = false;
                sc.tries = sc.maxTries - 1;
                if (sc.held !== null && sc.hasContent === false) sc.recover(false);
            }
        }
    }

    Timer {
        interval: 250
        repeat: true
        running: sc.want !== null && sc.held !== null && !sc.dead && !sc.reviving && !sc.hold && sc.hasContent === false
        onTriggered: {
            if (++sc.missTicks >= 2) {
                sc.missTicks = 0;
                sc.recover(false);
            }
        }
        onRunningChanged: if (!running) sc.missTicks = 0
    }
}
