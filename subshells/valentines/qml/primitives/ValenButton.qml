/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import "../theme"

ValenTap {
    id: root

    property string text: ""
    property string icon: ""
    property string role: "primary"
    property int compactHeight: 44

    radius: Dimens.radiusPill
    implicitHeight: Math.max(Dimens.hitTarget, compactHeight)
    implicitWidth: Math.max(implicitHeight, row.implicitWidth + Dimens.step6 * 1.4)

    baseColor: {
        if (role === "primary") return ValenPalette.primary;
        if (role === "tonal") return ValenPalette.container;
        if (role === "danger") return ValenPalette.withAlpha(ValenPalette.danger, 0.22);
        return ValenPalette.fill;
    }

    readonly property color fgColor: {
        if (role === "primary") return ValenPalette.textOnPrimary;
        if (role === "tonal") return ValenPalette.textOnContainer;
        if (role === "danger") return ValenPalette.danger;
        return ValenPalette.text;
    }

    Row {
        id: row
        anchors.centerIn: parent
        spacing: Dimens.step2

        MaterialIcon {
            visible: root.icon.length > 0
            icon: root.icon
            size: 18
            color: root.fgColor
            anchors.verticalCenter: parent.verticalCenter
        }

        Text {
            visible: root.text.length > 0
            text: root.text
            color: root.fgColor
            font.family: Type.uiFamily
            font.weight: Font.DemiBold
            font.pixelSize: Type.labelLargeSize
            font.letterSpacing: Type.tracking(Type.labelLargeSize, -0.02)
            anchors.verticalCenter: parent.verticalCenter
        }
    }
}
