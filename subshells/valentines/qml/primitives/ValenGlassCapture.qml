/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick

Item {
    id: glassCap

    property bool glassOn: true
    property alias want: cap.want
    property bool wantLive: false
    property alias graceMs: cap.graceMs
    property int settleMs: 45
    property color placeholder: "#121216"

    readonly property bool settling: settleT.running
    readonly property bool armed: cap.armed && !settling
    readonly property bool hasContent: cap.hasContent === true

    function snap() { if (!settling) cap.snap(); }
    function heal() { cap.heal(); }
    function kick() { if (!settling) cap.kick(); }

    property real lastW: 0
    property real lastH: 0
    property bool keepValid: false
    property real fadeIn: 0.02
    readonly property bool fading: fadeIn < 0.999

    function sizeMoved() {
        var first = lastW <= 0 || lastH <= 0;
        var changed = Math.abs(width - lastW) >= 1 || Math.abs(height - lastH) >= 1;
        if (width > 0 && height > 0) {
            lastW = width;
            lastH = height;
        }
        if (!first && changed && cap.want !== null) {
            if (!settleT.running && cap.hasContent === true && !fading) {
                keep.scheduleUpdate();
            }
            settleT.restart();
        }
    }

    function updKeep() {
        if (cap.hasContent === true && !fading) {
            keepValid = true;
            keep.scheduleUpdate();
        }
    }

    function beginFade() {
        fadeAnim.stop();
        fadeIn = 0.02;
        fadeAnim.start();
    }

    onWidthChanged: sizeMoved()
    onHeightChanged: sizeMoved()
    onFadingChanged: updKeep()

    Timer {
        id: settleT
        interval: glassCap.settleMs
        onTriggered: {
            cap.heal();
            if (cap.hasContent !== true) cap.kick();
            else glassCap.beginFade();
        }
    }

    NumberAnimation {
        id: fadeAnim
        target: glassCap
        property: "fadeIn"
        from: 0.02
        to: 1.0
        duration: 100
        easing.type: Easing.OutCubic
    }

    Timer {
        id: lostT
        interval: 50
        onTriggered: {
            fadeAnim.stop();
            glassCap.fadeIn = 0.02;
        }
    }

    Connections {
        target: cap
        function onHasContentChanged() {
            glassCap.updKeep();
            if (cap.hasContent === true) {
                lostT.stop();
                if (glassCap.fadeIn < 0.999 && !fadeAnim.running) fadeAnim.start();
            } else {
                lostT.restart();
            }
        }
    }

    Timer {
        id: keepT
        interval: 1000
        repeat: true
        triggeredOnStart: true
        running: glassCap.glassOn && cap.hasContent === true && !glassCap.fading && cap.want !== null && glassCap.visible
        onTriggered: keep.scheduleUpdate()
    }

    Rectangle {
        anchors.fill: parent
        z: -2
        color: glassCap.placeholder
        visible: !glassCap.keepValid && !(cap.hasContent === true && !glassCap.fading)
    }

    ValenSafeCapture {
        id: cap
        anchors.fill: parent
        wantLive: glassCap.wantLive && !glassCap.settling
        hold: glassCap.settling
        opacity: glassCap.fadeIn
    }

    ShaderEffectSource {
        id: keep
        anchors.fill: parent
        z: -1
        sourceItem: cap
        hideSource: false
        live: false
        opacity: (cap.hasContent === true && !glassCap.fading) ? 0.001 : 1.0
        recursive: false
    }
}
