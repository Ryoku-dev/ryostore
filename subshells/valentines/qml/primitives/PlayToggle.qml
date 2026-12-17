/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import "../theme"

ValenTap {
    id: root

    property bool playing: false
    property bool loading: false
    property bool filledCircle: false
    property int iconSize: 26

    implicitWidth: Math.max(Dimens.hitTarget, iconSize + 18)
    implicitHeight: implicitWidth
    radius: Dimens.radiusPill
    baseColor: filledCircle ? ValenPalette.primary : "transparent"

    readonly property color glyphColor: filledCircle ? ValenPalette.textOnPrimary : ValenPalette.text

    LiquidWait {
        anchors.centerIn: parent
        visible: root.loading
        running: root.loading
        width: root.iconSize
        height: root.iconSize
        ink: root.glyphColor
    }

    Item {
        anchors.fill: parent
        visible: !root.loading

        MaterialIcon {
            anchors.centerIn: parent
            icon: "play_arrow"
            filled: true
            size: root.iconSize
            color: root.glyphColor
            opacity: root.playing ? 0.0 : 1.0
            scale: root.playing ? 0.4 : 1.0
            rotation: root.playing ? 90 : 0

            Behavior on opacity { NumberAnimation { duration: Motion.morphMs; easing.type: Easing.BezierSpline; easing.bezierCurve: Motion.curveStandard } }
            Behavior on scale { NumberAnimation { duration: Motion.morphMs; easing.type: Easing.BezierSpline; easing.bezierCurve: Motion.curveStandard } }
            Behavior on rotation { NumberAnimation { duration: Motion.morphMs; easing.type: Easing.BezierSpline; easing.bezierCurve: Motion.curveStandard } }
        }

        MaterialIcon {
            anchors.centerIn: parent
            icon: "pause"
            filled: true
            size: root.iconSize
            color: root.glyphColor
            opacity: root.playing ? 1.0 : 0.0
            scale: root.playing ? 1.0 : 0.4
            rotation: root.playing ? 0 : -90

            Behavior on opacity { NumberAnimation { duration: Motion.morphMs; easing.type: Easing.BezierSpline; easing.bezierCurve: Motion.curveStandard } }
            Behavior on scale { NumberAnimation { duration: Motion.morphMs; easing.type: Easing.BezierSpline; easing.bezierCurve: Motion.curveStandard } }
            Behavior on rotation { NumberAnimation { duration: Motion.morphMs; easing.type: Easing.BezierSpline; easing.bezierCurve: Motion.curveStandard } }
        }
    }
}
