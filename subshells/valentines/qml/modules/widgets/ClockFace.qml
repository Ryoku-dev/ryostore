/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import "../../theme"
import "../../primitives"
import "../../services"

GlassSurface {
    id: root
    implicitWidth: 260
    implicitHeight: 146
    radius: Dimens.radiusCard
    blurEnabled: Settings.glassBlur

    property string timeStr: ""
    property string dateStr: ""

    function _update() {
        var now = new Date();
        var hh = now.getHours();
        var mm = now.getMinutes();
        timeStr = (hh < 10 ? "0" + hh : hh) + ":" + (mm < 10 ? "0" + mm : mm);
        var days = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"];
        var months = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];
        dateStr = days[now.getDay()] + " · " + now.getDate() + " " + months[now.getMonth()];
    }

    Timer {
        interval: 15000
        running: root.visible
        repeat: true
        triggeredOnStart: true
        onTriggered: root._update()
    }

    Column {
        anchors.centerIn: parent
        spacing: 2

        Text {
            text: root.timeStr
            color: ValenPalette.text
            font.family: Type.displayFamily
            font.weight: Font.DemiBold
            font.pixelSize: 54
            font.letterSpacing: Type.tracking(54, -0.04)
            font.features: Type.tabularFeatures
            anchors.horizontalCenter: parent.horizontalCenter
        }

        MarkerLine {
            width: 140
            height: 14
            anchors.horizontalCenter: parent.horizontalCenter
        }

        Text {
            text: root.dateStr
            color: ValenPalette.text2
            font.family: Type.uiMediumFamily
            font.weight: Font.Medium
            font.pixelSize: Type.bodyMediumSize
            anchors.horizontalCenter: parent.horizontalCenter
        }
    }
}
