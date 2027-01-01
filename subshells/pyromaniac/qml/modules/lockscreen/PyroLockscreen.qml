/* SPDX-License-Identifier: GPL-3.0-only */
pragma ComponentBehavior: Bound
import QtQuick
import "../../theme"
import "../../primitives"
import "../../services"

// dithered Ryoku logo that burns upward as you type. no View3D (same Qt 6.12 crash reason as OSD).
Item {
    id: root

    property var lock: null
    property var screen: null
    readonly property bool lockReady: true

    // real password length isn't readable from PAM or /etc/shadow, so 10 chars = full fire  poiuytGHJKL.,
    readonly property int fullBurnChars: 10
    property int typedLen: pwInput.text.length
    property real burnProg: 0
    property real shaderTime: 0
    property real flashAmt: 0
    property real shakeX: 0
    property real shakeY: 0
    property real unlockSurge: 0
    property int _prevLen: 0
    property string timeText: ""
    property string dateText: ""

    readonly property string lockState: root.lock ? String(root.lock.state || "idle") : "idle"
    readonly property string lockMsg: root.lock ? String(root.lock.message || "") : ""
    readonly property string userName: root.lock ? String(root.lock.user || "user") : "user"
    readonly property bool fpAvail: root.lock ? !!root.lock.fingerprintAvailable : false
    readonly property bool busy: root.lockState === "busy"
    readonly property bool failed: root.lockState === "failed"
    readonly property bool unlocked: root.lockState === "ok"

    readonly property real targetBurn: root.unlocked ? 1.0
        : (root.typedLen <= 0 ? 0.0 : Math.min(1.0, 0.14 + (root.typedLen / root.fullBurnChars) * 0.86))

    onTargetBurnChanged: root.burnProg = root.targetBurn
    Behavior on burnProg {
        enabled: !Settings.motionReduced
        NumberAnimation { duration: 190; easing.type: Easing.OutCubic }
    }

    onTypedLenChanged: {
        const cur = root.typedLen;
        const prev = root._prevLen;
        root._prevLen = cur;
        if (Settings.motionReduced) return;
        const frontY = logoWrap.y + logoWrap.height * (1.0 - Math.min(0.95, root.targetBurn));
        const cx = logoWrap.x + logoWrap.width * 0.5;
        if (cur > prev) {
            const count = cur >= root.fullBurnChars ? 18 : (8 + Math.min(8, cur));
            sparks.burstArc(cx + (Math.random() - 0.5) * logoWrap.width * 0.45, frontY, count, -1.1, 1.55);
        } else if (cur < prev && prev > 0) {
            smokePuffs.burst(cx + (Math.random() - 0.5) * logoWrap.width * 0.3, frontY, cur === 0 ? 12 : 4);
        }
    }

    Connections {
        target: root.lock
        ignoreUnknownSignals: true
        function onStateChanged() {
            const st = root.lockState;
            if (st === "failed") {
                failShake.restart();
                flashAnim.restart();
                pwInput.text = "";
                pwInput.forceActiveFocus(Qt.OtherFocusReason);
                if (!Settings.motionReduced) {
                    smokePuffs.burst(logoWrap.x + logoWrap.width * 0.5, logoWrap.y + logoWrap.height * 0.55, 14);
                }
            } else if (st === "ok") {
                unlockAnim.restart();
                if (!Settings.motionReduced) {
                    sparks.burstArc(logoWrap.x + logoWrap.width * 0.5, logoWrap.y + logoWrap.height * 0.45, 36, -1.4, 2.0);
                }
            }
        }
    }

    function submit() {
        if (root.busy || root.unlocked) return;
        const pw = pwInput.text;
        if (pw.length === 0) return;
        if (root.lock && typeof root.lock.authenticate === "function") {
            root.lock.authenticate(pw);
        }
    }

    function updateClock() {
        const now = new Date();
        const hh = String(now.getHours()).padStart(2, "0");
        const mm = String(now.getMinutes()).padStart(2, "0");
        root.timeText = hh + ":" + mm;
        const days = ["SUN", "MON", "TUE", "WED", "THU", "FRI", "SAT"];
        const months = ["JAN", "FEB", "MAR", "APR", "MAY", "JUN", "JUL", "AUG", "SEP", "OCT", "NOV", "DEC"];
        root.dateText = days[now.getDay()] + " " + now.getDate() + " " + months[now.getMonth()];
    }

    Component.onCompleted: {
        updateClock();
        pwInput.forceActiveFocus(Qt.OtherFocusReason);
    }

    onVisibleChanged: {
        if (visible) {
            updateClock();
            Qt.callLater(function() { pwInput.forceActiveFocus(Qt.OtherFocusReason); });
        }
    }

    Timer {
        interval: 1000
        repeat: true
        running: root.visible
        onTriggered: root.updateClock()
    }

    Timer {
        interval: Pyro.pixelFrameMs
        repeat: true
        running: root.visible && (root.burnProg > 0.01 || root.unlocked) && !Settings.motionReduced
        onTriggered: root.shaderTime += Pyro.pixelFrameMs / 1000.0
    }

    SequentialAnimation {
        id: failShake
        ParallelAnimation {
            NumberAnimation { target: root; property: "shakeX"; to: 14; duration: 36 }
            NumberAnimation { target: root; property: "shakeY"; to: -4; duration: 36 }
        }
        ParallelAnimation {
            NumberAnimation { target: root; property: "shakeX"; to: -12; duration: 40 }
            NumberAnimation { target: root; property: "shakeY"; to: 3; duration: 40 }
        }
        ParallelAnimation {
            NumberAnimation { target: root; property: "shakeX"; to: 8; duration: 40 }
            NumberAnimation { target: root; property: "shakeY"; to: -2; duration: 40 }
        }
        ParallelAnimation {
            NumberAnimation { target: root; property: "shakeX"; to: -4; duration: 38 }
            NumberAnimation { target: root; property: "shakeY"; to: 1; duration: 38 }
        }
        ParallelAnimation {
            NumberAnimation { target: root; property: "shakeX"; to: 0; duration: 44 }
            NumberAnimation { target: root; property: "shakeY"; to: 0; duration: 44 }
        }
    }

    SequentialAnimation {
        id: flashAnim
        NumberAnimation { target: root; property: "flashAmt"; to: 0.9; duration: 55 }
        NumberAnimation { target: root; property: "flashAmt"; to: 0.0; duration: 280; easing.type: Easing.OutQuad }
    }

    ParallelAnimation {
        id: unlockAnim
        NumberAnimation { target: root; property: "burnProg"; to: 1.0; duration: 160; easing.type: Easing.OutCubic }
        NumberAnimation { target: root; property: "unlockSurge"; to: 1.0; duration: 220; easing.type: Easing.OutQuad }
        NumberAnimation { target: root; property: "flashAmt"; to: 0.75; duration: 140 }
    }

    // Focus catcher: clicking anywhere on the lockscreen restores password input focus
    MouseArea {
        anchors.fill: parent
        z: 0
        onClicked: pwInput.forceActiveFocus(Qt.OtherFocusReason)
    }

    // ── 1. FULL-SCREEN CHAR MESH BACKDROP (dynamically lit by burning logo!) ──
    CharMesh {
        anchors.fill: parent
        cellSize: 64
        seed: 23.1
        lightAt: Qt.point(
            logoWrap.x + logoWrap.width * 0.5,
            logoWrap.y + logoWrap.height * (0.92 - root.burnProg * 0.52)
        )
        lightReach: 280 + root.burnProg * 540 + root.unlockSurge * 300
        heat: root.unlocked ? 1.35 : (0.10 + root.burnProg * 1.05)
    }

    // ── 2. TOP-LEFT CLOCK & DATE ──────────────────────────────────────
    Column {
        anchors { left: parent.left; top: parent.top; margins: 42 }
        spacing: 4
        z: 5

        Label {
            voice: "mono"
            size: 56
            color: root.burnProg > 0.55 ? Pyro.core : Pyro.bone
            text: root.timeText
        }
        Label {
            voice: "mono"
            size: 13
            color: root.burnProg > 0.55 ? Pyro.flame : Pyro.ash
            text: root.dateText
        }
    }

    // Top-right user badge
    Item {
        anchors { right: parent.right; top: parent.top; margins: 42 }
        width: userLbl.implicitWidth + 24
        height: 30
        z: 5

        Chamfer { x: 3; y: 3; width: parent.width; height: parent.height; cut: 5; fill: Pyro.ink; strokeW: 0 }
        Chamfer { anchors.fill: parent; cut: 5; fill: Pyro.char0; strokeColor: Pyro.ink; strokeW: 2 }
        Label {
            id: userLbl
            anchors.centerIn: parent
            voice: "mono"
            size: 11
            color: Pyro.bone2
            text: root.userName
        }
    }

    // ── 3. HERO DITHERED BURNING RYOKU LOGO ───────────────────────────
    Item {
        id: logoWrap
        readonly property real aspect: 556 / 482
        width: Math.min(360, Math.round(root.width * 0.24))
        height: Math.round(width / aspect)
        anchors {
            horizontalCenter: parent.horizontalCenter
            verticalCenter: parent.verticalCenter
            verticalCenterOffset: -64
        }
        transform: Translate { x: Math.round(root.shakeX); y: Math.round(root.shakeY) }
        z: 4

        // Padded logo source matching logoShader's exact geometry so rising
        // exterior fire tongues have generous headroom with zero stretching.
        Item {
            id: logoPadded
            anchors.fill: logoShader

            Image {
                id: logoImg
                x: 18
                y: 48
                width: logoWrap.width
                height: logoWrap.height
                source: Qt.resolvedUrl("../../assets/ryoku-logo.png")
                fillMode: Image.PreserveAspectFit
                asynchronous: false
                smooth: false
                mipmap: false
                onStatusChanged: if (status === Image.Ready) logoTex.scheduleUpdate()
            }
        }

        ShaderEffectSource {
            id: logoTex
            sourceItem: logoPadded
            hideSource: true
            live: logoImg.status !== Image.Ready
            smooth: false
            mipmap: false
            visible: false
        }

        // Main burning Bayer-dithered logo shader
        ShaderEffect {
            id: logoShader
            anchors.fill: parent
            // Slight generous vertical margin so rising exterior fire tongues never clip
            anchors.topMargin: -48
            anchors.leftMargin: -18
            anchors.rightMargin: -18
            anchors.bottomMargin: -8
            visible: logoImg.status === Image.Ready

            property var src: logoTex
            property real time: root.shaderTime
            property real burn: Math.max(0, Math.min(1, root.burnProg))
            property real pixel: 4.0
            property real flash: root.flashAmt
            property vector2d size: Qt.vector2d(width, height)
            property color ink: Pyro.ink
            property color char1: Pyro.char1
            property color smoke: Pyro.smoke
            property color ash: Pyro.ash
            property color bone2: Pyro.bone2
            property color c0: Pyro.coal
            property color c1: Pyro.blood
            property color c2: Pyro.ember
            property color c3: Pyro.flame
            property color c4: Pyro.core
            property color c5: Pyro.hot
            fragmentShader: Qt.resolvedUrl("../../shaders/logo_burn.frag.qsb")
            blending: true
        }

        // Logo burn shader already renders silhouette-matched Bayer-dithered
        // flames directly off the actual Ryoku logo pixels (no blocky overlay!).
    }

    // Full-screen spark & smoke particle layer
    PixelParticles {
        id: sparks
        anchors.fill: parent
        kind: "sparks"
        z: 7
    }
    PixelParticles {
        id: smokePuffs
        anchors.fill: parent
        kind: "smoke"
        z: 7
    }

    // ── 4. PASSWORD INPUT SLAB ────────────────────────────────────────
    Item {
        id: inputWrap
        width: 340
        height: 58
        anchors {
            horizontalCenter: parent.horizontalCenter
            top: logoWrap.bottom
            topMargin: 44
        }
        transform: Translate { x: Math.round(root.shakeX * 0.85); y: Math.round(root.shakeY * 0.5) }
        z: 8

        // Hard 5 px ink offset shadow
        Chamfer {
            x: 5; y: 5
            width: parent.width; height: parent.height
            cut: 8; fill: Pyro.ink; strokeW: 0
        }
        Chamfer {
            anchors.fill: parent
            cut: 8
            fill: root.failed ? Pyro.coal : Pyro.char0
            strokeColor: root.failed ? Pyro.ember : (root.burnProg > 0.55 ? Pyro.flame : Pyro.ink)
            strokeW: Pyro.stroke
        }

        // Hidden-glyph real password TextInput (keeps lock_shell.qml & PAM 100% happy!)
        TextInput {
            id: pwInput
            anchors { fill: parent; leftMargin: 18; rightMargin: 46 }
            focus: true
            enabled: !root.busy && !root.unlocked
            echoMode: TextInput.Password
            passwordCharacter: "*"
            color: "transparent"
            selectionColor: "transparent"
            selectedTextColor: "transparent"
            cursorVisible: false
            verticalAlignment: TextInput.AlignVCenter
            font.family: Pyro.mono
            font.pixelSize: 16
            onAccepted: root.submit()
            Keys.onEscapePressed: pwInput.text = ""
        }

        // Chunky visual ember pips representing typed characters (zero plain text exposure)
        Row {
            visible: root.typedLen > 0
            anchors {
                left: parent.left; leftMargin: 18
                right: enterBtn.left; rightMargin: 8
                verticalCenter: parent.verticalCenter
            }
            spacing: 6
            clip: true

            Repeater {
                model: Math.min(20, root.typedLen)
                delegate: Rectangle {
                    required property int index
                    readonly property real heatFrac: Math.min(1, (index + 1) / root.fullBurnChars)
                    width: 10
                    height: 14
                    border.width: 1; border.color: Pyro.ink
                    color: root.unlocked ? Pyro.hot
                        : (root.failed ? Pyro.blood
                        : (heatFrac > 0.8 ? Pyro.hot
                        : (heatFrac > 0.55 ? Pyro.core
                        : (heatFrac > 0.3 ? Pyro.flame : Pyro.ember))))
                }
            }
        }

        // Placeholder when empty
        Label {
            visible: root.typedLen === 0 && !root.busy && !root.unlocked
            anchors { left: parent.left; leftMargin: 18; verticalCenter: parent.verticalCenter }
            voice: "mono"
            size: 13
            color: Pyro.smoke
            text: root.failed ? "try again" : "enter password"
        }

        // Busy indicator
        Label {
            visible: root.busy
            anchors { left: parent.left; leftMargin: 18; verticalCenter: parent.verticalCenter }
            voice: "mono"
            size: 13
            color: Pyro.core
            text: "checking..."
        }

        // Unlock submit button
        Item {
            id: enterBtn
            anchors { right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter }
            width: 36; height: 38
            BoneSlab {
                anchors.fill: parent; small: true
                hovered: entHov.hovered && root.typedLen > 0
                pressed: entTap.pressed
                selected: root.typedLen > 0
                fill: root.typedLen > 0 ? Pyro.ember : Pyro.char2
                Label {
                    anchors.centerIn: parent
                    voice: "mono"; size: 14
                    color: root.typedLen > 0 ? Pyro.hot : Pyro.smoke
                    text: "\u21B5"
                }
            }
            HoverHandler { id: entHov; cursorShape: Qt.PointingHandCursor }
            TapHandler { id: entTap; onTapped: root.submit() }
        }
    }

    // Burn progress meter directly under the password slab
    Item {
        id: burnBar
        width: inputWrap.width
        height: 8
        anchors {
            horizontalCenter: parent.horizontalCenter
            top: inputWrap.bottom
            topMargin: 10
        }
        z: 8

        Rectangle { anchors.fill: parent; color: Pyro.ink }
        Rectangle {
            x: 2; y: 2
            height: 4
            width: Math.max(0, Math.round((parent.width - 4) * root.burnProg))
            color: root.burnProg > 0.85 ? Pyro.hot
                : (root.burnProg > 0.55 ? Pyro.core
                : (root.burnProg > 0.25 ? Pyro.flame : Pyro.ember))
        }
    }

    // Status message (Wrong password / Fingerprint hint)
    Label {
        anchors {
            horizontalCenter: parent.horizontalCenter
            top: burnBar.bottom
            topMargin: 14
        }
        voice: "mono"
        size: 11
        color: root.failed ? Pyro.ember : (root.unlocked ? Pyro.core : Pyro.ash)
        text: root.failed ? (root.lockMsg.length > 0 ? root.lockMsg : "Wrong password")
            : root.unlocked ? "unlocked"
            : root.fpAvail ? "password or fingerprint"
            : ""
        z: 8
    }
}
