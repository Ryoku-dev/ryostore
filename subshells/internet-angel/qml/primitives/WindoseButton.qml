/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import "../theme"

Item {
    id: btn

    property string text: ""
    property url iconSource: ""
    property int iconSize: 18
    property bool active: false
    property bool sunken: false
    property bool enabled: true
    property bool compact: false
    property bool showBullet: false
    property int badgeCount: 0
    property int fontSize: Typography.md
    property bool bold: false
    property int horizontalPadding: compact ? 8 : 12

    signal clicked()
    signal rightClicked()

    readonly property bool isPressed: enabled && (mouse.pressed || sunken || active)
    readonly property bool isHovered: enabled && mouse.containsMouse

    implicitWidth: Math.max(compact ? 30 : 64, contentRow.implicitWidth + horizontalPadding * 2 + 4)
    implicitHeight: compact ? 28 : 34

    // Base button fill
    Rectangle {
        anchors.fill: parent
        color: !btn.enabled ? WindosePalette.disabledFace
            : (btn.active ? WindosePalette.taskbarActiveTab
            : (btn.isHovered ? WindosePalette.taskbarHover : WindosePalette.taskbarFace))

        // Crisp 2px pixel bevel (top & left)
        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            height: 2
            color: !btn.enabled ? WindosePalette.disabledLight
                : (btn.isPressed ? WindosePalette.bevelDark : WindosePalette.bevelLight)
        }
        Rectangle {
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            width: 2
            color: !btn.enabled ? WindosePalette.disabledLight
                : (btn.isPressed ? WindosePalette.bevelDark : WindosePalette.bevelLight)
        }

        // Crisp 2px pixel bevel (bottom & right)
        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            height: 2
            color: !btn.enabled ? WindosePalette.bevelSoft
                : (btn.isPressed ? WindosePalette.bevelLight : WindosePalette.bevelDark)
        }
        Rectangle {
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            width: 2
            color: !btn.enabled ? WindosePalette.bevelSoft
                : (btn.isPressed ? WindosePalette.bevelLight : WindosePalette.bevelDark)
        }

        // Hover / active outer indigo focus ring
        Rectangle {
            visible: btn.isHovered || btn.active
            anchors.fill: parent
            color: "transparent"
            border.width: 2
            border.color: WindosePalette.ink
        }
    }

    Item {
        id: clipHost
        anchors.fill: parent
        anchors.leftMargin: btn.horizontalPadding
        anchors.rightMargin: btn.horizontalPadding
        anchors.topMargin: 2
        anchors.bottomMargin: 2
        clip: true

        Row {
            id: contentRow
            anchors.centerIn: parent
            anchors.horizontalCenterOffset: btn.isPressed ? 1 : 0
            anchors.verticalCenterOffset: btn.isPressed ? 1 : 0
            width: Math.min(implicitWidth, clipHost.width)
            spacing: 6

            Rectangle {
                id: bulletBox
                visible: btn.showBullet
                width: 10
                height: 10
                color: WindosePalette.ink
                anchors.verticalCenter: parent.verticalCenter
            }

            Image {
                id: iconImg
                visible: String(btn.iconSource).length > 0
                source: btn.iconSource
                width: btn.iconSize
                height: btn.iconSize
                smooth: false
                mipmap: false
                fillMode: Image.PreserveAspectFit
                anchors.verticalCenter: parent.verticalCenter
            }

            Text {
                visible: btn.text.length > 0
                width: {
                    var reserved = (btn.showBullet ? (bulletBox.width + 6) : 0)
                        + (String(btn.iconSource).length > 0 ? (btn.iconSize + 6) : 0);
                    return Math.max(12, Math.min(implicitWidth, clipHost.width - reserved));
                }
                text: btn.text
                color: btn.enabled ? WindosePalette.ink : WindosePalette.inkMuted
                font.family: btn.bold ? Typography.pixelBold : Typography.pixel
                font.pixelSize: btn.fontSize
                font.bold: btn.bold
                renderType: Text.NativeRendering
                anchors.verticalCenter: parent.verticalCenter
                elide: Text.ElideRight
                maximumLineCount: 1
            }
        }
    }

    // Yellow unread badge (#FAFF8D with #4D23CF border)
    Rectangle {
        visible: btn.badgeCount > 0
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.rightMargin: -4
        anchors.topMargin: -4
        width: Math.max(16, badgeTxt.implicitWidth + 6)
        height: 16
        color: WindosePalette.badgeAlert
        border.width: 2
        border.color: WindosePalette.badgeInk

        Text {
            id: badgeTxt
            anchors.centerIn: parent
            text: btn.badgeCount > 99 ? "99" : String(btn.badgeCount)
            color: WindosePalette.badgeInk
            font.family: Typography.pixelBold
            font.pixelSize: 10
            renderType: Text.NativeRendering
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        enabled: btn.enabled
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        cursorShape: Qt.PointingHandCursor
        onClicked: function(ev) {
            if (ev.button === Qt.RightButton) btn.rightClicked();
            else btn.clicked();
        }
    }
}
