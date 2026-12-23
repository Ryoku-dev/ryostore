/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import "../theme"

Item {
    id: win

    property string title: "Windose"
    property url iconSource: ""
    property bool active: true
    property bool showShadow: true
    property bool showMinimize: true
    property bool showMaximize: true
    property bool showClose: true
    property bool showStatusBar: true
    property string statusText: ""
    property color contentColor: WindosePalette.paper
    property int contentPadding: 0

    default property alias contentData: contentHost.data
    property alias titleExtras: titleExtrasHost.data

    signal minimizeClicked()
    signal maximizeClicked()
    signal closeClicked()

    readonly property int _sh: (showShadow && active) ? Dimens.shadowOffset : 0
    readonly property int _chromeW: (Dimens.border + Dimens.framePad + Dimens.border) * 2
    readonly property int _chromeH: Dimens.border + Dimens.framePad + Dimens.border
        + Dimens.titleH + Dimens.border + Dimens.sepH + Dimens.border
        + Dimens.border + (showStatusBar ? (Dimens.statusH + Dimens.border) : Dimens.framePad + Dimens.border)

    implicitWidth: 320
    implicitHeight: 220

    // Hard pixel drop shadow (#4D23CF @ 65% alpha, active windows only)
    Rectangle {
        visible: win.showShadow && win.active
        x: Dimens.shadowOffset
        y: Dimens.shadowOffset
        width: frameOuter.width
        height: frameOuter.height
        color: WindosePalette.ink
        opacity: 0.55
    }

    // Main outer 2px #4D23CF bordered box
    Rectangle {
        id: frameOuter
        x: 0
        y: 0
        width: win.width - win._sh
        height: win.height - win._sh
        color: win.active ? WindosePalette.frameActive : WindosePalette.frameInactive
        border.width: Dimens.border
        border.color: WindosePalette.ink

        // Titlebar container (sits inside 4px outer frame)
        Rectangle {
            id: titleBar
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.leftMargin: Dimens.border + Dimens.framePad
            anchors.rightMargin: Dimens.border + Dimens.framePad
            anchors.topMargin: Dimens.border + Dimens.framePad
            height: Dimens.titleH + Dimens.border * 2
            color: win.active ? WindosePalette.titleActive : WindosePalette.titleInactive
            border.width: Dimens.border
            border.color: WindosePalette.ink

            Row {
                anchors.left: parent.left
                anchors.leftMargin: 6
                anchors.verticalCenter: parent.verticalCenter
                spacing: 6

                // Authentic square bullet OR pixel icon
                Item {
                    width: 14
                    height: 14
                    anchors.verticalCenter: parent.verticalCenter

                    Rectangle {
                        visible: String(win.iconSource).length === 0
                        anchors.centerIn: parent
                        width: 10
                        height: 10
                        color: WindosePalette.ink
                    }
                    Image {
                        visible: String(win.iconSource).length > 0
                        anchors.fill: parent
                        source: win.iconSource
                        smooth: false
                        mipmap: false
                        fillMode: Image.PreserveAspectFit
                    }
                }

                Text {
                    text: win.title
                    color: WindosePalette.ink
                    font.family: Typography.pixel
                    font.pixelSize: Typography.md
                    renderType: Text.NativeRendering
                    anchors.verticalCenter: parent.verticalCenter
                    elide: Text.ElideRight
                    width: Math.max(40, titleBar.width - controlsRow.width - 36)
                }
            }

            Row {
                id: controlsRow
                anchors.right: parent.right
                anchors.rightMargin: 4
                anchors.verticalCenter: parent.verticalCenter
                spacing: Dimens.titleBtnGap

                Row {
                    id: titleExtrasHost
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 4
                }

                // Minimize button (_)
                Rectangle {
                    visible: win.showMinimize
                    width: Dimens.titleBtnSize
                    height: Dimens.titleBtnSize
                    color: minMouse.containsMouse ? WindosePalette.taskbarHover : "transparent"
                    border.width: Dimens.border
                    border.color: WindosePalette.ink

                    Rectangle {
                        width: 10
                        height: 2
                        color: WindosePalette.ink
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: 4
                    }
                    MouseArea {
                        id: minMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: win.minimizeClicked()
                    }
                }

                // Maximize button (square)
                Rectangle {
                    visible: win.showMaximize
                    width: Dimens.titleBtnSize
                    height: Dimens.titleBtnSize
                    color: maxMouse.containsMouse ? WindosePalette.taskbarHover : "transparent"
                    border.width: Dimens.border
                    border.color: WindosePalette.ink

                    Rectangle {
                        width: 12
                        height: 12
                        anchors.centerIn: parent
                        color: "transparent"
                        border.width: 2
                        border.color: WindosePalette.ink
                    }
                    MouseArea {
                        id: maxMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: win.maximizeClicked()
                    }
                }

                // Close button (pixel X)
                Rectangle {
                    visible: win.showClose
                    width: Dimens.titleBtnSize
                    height: Dimens.titleBtnSize
                    color: closeMouse.containsMouse ? WindosePalette.statusPill : "transparent"
                    border.width: Dimens.border
                    border.color: WindosePalette.ink

                    Canvas {
                        anchors.fill: parent
                        property color strokeCol: WindosePalette.ink
                        onStrokeColChanged: requestPaint()
                        onPaint: {
                            var ctx = getContext("2d");
                            ctx.clearRect(0, 0, width, height);
                            ctx.fillStyle = strokeCol;
                            // Crisp 2x pixel X matching button_close.png
                            for (var i = 0; i < 6; ++i) {
                                ctx.fillRect(4 + i * 2, 4 + i * 2, 2, 2);
                                ctx.fillRect(14 - i * 2, 4 + i * 2, 2, 2);
                            }
                        }
                    }
                    MouseArea {
                        id: closeMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: win.closeClicked()
                    }
                }
            }
        }

        // Content area box (below 4px inner cyan separator)
        Rectangle {
            id: contentBox
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: titleBar.bottom
            anchors.bottom: parent.bottom
            anchors.leftMargin: Dimens.border + Dimens.framePad
            anchors.rightMargin: Dimens.border + Dimens.framePad
            anchors.topMargin: Dimens.sepH
            anchors.bottomMargin: win.showStatusBar
                ? (Dimens.border + Dimens.statusH)
                : (Dimens.border + Dimens.framePad)
            color: win.contentColor
            border.width: Dimens.border
            border.color: WindosePalette.ink
            clip: true

            Item {
                id: contentHost
                anchors.fill: parent
                anchors.margins: Dimens.border + win.contentPadding
            }
        }

        // Iconic Windose 20 bottom status bar: pink pill + 3 hollow 7x7 pixel squares
        Item {
            visible: win.showStatusBar
            z: 5
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            height: Dimens.statusH + Dimens.border + 2

            // Pink status pill (38x11px bordered in 2px #4D23CF, flush on bottom border)
            Rectangle {
                id: pinkPill
                x: Dimens.border + Dimens.framePad
                anchors.bottom: parent.bottom
                width: 38
                height: 11
                color: WindosePalette.statusPill
                border.width: Dimens.border
                border.color: WindosePalette.ink
            }

            // Three iconic 7x7 hollow pixel squares
            Row {
                anchors.left: pinkPill.right
                anchors.leftMargin: 3
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 4
                spacing: 2

                Repeater {
                    model: 3
                    Rectangle {
                        width: 7
                        height: 7
                        color: WindosePalette.frameActive
                        border.width: 2
                        border.color: WindosePalette.ink
                    }
                }
            }

            // Optional status text on right of bottom cyan strip
            Text {
                visible: win.statusText.length > 0
                anchors.left: pinkPill.right
                anchors.leftMargin: 34
                anchors.right: parent.right
                anchors.rightMargin: 8
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: -1
                horizontalAlignment: Text.AlignRight
                elide: Text.ElideRight
                text: win.statusText
                color: WindosePalette.ink
                font.family: Typography.pixel
                font.pixelSize: Typography.xs
                renderType: Text.NativeRendering
            }
        }
    }
}
