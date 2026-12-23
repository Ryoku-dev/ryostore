/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import "../../theme"
import "../../primitives"
import "../../services"

// Authentic Pien Cat Desktop Buddy with pink tooltip_balloon speech bubble (Ref Image 4!)
Item {
    id: pien

    implicitWidth: 280
    implicitHeight: tipBubble.implicitHeight + 66

    WindoseTooltip {
        id: tipBubble
        anchors.top: parent.top
        anchors.left: parent.left
        visible: AmeStateService.pienSpeaking && AmeStateService.pienTip.length > 0
        text: AmeStateService.pienTip
        maxWidth: 268
    }

    Image {
        id: catImg
        anchors.right: parent.right
        anchors.rightMargin: 12
        anchors.bottom: parent.bottom
        width: 56
        height: 56
        source: Qt.resolvedUrl("../../assets/icons/pien_tutorial.png")
        smooth: false
        mipmap: false
        fillMode: Image.PreserveAspectFit

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                var tips = [
                    "p-chan! click ame on the webcam to boost her affection!",
                    "try switching between Ame-chan and KAngel mode with the icon in webcam!",
                    "open JINE to send stickers — ame always reads ur messages!",
                    "check Display Properties in START to apply the classic pastel Windose 20 grid!",
                    "dont forget to rest ur eyes, p-chan~ †BLESS†"
                ];
                var idx = Math.floor(Math.random() * tips.length);
                AmeStateService.pienTip = tips[idx];
                AmeStateService.pienSpeaking = true;
            }
        }
    }
}
