/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import "../../theme"
import "../../primitives"
import "../../services"

Item {
    id: tv

    property var workspaceData: ({ id: 1, index: 1, name: "1", active: false })
    property var windowCards: []
    property real baseYaw: 0
    property bool isHero: false
    property bool interactive: isHero
    property bool isDropTarget: false
    property var dragWinId: null
    property int powerDelayMs: 0

    signal selectTv()
    signal jumpWorkspace()
    signal focusWindowRequested(var winId)
    signal closeWindowRequested(var winId)
    signal dragStarted(var winId, var wsId, string title)
    signal dragMoved(real globalX, real globalY)
    signal dragEnded(var winId, var sourceWsId)

    width: 480
    height: Math.round(width * (665.0 / 640.0))

    readonly property var _quads: [
        [112.28, 302.57, 297.04, 314.67, 297.34, 509.42, 114.73, 480.39],
        [110.71, 303.46, 304.46, 314.76, 304.66, 509.63, 113.20, 482.53],
        [109.71, 304.36, 311.93, 314.82, 312.03, 509.77, 112.23, 484.70],
        [109.27, 305.27, 319.43, 314.84, 319.43, 509.82, 111.81, 486.89],
        [109.42, 306.19, 326.93, 314.83, 326.84, 509.78, 111.98, 489.09],
        [110.16, 307.12, 334.41, 314.78, 334.22, 509.66, 112.73, 491.31],
        [111.52, 308.04, 341.83, 314.69, 341.55, 509.46, 114.09, 493.53],
        [113.49, 308.97, 349.19, 314.57, 348.81, 509.17, 116.05, 495.75],
        [116.09, 309.89, 356.44, 314.42, 355.96, 508.81, 118.64, 497.96],
        [119.31, 310.81, 363.56, 314.23, 363.00, 508.36, 121.84, 500.15],
        [123.17, 311.71, 370.53, 314.01, 369.88, 507.83, 125.67, 502.32],
        [127.67, 312.61, 377.33, 313.76, 376.59, 507.23, 130.12, 504.46],
        [132.79, 313.48, 383.93, 313.48, 383.11, 506.56, 135.19, 506.56],
        [138.53, 314.34, 390.31, 313.17, 389.41, 505.82, 140.88, 508.61],
        [144.90, 315.17, 396.45, 312.83, 395.48, 505.01, 147.17, 510.61],
        [151.87, 315.98, 402.34, 312.47, 401.29, 504.13, 154.07, 512.54],
        [159.43, 316.76, 407.95, 312.08, 406.83, 503.19, 161.54, 514.40],
        [167.57, 317.50, 413.27, 311.66, 412.09, 502.20, 169.58, 516.18],
        [176.26, 318.21, 418.29, 311.22, 417.05, 501.15, 178.16, 517.88],
        [185.47, 318.88, 422.98, 310.77, 421.69, 500.06, 187.27, 519.48],
        [195.20, 319.50, 427.35, 310.29, 426.00, 498.92, 196.87, 520.98],
        [205.39, 320.08, 431.37, 309.80, 429.98, 497.73, 206.93, 522.37],
        [216.02, 320.62, 435.04, 309.29, 433.61, 496.51, 217.42, 523.64],
        [227.05, 321.10, 438.35, 308.76, 436.89, 495.26, 228.31, 524.79],
        [238.45, 321.52, 441.30, 308.23, 439.80, 493.98, 239.56, 525.81]
    ]

    property real _tubeOpen: 1.0
    property real _staticBurst: 0.0
    property int _staticSeed: 0
    property int _knobHighlightIdx: -1

    function triggerTuneFlash() {
        if (Motion.reducedMotion) return;
        staticAnim.restart();
        tubeAnim.restart();
    }

    onIsHeroChanged: {
        if (isHero) triggerTuneFlash();
    }

    onIsDropTargetChanged: {
        if (isDropTarget) staticAnim.restart();
    }

    Component.onCompleted: {
        if (!Motion.reducedMotion) {
            _tubeOpen = 0.03;
            powerSeq.restart();
        }
    }

    SequentialAnimation {
        id: powerSeq
        PauseAnimation { duration: tv.powerDelayMs }
        ParallelAnimation {
            NumberAnimation {
                target: tv; property: "_tubeOpen"
                from: 0.03; to: 1.0
                duration: 340
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Motion.curveEnter
            }
            NumberAnimation {
                target: tv; property: "_staticBurst"
                from: 0.72; to: 0.0
                duration: 280
                easing.type: Easing.OutCubic
            }
        }
    }

    NumberAnimation {
        id: tubeAnim
        target: tv; property: "_tubeOpen"
        from: 0.14; to: 1.0
        duration: 260
        easing.type: Easing.BezierSpline
        easing.bezierCurve: Motion.curveEnter
    }

    NumberAnimation {
        id: staticAnim
        target: tv; property: "_staticBurst"
        from: 0.85; to: 0.0
        duration: 220
        easing.type: Easing.OutCubic
    }

    Timer {
        interval: 34
        repeat: true
        running: tv.visible && tv._staticBurst > 0.02
        onTriggered: {
            tv._staticSeed++;
            staticCanvas.requestPaint();
        }
    }

    readonly property real targetYaw: {
        if (isDropTarget) return baseYaw * 0.35;
        if (interactive && tvHover.hovered && width > 1 && !Motion.reducedMotion) {
            var nx = (tvHover.point.position.x / width) * 2.0 - 1.0;
            return Math.max(-34, Math.min(34, baseYaw + nx * (isHero ? 18.0 : 12.0)));
        }
        return Math.max(-36, Math.min(36, baseYaw));
    }

    ValenSpring {
        id: yawSpring
        stiffness: Motion.springLean.stiffness
        dampingRatio: Motion.springLean.dampingRatio
        target: tv.targetYaw
        Component.onCompleted: snapTo(tv.baseYaw)
    }

    readonly property int frameIndex: {
        var norm = (yawSpring.value + 36.0) / 72.0;
        return Math.max(0, Math.min(24, Math.round(norm * 24)));
    }

    function _pad2(n) { return n < 10 ? "0" + n : String(n); }

    readonly property var q: _quads[frameIndex]
    readonly property real sx: width / 640.0
    readonly property real sy: height / 665.0
    readonly property real tubeX: Math.min(q[0], q[6]) * sx
    readonly property real tubeY: Math.min(q[1], q[3]) * sy
    readonly property real tubeW: (Math.max(q[2], q[4]) - Math.min(q[0], q[6])) * sx
    readonly property real tubeH: (Math.max(q[5], q[7]) - Math.min(q[1], q[3])) * sy

    property color cabinetColor: {
        if (isDropTarget) return ValenPalette.textOnContainer;
        if (isHero || workspaceData.active) return ValenPalette.primary;
        return Qt.lighter(ValenPalette.container, 1.38);
    }
    Behavior on cabinetColor { ColorAnimation { duration: 280 } }

    HoverHandler { id: tvHover }

    Canvas {
        id: floorShadow
        anchors.horizontalCenter: parent.horizontalCenter
        y: parent.height * 0.80
        width: parent.width * 0.92
        height: parent.height * 0.22
        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()
        Connections {
            target: tv
            function onIsHeroChanged() { floorShadow.requestPaint(); }
        }
        Connections {
            target: ValenPalette
            function onPrimaryChanged() { floorShadow.requestPaint(); }
        }
        onPaint: {
            var ctx = getContext("2d");
            ctx.clearRect(0, 0, width, height);
            var cx = width * 0.5;
            var cy = height * 0.56;

            ctx.save();
            ctx.translate(cx, cy);
            ctx.scale(1.0, 0.30);
            var rOuter = width * 0.48;
            var g1 = ctx.createRadialGradient(0, 0, 0, 0, 0, rOuter);
            if (tv.isHero) {
                var p = ValenPalette.primary;
                var pr = Math.round(p.r * 255), pg = Math.round(p.g * 255), pb = Math.round(p.b * 255);
                g1.addColorStop(0.0, "rgba(" + pr + "," + pg + "," + pb + ",0.24)");
                g1.addColorStop(0.45, "rgba(" + pr + "," + pg + "," + pb + ",0.09)");
                g1.addColorStop(1.0, "rgba(0,0,0,0)");
            } else {
                g1.addColorStop(0.0, "rgba(0,0,0,0.48)");
                g1.addColorStop(0.55, "rgba(0,0,0,0.18)");
                g1.addColorStop(1.0, "rgba(0,0,0,0)");
            }
            ctx.fillStyle = g1;
            ctx.beginPath();
            ctx.arc(0, 0, rOuter, 0, Math.PI * 2);
            ctx.fill();
            ctx.restore();

            ctx.save();
            ctx.translate(cx, cy - height * 0.04);
            ctx.scale(1.0, 0.22);
            var rInner = width * 0.34;
            var g2 = ctx.createRadialGradient(0, 0, 0, 0, 0, rInner);
            g2.addColorStop(0.0, "rgba(0,0,0,0.72)");
            g2.addColorStop(0.65, "rgba(0,0,0,0.28)");
            g2.addColorStop(1.0, "rgba(0,0,0,0)");
            ctx.fillStyle = g2;
            ctx.beginPath();
            ctx.arc(0, 0, rInner, 0, Math.PI * 2);
            ctx.fill();
            ctx.restore();
        }
    }

    Image {
        id: bodyImg
        anchors.fill: parent
        source: Qt.resolvedUrl("../../assets/tv/tv_body_" + tv._pad2(tv.frameIndex) + ".webp")
        fillMode: Image.PreserveAspectFit
        smooth: true
        visible: false
    }

    ShaderEffectSource {
        id: bodySrc
        sourceItem: bodyImg
        live: true
        hideSource: true
        visible: false
    }

    ShaderEffect {
        anchors.fill: parent
        property variant source: bodySrc
        property color tintColor: tv.cabinetColor
        fragmentShader: Qt.resolvedUrl("../../shaders/tint_modulate.frag.qsb")
    }

    Item {
        id: tubeArea
        x: tv.tubeX
        y: tv.tubeY
        width: Math.max(12, tv.tubeW)
        height: Math.max(12, tv.tubeH)

        transform: Rotation {
            origin.x: tubeArea.width * 0.5
            origin.y: tubeArea.height * 0.5
            axis { x: 0; y: 1; z: 0 }
            angle: -yawSpring.value * 0.42
        }

        ClippingRectangle {
            id: tubeClip
            anchors.fill: parent
            radius: Math.min(width, height) * 0.12
            color: "#07060A"

            Item {
                anchors.centerIn: parent
                width: parent.width
                height: Math.max(3, parent.height * tv._tubeOpen)
                clip: true

                Image {
                    anchors.fill: parent
                    source: WallpaperService.resolvedWallpaper.length > 0
                        ? ("file://" + WallpaperService.resolvedWallpaper) : ""
                    sourceSize: Qt.size(384, 240)
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    smooth: true
                    opacity: tv.isHero ? 0.80 : 0.62
                }

                Rectangle {
                    anchors.fill: parent
                    color: ValenPalette.withAlpha(ValenPalette.washFloor, 0.25)
                }

                Item {
                    visible: tv.windowCards.length === 0 && !tv.isDropTarget
                    anchors.fill: parent

                    Row {
                        anchors.top: parent.top
                        anchors.left: parent.left
                        anchors.right: parent.right
                        height: Math.max(8, parent.height * 0.14)
                        opacity: 0.34
                        Rectangle { width: parent.width * 0.20; height: parent.height; color: ValenPalette.primary }
                        Rectangle { width: parent.width * 0.20; height: parent.height; color: ValenPalette.textOnContainer }
                        Rectangle { width: parent.width * 0.20; height: parent.height; color: ValenPalette.container }
                        Rectangle { width: parent.width * 0.20; height: parent.height; color: ValenPalette.surface2 }
                        Rectangle { width: parent.width * 0.20; height: parent.height; color: ValenPalette.washFloor }
                    }

                    Column {
                        anchors.centerIn: parent
                        anchors.verticalCenterOffset: 6
                        spacing: 4
                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: String(tv.workspaceData.name)
                            color: ValenPalette.primary
                            font.family: Type.displayFamily
                            font.weight: Font.DemiBold
                            font.pixelSize: Math.max(18, Math.round(tubeClip.height * 0.22))
                            font.features: Type.tabularFeatures
                        }
                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: tv.isHero ? "Empty · click to open" : "Empty"
                            color: ValenPalette.text2
                            font.family: Type.uiMediumFamily
                            font.pixelSize: Math.max(9, Math.round(tubeClip.height * 0.068))
                        }
                    }
                }

                Repeater {
                    model: tv.windowCards

                    delegate: Item {
                        id: wTile
                        required property var modelData
                        required property int index

                        readonly property bool isDragged: tv.dragWinId === modelData.id
                        readonly property bool isKnobPicked: tv._knobHighlightIdx === index

                        x: Math.round(modelData.fx * tubeClip.width) + 2
                        y: Math.round(modelData.fy * tubeClip.height) + 2
                        width: Math.max(30, Math.round(modelData.fw * tubeClip.width) - 4)
                        height: Math.max(24, Math.round(modelData.fh * tubeClip.height) - 4)
                        z: (wHover.hovered || isKnobPicked) ? 20 : (modelData.focused ? 10 : 1)
                        opacity: isDragged ? 0.30 : 1.0
                        scale: (tv.interactive && (wHover.hovered || isKnobPicked) && !isDragged) ? 1.05 : 1.0

                        Behavior on scale { NumberAnimation { duration: 160; easing.type: Easing.OutBack } }

                        HoverHandler { id: wHover; enabled: tv.interactive }

                        ClippingRectangle {
                            id: wTileClip
                            anchors.fill: parent
                            radius: Math.max(5, Math.round(tubeClip.width * 0.035))
                            color: wCap.hasContent ? ValenPalette.surface : ValenPalette.withAlpha(ValenPalette.surface, 0.90)

                            ValenSafeCapture {
                                id: wCap
                                anchors.fill: parent
                                want: tv.visible ? WmBridge.toplevelFor(wTile.modelData.id) : null
                                wantLive: tv.visible && tv.isHero
                                visible: hasContent
                            }

                            Item {
                                anchors.fill: parent
                                visible: !wCap.hasContent

                                Rectangle {
                                    anchors.top: parent.top
                                    anchors.left: parent.left
                                    anchors.right: parent.right
                                    height: Math.max(10, Math.round(parent.height * 0.14))
                                    color: ValenPalette.withAlpha(ValenPalette.container, wTile.modelData.focused ? 0.65 : 0.32)
                                    Row {
                                        anchors.left: parent.left
                                        anchors.leftMargin: 4
                                        anchors.verticalCenter: parent.verticalCenter
                                        spacing: 2.5
                                        Rectangle { width: 3.5; height: 3.5; radius: 2; color: ValenPalette.primary }
                                        Rectangle { width: 3.5; height: 3.5; radius: 2; color: ValenPalette.text3 }
                                    }
                                }

                                Column {
                                    anchors.centerIn: parent
                                    anchors.verticalCenterOffset: 3
                                    spacing: 3
                                    width: parent.width - 8

                                    IconImage {
                                        id: wIco
                                        anchors.horizontalCenter: parent.horizontalCenter
                                        width: Math.min(30, Math.max(14, Math.round(Math.min(wTile.width, wTile.height) * 0.38)))
                                        height: width
                                        visible: source !== ""
                                        source: Quickshell.iconPath(wTile.modelData.appId, true)
                                    }
                                    MaterialIcon {
                                        anchors.horizontalCenter: parent.horizontalCenter
                                        visible: wIco.source === ""
                                        icon: "web_asset"
                                        size: Math.min(24, Math.max(12, Math.round(wTile.height * 0.28)))
                                        color: ValenPalette.primary
                                    }
                                    Text {
                                        visible: wTile.width > 56
                                        width: parent.width
                                        horizontalAlignment: Text.AlignHCenter
                                        text: wTile.modelData.appId
                                        color: ValenPalette.text
                                        font.family: Type.uiFamily
                                        font.weight: Font.DemiBold
                                        font.pixelSize: Math.max(8, Math.min(11, Math.round(wTile.width * 0.095)))
                                        elide: Text.ElideRight
                                    }
                                }
                            }

                            Rectangle {
                                visible: tv.interactive && (wHover.hovered || wTile.isKnobPicked)
                                anchors.left: parent.left
                                anchors.right: parent.right
                                anchors.bottom: parent.bottom
                                height: 22
                                color: "#D407060A"
                                Text {
                                    anchors.fill: parent
                                    anchors.leftMargin: 5
                                    anchors.rightMargin: 5
                                    verticalAlignment: Text.AlignVCenter
                                    text: wTile.modelData.title
                                    color: ValenPalette.text
                                    font.family: Type.uiFamily
                                    font.weight: Font.DemiBold
                                    font.pixelSize: 10
                                    elide: Text.ElideRight
                                }
                            }

                            Rectangle {
                                anchors.fill: parent
                                radius: wTileClip.radius
                                color: "transparent"
                                border.width: (wTile.modelData.focused || wHover.hovered || wTile.isKnobPicked) ? 1.8 : 0.8
                                border.color: (wTile.modelData.focused || wHover.hovered || wTile.isKnobPicked)
                                    ? ValenPalette.primary : ValenPalette.hairline
                            }
                        }

                        MouseArea {
                            enabled: tv.interactive
                            anchors.fill: parent
                            acceptedButtons: Qt.LeftButton | Qt.MiddleButton
                            cursorShape: pressed ? Qt.ClosedHandCursor : Qt.PointingHandCursor
                            preventStealing: true

                            property real px0: 0
                            property real py0: 0
                            property bool dragging: false

                            onPressed: (ev) => {
                                if (ev.button === Qt.MiddleButton) return;
                                px0 = ev.x; py0 = ev.y;
                                dragging = false;
                            }
                            onPositionChanged: (ev) => {
                                if (!(ev.buttons & Qt.LeftButton)) return;
                                if (!dragging && Math.hypot(ev.x - px0, ev.y - py0) > 8) {
                                    dragging = true;
                                    tv.dragStarted(wTile.modelData.id, tv.workspaceData.id, wTile.modelData.title);
                                }
                                if (dragging) {
                                    var p = mapToGlobal(ev.x, ev.y);
                                    tv.dragMoved(p.x, p.y);
                                }
                            }
                            onReleased: (ev) => {
                                if (ev.button === Qt.MiddleButton) {
                                    tv.closeWindowRequested(wTile.modelData.id);
                                    return;
                                }
                                if (dragging) {
                                    dragging = false;
                                    tv.dragEnded(wTile.modelData.id, tv.workspaceData.id);
                                } else {
                                    tv.focusWindowRequested(wTile.modelData.id);
                                }
                            }
                            onCanceled: {
                                if (dragging) {
                                    dragging = false;
                                    tv.dragEnded(wTile.modelData.id, tv.workspaceData.id);
                                }
                            }
                        }
                    }
                }

                Rectangle {
                    visible: tv.isDropTarget
                    anchors.fill: parent
                    color: ValenPalette.withAlpha(ValenPalette.container, 0.72)

                    Column {
                        anchors.centerIn: parent
                        spacing: 3
                        MaterialIcon {
                            anchors.horizontalCenter: parent.horizontalCenter
                            icon: "tv"
                            size: 26
                            color: ValenPalette.primary
                        }
                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: "Move to workspace " + tv.workspaceData.name
                            color: ValenPalette.textOnContainer
                            font.family: Type.displayFamily
                            font.weight: Font.DemiBold
                            font.pixelSize: 13
                        }
                    }
                }

                Rectangle {
                    anchors.fill: parent
                    color: "#FFFFFF"
                    opacity: Math.max(0, 1.0 - tv._tubeOpen * 1.45)
                }
            }

            Canvas {
                id: staticCanvas
                anchors.fill: parent
                visible: tv._staticBurst > 0.02
                opacity: tv._staticBurst
                onPaint: {
                    var ctx = getContext("2d");
                    ctx.clearRect(0, 0, width, height);
                    var cell = Math.max(3, Math.round(width / 34));
                    var seed = tv._staticSeed * 137;
                    for (var y = 0; y < height; y += cell) {
                        for (var x = 0; x < width; x += cell) {
                            seed = (seed * 1664525 + 1013904223) & 0x7fffffff;
                            var v = (seed >> 16) & 255;
                            ctx.fillStyle = "rgba(" + v + "," + v + "," + v + ",0.82)";
                            ctx.fillRect(x, y, cell, cell);
                        }
                    }
                }
            }

            Repeater {
                model: Math.max(0, Math.min(48, Math.floor(parent.height / 4)))
                Rectangle {
                    required property int index
                    x: 0; y: index * 4
                    width: parent.width; height: 1
                    color: "#22000000"
                }
            }

            Rectangle {
                anchors.fill: parent
                radius: tubeClip.radius
                color: "transparent"
                border.width: Math.max(3, parent.width * 0.032)
                border.color: "#52000000"
            }

                MouseArea {
                    anchors.fill: parent
                    z: -1
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (tv.interactive) tv.jumpWorkspace();
                        else tv.selectTv();
                    }
                    onDoubleClicked: tv.jumpWorkspace()
                }
        }
    }

    Image {
        anchors.fill: parent
        source: Qt.resolvedUrl("../../assets/tv/tv_detail_" + tv._pad2(tv.frameIndex) + ".webp")
        fillMode: Image.PreserveAspectFit
        smooth: true
    }

    MouseArea {
        visible: tv.interactive
        x: tv.width * 0.68
        y: tv.height * 0.45
        width: tv.width * 0.16
        height: tv.height * 0.34
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            tv.triggerTuneFlash();
            if (tv.windowCards.length > 0) {
                tv._knobHighlightIdx = (tv._knobHighlightIdx + 1) % tv.windowCards.length;
            } else {
                tv.jumpWorkspace();
            }
        }
        onDoubleClicked: {
            if (tv._knobHighlightIdx >= 0 && tv._knobHighlightIdx < tv.windowCards.length) {
                tv.focusWindowRequested(tv.windowCards[tv._knobHighlightIdx].id);
            } else {
                tv.jumpWorkspace();
            }
        }
    }

    MouseArea {
        visible: !tv.interactive
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: tv.selectTv()
        onDoubleClicked: tv.jumpWorkspace()
    }
}
