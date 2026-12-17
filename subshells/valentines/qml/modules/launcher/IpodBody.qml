/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import "../../theme"
import "../../primitives"
import "../../services"
import "IpodMath.js" as IM

Item {
    id: root

    readonly property real faceWidth: 500
    readonly property real faceHeight: 860
    readonly property real cornerRadius: 56
    readonly property real thickness: 72
    readonly property real perspective: 3200
    readonly property real pad: 24

    property real yaw: 18
    property real pitch: 10
    property real roll: 0
    property real yawOffset: 0
    property real pitchOffset: 0
    property real rollOffset: 0
    property real renderScale: 1.0
    property bool moving: false
    property string finish: Settings.ipodFinish

    property bool holdLocked: false
    property bool landscapeMode: false
    property real backlight: 1.0
    property alias screenItem: ipodScreen
    property alias wheelItem: ipodWheel

    signal powerClicked()
    signal closeRequested()
    signal toggleLandscapeRequested()
    signal appLaunched()

    readonly property color wallLight: {
        if (finish === "aluminum") return "#D4D8E2";
        if (finish === "tinted") return ValenPalette.primary;
        return ValenPalette.primary;
    }
    readonly property color wallMid: {
        if (finish === "aluminum") return "#6A6F7D";
        if (finish === "tinted") return ValenPalette.container;
        return "#2E2A33";
    }
    readonly property color wallDark: {
        if (finish === "aluminum") return "#2A2D35";
        if (finish === "tinted") return "#140E14";
        return "#0D0B10";
    }
    readonly property color faceTop: {
        if (finish === "aluminum") return "#343740";
        if (finish === "tinted") return Qt.darker(ValenPalette.container, 1.35);
        return "#1A181F";
    }
    readonly property color faceBottom: {
        if (finish === "aluminum") return "#1E2027";
        if (finish === "tinted") return "#110B10";
        return "#0A090D";
    }

    readonly property var restProj: IM.build(faceWidth, faceHeight, thickness, cornerRadius, yaw, pitch, roll, perspective, pad)
    readonly property var drawBase: IM.baseFor(faceWidth, faceHeight, thickness, yaw + yawOffset, pitch + pitchOffset, roll + rollOffset, perspective, restProj)

    width: restProj.w
    height: restProj.h

    function toQtMat(m) {
        return Qt.matrix4x4(
            m[0], m[1], m[2], m[3],
            m[4], m[5], m[6], m[7],
            m[8], m[9], m[10], m[11],
            m[12], m[13], m[14], m[15]
        );
    }

    function matrix(localMat) {
        return toQtMat(IM.mul(drawBase, localMat));
    }

    function matrixZ(z) {
        return toQtMat(IM.zOffset(drawBase, z));
    }

    function wallColor(s) {
        var L = wallLight, M = wallMid, D = wallDark;
        var c = IM.ramp([
            [0.00, M.r * 255, M.g * 255, M.b * 255],
            [0.05, L.r * 255, L.g * 255, L.b * 255],
            [0.18, M.r * 255, M.g * 255, M.b * 255],
            [1.00, D.r * 255, D.g * 255, D.b * 255]
        ], s);
        return Qt.rgba(c[0] / 255, c[1] / 255, c[2] / 255, 1.0);
    }

    property bool wallFine: true
    readonly property int maxWallSlices: 96
    readonly property int coarseSlices: 24
    readonly property int fineSlices: 78
    readonly property int sliceCount: wallFine ? fineSlices : coarseSlices

    onMovingChanged: {
        if (moving) {
            wallTimer.stop();
            wallFine = false;
        } else {
            wallTimer.restart();
        }
    }
    Timer { id: wallTimer; interval: 140; onTriggered: root.wallFine = !root.moving }

    property bool powerHeld: false
    property real powerPress: powerHeld ? 1.0 : 0.0
    Behavior on powerPress {
        NumberAnimation {
            duration: root.powerHeld ? 70 : 200
            easing.type: root.powerHeld ? Easing.OutQuad : Easing.OutBack
            easing.overshoot: 2.0
        }
    }
    readonly property real buttonStick: 13
    readonly property real powerStickNow: buttonStick * (1.0 - 0.82 * powerPress)

    property real holdSlide: holdLocked ? 1.0 : 0.0
    Behavior on holdSlide {
        NumberAnimation { duration: 240; easing.type: Easing.OutBack; easing.overshoot: 1.6 }
    }

    Rectangle {
        x: 10
        y: 26
        width: root.faceWidth + 44
        height: root.faceHeight + 44
        radius: root.cornerRadius + 22
        color: "#44000000"
        transform: Matrix4x4 {
            matrix: root.matrixZ(-root.thickness).times(Qt.matrix4x4(
                1, 0, 0, -22,
                0, 1, 0, -22,
                0, 0, 1, 0,
                0, 0, 0, 1
            ))
        }
    }

    Item {
        id: wallLayer
        anchors.fill: parent
        layer.enabled: root.wallFine && !root.moving
        layer.samples: 4
        layer.smooth: true

        Repeater {
            model: root.maxWallSlices
            delegate: Rectangle {
                required property int index
                readonly property bool used: index < root.sliceCount
                readonly property real depth: (root.sliceCount - index) / Math.max(1, root.sliceCount)

                visible: used
                width: root.faceWidth
                height: root.faceHeight
                radius: root.cornerRadius
                antialiasing: root.wallFine || depth < 0.22
                color: used ? root.wallColor(depth) : "transparent"
                transform: Matrix4x4 {
                    matrix: used ? root.matrixZ(-depth * root.thickness) : Qt.matrix4x4()
                }
            }
        }
    }

    Item {
        width: root.faceWidth
        height: root.thickness
        transform: Matrix4x4 {
            matrix: root.matrix([
                1, 0, 0, 0,
                0, 0, 0, 0,
                0, -1, 0, 0,
                0, 0, 0, 1
            ])
        }

        Rectangle {
            x: 84
            y: root.thickness * 0.28
            width: 96
            height: root.thickness * 0.44
            radius: height * 0.5
            color: "#09080C"
            border.width: 1.5
            border.color: root.wallMid

            Rectangle {
                x: 4
                anchors.verticalCenter: parent.verticalCenter
                width: Math.max(0, 44 * root.holdSlide)
                height: parent.height - 8
                radius: height * 0.5
                color: ValenPalette.danger
                visible: width > 2
            }

            Rectangle {
                x: 3 + root.holdSlide * 46
                anchors.verticalCenter: parent.verticalCenter
                width: 44
                height: parent.height - 4
                radius: height * 0.5
                color: holdMouse.containsMouse ? ValenPalette.primary : root.wallLight
                border.width: 1
                border.color: root.wallDark

                Row {
                    anchors.centerIn: parent
                    spacing: 4
                    Repeater {
                        model: 3
                        Rectangle { width: 2; height: 10; radius: 1; color: root.wallDark }
                    }
                }
            }

            MouseArea {
                id: holdMouse
                anchors.fill: parent
                anchors.margins: -10
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.holdLocked = !root.holdLocked
            }
        }

        Rectangle {
            x: root.faceWidth - 134
            y: root.thickness * 0.5 - 15
            width: 30; height: 30; radius: 15
            color: "#1B1920"
            border.width: 2.5
            border.color: root.wallLight
            Rectangle {
                anchors.centerIn: parent
                width: 17; height: 17; radius: 8.5
                color: "#040406"
            }
        }
    }

    Repeater {
        model: 6
        delegate: Item {
            id: pSlice
            required property int index
            readonly property bool isFace: index === 5
            width: root.thickness
            height: root.faceHeight
            transform: Matrix4x4 {
                matrix: root.matrix([
                    0, 0, 0, root.faceWidth + (pSlice.index + 1) * root.powerStickNow / 6.0,
                    0, 1, 0, 0,
                    -1, 0, 0, 0,
                    0, 0, 0, 1
                ])
            }

            Rectangle {
                x: root.thickness * 0.30
                y: 176
                width: root.thickness * 0.34
                height: 104
                radius: width * 0.5
                color: !pSlice.isFace ? root.wallMid
                    : (pwrMa.pressed ? ValenPalette.primary : (pwrMa.containsMouse ? ValenPalette.textOnContainer : root.wallLight))
                border.width: pSlice.isFace ? 1.5 : 0
                border.color: root.wallDark

                MouseArea {
                    id: pwrMa
                    enabled: pSlice.isFace
                    anchors.fill: parent
                    anchors.margins: -12
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onPressedChanged: root.powerHeld = pressed
                    onClicked: root.powerClicked()
                }
            }
        }
    }

    Repeater {
        model: 5
        delegate: Item {
            id: vSlice
            required property int index
            readonly property bool isFace: index === 4
            width: root.thickness
            height: root.faceHeight
            transform: Matrix4x4 {
                matrix: root.matrix([
                    0, 0, 0, root.faceWidth + (vSlice.index + 1) * 10.0 / 5.0,
                    0, 1, 0, 0,
                    -1, 0, 0, 0,
                    0, 0, 0, 1
                ])
            }

            Rectangle {
                x: root.thickness * 0.28
                y: 330
                width: root.thickness * 0.38
                height: 146
                radius: width * 0.5
                color: !vSlice.isFace ? root.wallMid : (volSideMa.containsMouse ? ValenPalette.primary : root.wallLight)
                border.width: vSlice.isFace ? 1.5 : 0
                border.color: root.wallDark

                MouseArea {
                    id: volSideMa
                    enabled: vSlice.isFace
                    anchors.fill: parent
                    anchors.margins: -10
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: (ev) => {
                        AudioService.stepVolume(ev.y < height * 0.5 ? 0.06 : -0.06);
                    }
                }
            }
        }
    }

    Item {
        width: root.faceWidth
        height: root.thickness
        transform: Matrix4x4 {
            matrix: root.matrix([
                1, 0, 0, 0,
                0, 0, 0, root.faceHeight,
                0, -1, 0, 0,
                0, 0, 0, 1
            ])
        }

        Rectangle {
            x: root.faceWidth * 0.5 - 56
            y: root.thickness * 0.5 - 12
            width: 112; height: 24; radius: 12
            color: "#050507"
            border.width: 2
            border.color: root.wallMid

            Rectangle {
                anchors.centerIn: parent
                width: 78; height: 5; radius: 2.5
                color: ValenPalette.withAlpha(ValenPalette.primary, 0.55)
            }
        }

        Repeater {
            model: 4
            delegate: Rectangle {
                required property int index
                width: 9; height: 9; radius: 4.5
                x: root.faceWidth * 0.5 - 150 + index * 19
                y: root.thickness * 0.5 - 4.5
                color: "#08070A"
            }
        }
        Repeater {
            model: 4
            delegate: Rectangle {
                required property int index
                width: 9; height: 9; radius: 4.5
                x: root.faceWidth * 0.5 + 80 + index * 19
                y: root.thickness * 0.5 - 4.5
                color: "#08070A"
            }
        }
    }

    Item {
        id: frontFace
        width: root.faceWidth
        height: root.faceHeight
        transform: Matrix4x4 { matrix: root.matrixZ(0) }

        Rectangle {
            anchors.fill: parent
            radius: root.cornerRadius
            gradient: Gradient {
                GradientStop { position: 0.0; color: root.faceTop }
                GradientStop { position: 0.48; color: root.faceBottom }
                GradientStop { position: 1.0; color: "#070609" }
            }
            border.width: 2.2
            border.color: ValenPalette.withAlpha(ValenPalette.primary, root.finish === "aluminum" ? 0.35 : 0.62)

            Rectangle {
                anchors.fill: parent
                anchors.margins: 2
                radius: root.cornerRadius - 2
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0.0; color: "#1AFFFFFF" }
                    GradientStop { position: 0.28; color: "#04FFFFFF" }
                    GradientStop { position: 0.65; color: "#00FFFFFF" }
                    GradientStop { position: 1.0; color: "#10FFFFFF" }
                }
            }

            Rectangle {
                anchors.fill: parent
                anchors.margins: 3
                radius: root.cornerRadius - 3
                color: "transparent"
                border.width: 1
                border.color: "#22FFFFFF"
            }
        }

        Rectangle {
            id: screenBezel
            x: 28
            y: 28
            width: root.faceWidth - 56
            height: 390
            radius: 30
            color: "#050508"
            border.width: 1.8
            border.color: "#2AFFFFFF"

            IpodScreen {
                id: ipodScreen
                anchors.centerIn: parent
                width: parent.width - 12
                height: parent.height - 12
                holdLocked: root.holdLocked
                landscapeMode: root.landscapeMode
                backlight: root.backlight
                onCloseRequested: root.closeRequested()
                onToggleLandscapeRequested: root.toggleLandscapeRequested()
                onAppLaunched: root.appLaunched()
            }
        }

        IpodWheel {
            id: ipodWheel
            anchors.horizontalCenter: parent.horizontalCenter
            y: 454
            width: 334
            height: 334
            locked: root.holdLocked
            playing: MediaService.playing
            finish: root.finish

            onStep: (delta) => ipodScreen.stepSelection(delta)
            onMenuClicked: ipodScreen.popOrClose()
            onSelectClicked: ipodScreen.activateCurrent()
            onPlayPauseClicked: MediaService.togglePlaying()
            onPrevClicked: {
                if (ipodScreen.currentPage === "nowplaying") {
                    ipodScreen.skippedBack = true;
                    MediaService.previous();
                } else if (ipodScreen.currentPage === "coverflow") {
                    ipodScreen.stepSelection(-1);
                } else {
                    ipodScreen.popOrClose();
                }
            }
            onNextClicked: {
                if (ipodScreen.currentPage === "nowplaying") {
                    ipodScreen.skippedBack = false;
                    MediaService.next();
                } else if (ipodScreen.currentPage === "coverflow") {
                    ipodScreen.stepSelection(1);
                } else {
                    ipodScreen.activateCurrent();
                }
            }
        }

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 22
            spacing: 8
            opacity: 0.52

            ValenTag {
                width: 16
                height: 18
                initialOnly: true
                clickable: false
                animate: false
                anchors.verticalCenter: parent.verticalCenter
            }

            Text {
                text: "Valentines"
                color: ValenPalette.text2
                font.family: Type.displayFamily
                font.weight: Font.DemiBold
                font.pixelSize: 13
                font.letterSpacing: Type.tracking(13, -0.02)
                anchors.verticalCenter: parent.verticalCenter
            }
        }
    }
}
