/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import "../../theme"
import "../../primitives"
import "../../services"

PanelWindow {
    id: powerWin

    property var targetScreen: Runtime.targetScreen
    screen: targetScreen
    signal closeRequested()

    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "valentines:power"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    property int selectedIndex: 0
    property string armedAction: ""
    property string armedLabel: ""
    property bool armedDanger: false
    property real countdownFrac: 1.0
    property real crtCollapse: 0.0

    readonly property var items: [
        { id: "lock",     label: "Lock",      icon: "lock",               key: "L", danger: false, needsConfirm: false },
        { id: "suspend",  label: "Suspend",   icon: "bedtime",            key: "S", danger: false, needsConfirm: false },
        { id: "logout",   label: "Log out",   icon: "logout",             key: "E", danger: false, needsConfirm: true  },
        { id: "reboot",   label: "Reboot",    icon: "restart_alt",        key: "R", danger: false, needsConfirm: true  },
        { id: "shutdown", label: "Power off", icon: "power_settings_new", key: "P", danger: true,  needsConfirm: true  }
    ]

    function close() {
        cancelArmed();
        Runtime.powerOpen = false;
        closeRequested();
    }

    function cancelArmed() {
        countdownAnim.stop();
        crtCollapseAnim.stop();
        armedAction = "";
        armedLabel = "";
        armedDanger = false;
        countdownFrac = 1.0;
        crtCollapse = 0.0;
    }

    function trigger(actionId) {
        var found = null;
        for (var i = 0; i < items.length; ++i) {
            if (items[i].id === actionId) { found = items[i]; selectedIndex = i; break; }
        }
        if (!found) return;

        if (found.needsConfirm && armedAction !== actionId) {
            armedAction = actionId;
            armedLabel = found.label;
            armedDanger = found.danger;
            countdownFrac = 1.0;
            countdownAnim.restart();
            return;
        }

        countdownAnim.stop();
        if (found.needsConfirm && !Motion.reducedMotion) {
            crtCollapseAnim.restart();
        } else {
            _fireNow(actionId);
        }
    }

    function _fireNow(actionId) {
        var act = actionId;
        Runtime.powerOpen = false;
        closeRequested();
        PowerService.runSessionAction(act);
    }

    NumberAnimation {
        id: countdownAnim
        target: powerWin; property: "countdownFrac"
        from: 1.0; to: 0.0
        duration: 3000
        onStopped: {
            if (powerWin.countdownFrac <= 0.001 && powerWin.armedAction.length > 0) {
                if (!Motion.reducedMotion) crtCollapseAnim.restart();
                else powerWin._fireNow(powerWin.armedAction);
            }
        }
    }

    NumberAnimation {
        id: crtCollapseAnim
        target: powerWin; property: "crtCollapse"
        from: 0.0; to: 1.0
        duration: 280
        easing.type: Easing.InCubic
        onStopped: {
            if (powerWin.crtCollapse >= 0.99 && powerWin.armedAction.length > 0) {
                powerWin._fireNow(powerWin.armedAction);
            }
        }
    }

    ValenSpring {
        id: bloomSpring
        stiffness: Motion.springBloom.stiffness
        dampingRatio: Motion.springBloom.dampingRatio
        value: Motion.reducedMotion ? 1.0 : 0.88
        target: 1.0
        Component.onCompleted: {
            if (!Motion.reducedMotion) impulse(0.88, 1.0, 0.0);
        }
    }

    ValenBackdrop {
        id: powerBackdrop
        targetScreen: powerWin.screen
        needed: powerWin.visible && Settings.glassBlur && !Motion.reducedMotion
    }

    Rectangle {
        anchors.fill: parent
        color: Qt.rgba(0, 0, 0, 0.64 * Math.min(1, bloomSpring.value))
        MouseArea {
            anchors.fill: parent
            onClicked: {
                if (powerWin.armedAction.length > 0) powerWin.cancelArmed();
                else powerWin.close();
            }
        }
    }

    AmbientWash {
        anchors.fill: parent
        opacity: 0.50 * Math.min(1, bloomSpring.value)
        drift: false
        fade: 0.45
        strength: 0.55 * Settings.washStrength
        pourOrigin: Qt.point(0.5, 0.5)
    }

    Item {
        anchors.fill: parent
        focus: true
        Keys.onEscapePressed: {
            if (powerWin.armedAction.length > 0) powerWin.cancelArmed();
            else powerWin.close();
        }
        Keys.onLeftPressed: {
            powerWin.cancelArmed();
            powerWin.selectedIndex = (powerWin.selectedIndex - 1 + powerWin.items.length) % powerWin.items.length;
        }
        Keys.onRightPressed: {
            powerWin.cancelArmed();
            powerWin.selectedIndex = (powerWin.selectedIndex + 1) % powerWin.items.length;
        }
        Keys.onReturnPressed: powerWin.trigger(powerWin.items[powerWin.selectedIndex].id)
        Keys.onEnterPressed: powerWin.trigger(powerWin.items[powerWin.selectedIndex].id)
        Keys.onPressed: (ev) => {
            var ch = (ev.text || "").toUpperCase();
            for (var i = 0; i < powerWin.items.length; ++i) {
                if (powerWin.items[i].key === ch) {
                    powerWin.trigger(powerWin.items[i].id);
                    ev.accepted = true;
                    return;
                }
            }
        }
    }

    GlassSurface {
        id: powerCard
        anchors.centerIn: parent
        width: Math.min(680, parent.width - Dimens.step8)
        height: powerCol.implicitHeight + Dimens.step6 * 2
        scale: bloomSpring.value * (1.0 - powerWin.crtCollapse * 0.12)
        opacity: 1.0 - powerWin.crtCollapse
        radius: 32
        backdrop: powerBackdrop
        screenX: powerCard.x
        screenY: powerCard.y
        blurRadius: Math.max(12, Settings.glassBlurRadius)
        tintStrength: Math.min(0.50, Settings.glassTint + 0.10)
        rimStrength: Settings.glassRim

        MouseArea { anchors.fill: parent }

        ColumnLayout {
            id: powerCol
            anchors.fill: parent
            anchors.margins: Dimens.step6
            spacing: Dimens.step5

            RowLayout {
                Layout.fillWidth: true
                spacing: 12

                KineticText {
                    text: powerWin.armedAction.length > 0 ? (powerWin.armedLabel + "?") : "Leave for now?"
                    pixelSize: 30
                    underline: true
                    maxUnderlineWidth: 230
                }

                Item { Layout.fillWidth: true }

                Rectangle {
                    width: hostLbl.implicitWidth + 20
                    height: 28
                    radius: 14
                    color: ValenPalette.fill
                    border.width: 1
                    border.color: ValenPalette.hairline
                    Text {
                        id: hostLbl
                        anchors.centerIn: parent
                        text: Settings.userName + " · " + WmBridge.provider + " · Esc to stay"
                        color: ValenPalette.text2
                        font.family: Type.uiMediumFamily
                        font.pixelSize: 11
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 12

                Repeater {
                    model: powerWin.items

                    ValenTap {
                        id: tile
                        required property var modelData
                        required property int index
                        readonly property bool selected: index === powerWin.selectedIndex
                        readonly property bool isArmed: powerWin.armedAction === modelData.id

                        Layout.fillWidth: true
                        Layout.preferredHeight: 116
                        radius: 20
                        baseColor: {
                            if (modelData.danger) return (selected || isArmed) ? ValenPalette.withAlpha(ValenPalette.danger, 0.34) : ValenPalette.withAlpha(ValenPalette.danger, 0.14);
                            return (selected || isArmed) ? ValenPalette.container : ValenPalette.withAlpha(ValenPalette.surface2, 0.52);
                        }
                        onClicked: powerWin.trigger(modelData.id)

                        property real _popY: 0
                        property real _popAlpha: 1
                        transform: Translate { y: tile._popY }
                        opacity: tile._popAlpha

                        Component.onCompleted: {
                            if (!Motion.reducedMotion) {
                                _popY = 18;
                                _popAlpha = 0;
                                popAnim.restart();
                            }
                        }
                        SequentialAnimation {
                            id: popAnim
                            PauseAnimation { duration: tile.index * 36 }
                            ParallelAnimation {
                                NumberAnimation {
                                    target: tile; property: "_popY"
                                    from: 18; to: 0
                                    duration: 320
                                    easing.type: Easing.BezierSpline
                                    easing.bezierCurve: Motion.curveKinetic
                                }
                                NumberAnimation {
                                    target: tile; property: "_popAlpha"
                                    from: 0; to: 1
                                    duration: 200
                                }
                            }
                        }

                        Rectangle {
                            anchors.fill: parent
                            radius: tile.radius
                            color: "transparent"
                            border.width: (tile.selected || tile.isArmed) ? 1.6 : 1
                            border.color: tile.modelData.danger
                                ? ValenPalette.withAlpha(ValenPalette.danger, (tile.selected || tile.isArmed) ? 0.85 : 0.35)
                                : ((tile.selected || tile.isArmed) ? ValenPalette.primary : ValenPalette.hairline)
                        }

                        Item {
                            anchors.fill: parent
                            anchors.margins: 14

                            Item {
                                anchors.left: parent.left
                                anchors.top: parent.top
                                width: 34; height: 34

                                Canvas {
                                    id: arcCanvas
                                    anchors.fill: parent
                                    visible: tile.isArmed
                                    Connections {
                                        target: powerWin
                                        function onCountdownFracChanged() {
                                            if (tile.isArmed) arcCanvas.requestPaint();
                                        }
                                    }
                                    onPaint: {
                                        var ctx = getContext("2d");
                                        ctx.clearRect(0, 0, width, height);
                                        var cx = width * 0.5, cy = height * 0.5, r = 14.5;
                                        ctx.lineWidth = 2.6;
                                        ctx.strokeStyle = "rgba(255,255,255,0.16)";
                                        ctx.beginPath();
                                        ctx.arc(cx, cy, r, 0, Math.PI * 2);
                                        ctx.stroke();

                                        ctx.strokeStyle = tile.modelData.danger ? ValenPalette.danger : ValenPalette.primary;
                                        ctx.lineCap = "round";
                                        ctx.beginPath();
                                        ctx.arc(cx, cy, r, -Math.PI * 0.5, -Math.PI * 0.5 + Math.PI * 2 * powerWin.countdownFrac);
                                        ctx.stroke();
                                    }
                                }

                                MaterialIcon {
                                    anchors.centerIn: parent
                                    icon: tile.modelData.icon
                                    size: tile.isArmed ? 18 : 24
                                    color: tile.modelData.danger
                                        ? ValenPalette.danger
                                        : (tile.selected ? ValenPalette.primary : ValenPalette.text)
                                }
                            }

                            Rectangle {
                                anchors.right: parent.right
                                anchors.top: parent.top
                                width: 22; height: 22; radius: 6
                                color: "#44000000"
                                border.width: 1
                                border.color: ValenPalette.hairline
                                Text {
                                    anchors.centerIn: parent
                                    text: tile.modelData.key
                                    color: ValenPalette.text2
                                    font.family: Type.uiFamily
                                    font.weight: Font.DemiBold
                                    font.pixelSize: 10
                                }
                            }

                            Column {
                                anchors.left: parent.left
                                anchors.right: parent.right
                                anchors.bottom: parent.bottom
                                spacing: 1

                                Text {
                                    text: tile.modelData.label
                                    color: tile.modelData.danger
                                        ? ValenPalette.danger
                                        : ((tile.selected || tile.isArmed) ? ValenPalette.textOnContainer : ValenPalette.text)
                                    font.family: Type.uiFamily
                                    font.weight: Font.DemiBold
                                    font.pixelSize: 13
                                }
                                Text {
                                    visible: tile.isArmed
                                    text: Math.ceil(powerWin.countdownFrac * 3) + "s · tap again"
                                    color: tile.modelData.danger ? ValenPalette.danger : ValenPalette.primary
                                    font.family: Type.uiMediumFamily
                                    font.pixelSize: 10
                                    font.features: Type.tabularFeatures
                                }
                            }
                        }
                    }
                }
            }

            RowLayout {
                visible: powerWin.armedAction.length > 0
                Layout.fillWidth: true
                spacing: 12

                Text {
                    Layout.fillWidth: true
                    text: powerWin.armedLabel + " in " + Math.max(1, Math.ceil(powerWin.countdownFrac * 3)) + "s — press Enter or click again to run now"
                    color: powerWin.armedDanger ? ValenPalette.danger : ValenPalette.primary
                    font.family: Type.uiFamily
                    font.weight: Font.DemiBold
                    font.pixelSize: 12
                    font.features: Type.tabularFeatures
                }

                ValenButton {
                    text: "Cancel"
                    role: "quiet"
                    compactHeight: 34
                    onClicked: powerWin.cancelArmed()
                }
            }
        }
    }

    Item {
        anchors.fill: parent
        visible: powerWin.crtCollapse > 0.01
        z: 999

        Rectangle {
            anchors.fill: parent
            color: "#000000"
            opacity: Math.min(1, powerWin.crtCollapse * 1.4)
        }
        Rectangle {
            anchors.centerIn: parent
            width: parent.width * Math.max(0.02, 1.0 - Math.max(0, (powerWin.crtCollapse - 0.55) / 0.45))
            height: Math.max(2, parent.height * Math.pow(1.0 - powerWin.crtCollapse, 3.0))
            radius: height * 0.5
            color: "#FFFFFF"
            opacity: Math.sin(powerWin.crtCollapse * Math.PI)
        }
    }
}
