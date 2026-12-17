/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import QtQuick.Layouts
import "../../theme"
import "../../primitives"
import "../../services"

Item {
    id: root

    property var targetScreen: Runtime.targetScreen
    property string kind: Runtime.osdKind
    property real value: Runtime.osdValue
    property bool muted: Runtime.osdMuted
    property string label: Runtime.osdLabel
    property bool shown: Runtime.osdVisible

    implicitWidth: 288
    implicitHeight: 54

    ValenBackdrop {
        id: osdBackdrop
        targetScreen: root.targetScreen
        needed: root.visible && (root.shown || bloomSpring.value > 0.05) && Settings.glassBlur && !Motion.reducedMotion
    }

    ValenSpring {
        id: bloomSpring
        stiffness: Motion.springBloom.stiffness
        dampingRatio: Motion.springBloom.dampingRatio
        target: root.shown ? 1.0 : 0.0
        Component.onCompleted: snapTo(root.shown ? 1.0 : 0.0)
    }

    ValenSpring {
        id: muteShake
        stiffness: Motion.springJelly.stiffness
        dampingRatio: Motion.springJelly.dampingRatio
        target: 0.0
    }
    onMutedChanged: {
        if (muted && shown && !Motion.reducedMotion) muteShake.impulse(-9, 0.0, 260);
    }

    readonly property string iconName: {
        if (kind === "brightness") return "light_mode";
        if (kind === "mic") return muted ? "mic_off" : "mic";
        if (kind === "media") return "music_note";
        if (muted || value <= 0.001) return "volume_off";
        if (value < 0.35) return "volume_down";
        return "volume_up";
    }

    GlassSurface {
        anchors.centerIn: parent
        width: Math.max(54, root.implicitWidth * Math.max(0.18, bloomSpring.value))
        height: root.implicitHeight
        opacity: Math.max(0, Math.min(1, bloomSpring.value * 1.4))
        radius: Dimens.radiusPill
        backdrop: osdBackdrop
        screenX: Math.max(0, (osdBackdrop.screenW - width) * 0.5)
        screenY: Math.max(0, osdBackdrop.screenH - height - 92)
        blurRadius: Math.max(10, Settings.glassBlurRadius)
        tintStrength: Math.min(0.42, Settings.glassTint + 0.06)
        rimStrength: Settings.glassRim
        magnifyMul: 0.75
        transform: Translate { x: muteShake.value }

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: Dimens.step4
            anchors.rightMargin: Dimens.step4
            spacing: Dimens.step3
            opacity: Math.max(0, Math.min(1, (bloomSpring.value - 0.35) / 0.45))

            MaterialIcon {
                icon: root.iconName
                size: 21
                color: root.muted ? ValenPalette.text3 : ValenPalette.primary
            }

            PaintRail {
                Layout.fillWidth: true
                interactive: false
                value: root.muted ? 0.0 : root.value
                restThickness: 6
                activeThickness: 6
                ink: root.muted ? ValenPalette.text3 : ValenPalette.primary
            }

            Text {
                Layout.preferredWidth: 44
                horizontalAlignment: Text.AlignRight
                text: root.label.length > 0 ? root.label : (root.muted ? "Mute" : Math.round(root.value * 100) + "%")
                color: root.muted ? ValenPalette.text3 : ValenPalette.text
                font.family: Type.uiFamily
                font.weight: Font.DemiBold
                font.pixelSize: 13
                font.features: Type.tabularFeatures
            }
        }
    }
}
