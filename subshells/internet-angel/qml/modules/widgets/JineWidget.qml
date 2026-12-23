/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import QtQuick.Layouts
import "../../theme"
import "../../primitives"
import "../../services"

// Authentic Windose 20 JINE Chat + Notification Feed + 8-Sticker Reply Tray
WindoseWindow {
    id: jine

    property bool closable: false
    property string drawerTab: "stickers" // "stickers" | "actions"
    signal closeWindowRequested()

    title: "JINE"
    showMinimize: false
    showMaximize: false
    showClose: closable
    contentColor: WindosePalette.jineBg
    statusText: AmeStateService.chatMessageCount + " msgs · Online"

    implicitWidth: 348
    implicitHeight: 452
    onCloseClicked: jine.closeWindowRequested()

    Item {
        anchors.fill: parent

        // Authentic JINEBG.png pink pixel-cloud wallpaper
        Image {
            anchors.fill: parent
            source: Qt.resolvedUrl("../../assets/backgrounds/JINEBG.png")
            smooth: false
            fillMode: Image.Tile
            opacity: WindosePalette.isWallpaperMode ? 0.32 : (WindosePalette.isDarkMode ? 0.25 : 0.92)
        }

        ColumnLayout {
            anchors.fill: parent
            spacing: 0

            // Message feed
            ListView {
                id: msgList
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.margins: 8
                spacing: 8
                clip: true
                model: AmeStateService.jineMessages
                onCountChanged: Qt.callLater(function() { msgList.positionViewAtEnd(); })

                delegate: Item {
                    required property var modelData
                    width: msgList.width
                    height: {
                        if (modelData.sender === "date") return 24;
                        if (modelData.sticker && modelData.sticker.length > 0) return 66;
                        return Math.max(38, bubbleTxt.implicitHeight + 18);
                    }

                    // Centered date pill (JINE_date.png style)
                    Rectangle {
                        visible: modelData.sender === "date"
                        anchors.centerIn: parent
                        width: 112
                        height: 18
                        color: WindosePalette.paper
                        border.width: 2
                        border.color: WindosePalette.ink
                        Text {
                            anchors.centerIn: parent
                            text: modelData.text
                            color: WindosePalette.ink
                            font.family: Typography.pixel
                            font.pixelSize: Typography.xs
                            renderType: Text.NativeRendering
                        }
                    }

                    // Ame / System Notification Incoming Bubble (Left)
                    Row {
                        visible: modelData.sender === "ame" || modelData.sender === "notif"
                        anchors.left: parent.left
                        spacing: 6

                        Rectangle {
                            width: 32
                            height: 32
                            color: WindosePalette.paper
                            border.width: 2
                            border.color: WindosePalette.ink
                            Image {
                                anchors.fill: parent
                                anchors.margins: 2
                                source: modelData.sender === "notif"
                                    ? Qt.resolvedUrl("../../assets/icons/Badge.png")
                                    : Qt.resolvedUrl("../../assets/icons/icon_jine_ame.png")
                                smooth: false
                                fillMode: Image.PreserveAspectFit
                            }
                        }

                        Rectangle {
                            width: Math.min(msgList.width - 52, bubbleTxt.implicitWidth + 18)
                            height: Math.max(34, bubbleTxt.implicitHeight + 14)
                            color: modelData.sender === "notif" ? WindosePalette.badgeAlert : WindosePalette.jineBubbleAme
                            border.width: 2
                            border.color: WindosePalette.ink

                            Text {
                                id: bubbleTxt
                                anchors.fill: parent
                                anchors.margins: 7
                                text: modelData.text
                                color: WindosePalette.ink
                                font.family: Typography.pixel
                                font.pixelSize: Typography.sm
                                wrapMode: Text.WordWrap
                                renderType: Text.NativeRendering
                            }
                        }
                    }

                    // User (P-chan) Outgoing Bubble or Sticker (Right)
                    Row {
                        visible: modelData.sender === "user"
                        anchors.right: parent.right
                        spacing: 6

                        Text {
                            text: "Read\n" + modelData.time
                            color: WindosePalette.paper
                            font.family: Typography.pixel
                            font.pixelSize: 9
                            horizontalAlignment: Text.AlignRight
                            anchors.bottom: parent.bottom
                            renderType: Text.NativeRendering
                        }

                        // Text bubble (#6CE26C matching Ref Image 1!)
                        Rectangle {
                            visible: !modelData.sticker || modelData.sticker.length === 0
                            width: Math.min(msgList.width - 78, userTxt.implicitWidth + 18)
                            height: Math.max(32, userTxt.implicitHeight + 14)
                            color: WindosePalette.jineBubbleUser
                            border.width: 2
                            border.color: WindosePalette.ink

                            Text {
                                id: userTxt
                                anchors.fill: parent
                                anchors.margins: 7
                                text: modelData.text
                                color: "#160A3C"
                                font.family: Typography.pixel
                                font.pixelSize: Typography.sm
                                wrapMode: Text.WordWrap
                                renderType: Text.NativeRendering
                            }
                        }

                        // Authentic 56x56 JINE Sticker
                        Image {
                            visible: !!modelData.sticker && modelData.sticker.length > 0
                            width: 60
                            height: 60
                            source: modelData.sticker
                                ? Qt.resolvedUrl("../../assets/stickers/" + modelData.sticker + ".png") : ""
                            smooth: false
                            fillMode: Image.PreserveAspectFit
                        }
                    }
                }
            }

            // Interactive Clickable Reply Choice Bubbles (exact Ref Image 4 mechanic!)
            Column {
                visible: AmeStateService.activeChoices && AmeStateService.activeChoices.length > 0
                Layout.fillWidth: true
                Layout.leftMargin: 8
                Layout.rightMargin: 8
                Layout.bottomMargin: 6
                spacing: 4

                Repeater {
                    model: AmeStateService.activeChoices
                    delegate: Item {
                        required property var modelData
                        width: parent.width
                        height: choiceBox.implicitHeight

                        Rectangle {
                            id: choiceBox
                            anchors.right: parent.right
                            width: Math.min(parent.width - 24, choiceTxt.implicitWidth + 20)
                            implicitHeight: choiceTxt.implicitHeight + 12
                            color: choiceMouse.containsMouse ? WindosePalette.jineBubbleUser : WindosePalette.jineBubbleChoice
                            border.width: 2
                            border.color: WindosePalette.ink

                            Text {
                                id: choiceTxt
                                anchors.centerIn: parent
                                text: modelData.label
                                color: choiceMouse.containsMouse ? "#160A3C" : WindosePalette.ink
                                font.family: Typography.pixelBold
                                font.pixelSize: Typography.sm
                                font.bold: true
                                renderType: Text.NativeRendering
                            }

                            MouseArea {
                                id: choiceMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: AmeStateService.pickChoice(modelData)
                            }
                        }
                    }
                }
            }

            // Bottom Sticker & Activity Drawer (exact Ref Image 3 layout + Actions tab!)
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 186
                color: WindosePalette.jineBubbleChoice
                border.width: 2
                border.color: WindosePalette.ink

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 6
                    spacing: 5

                    // Drawer mode tabs: Stickers | Activities | New Prompt
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 4

                        WindoseButton {
                            Layout.fillWidth: true
                            compact: true
                            implicitHeight: 22
                            text: "Stickers"
                            fontSize: 10
                            active: jine.drawerTab === "stickers"
                            bold: jine.drawerTab === "stickers"
                            onClicked: jine.drawerTab = "stickers"
                        }
                        WindoseButton {
                            Layout.fillWidth: true
                            compact: true
                            implicitHeight: 22
                            text: "Actions"
                            fontSize: 10
                            active: jine.drawerTab === "actions"
                            bold: jine.drawerTab === "actions"
                            onClicked: jine.drawerTab = "actions"
                        }
                        WindoseButton {
                            compact: true
                            implicitHeight: 22
                            text: "Chat!"
                            fontSize: 10
                            bold: true
                            onClicked: AmeStateService.startNewPrompt()
                        }
                    }

                    // Tab 1: 8 Iconic NSO Stickers
                    GridLayout {
                        visible: jine.drawerTab === "stickers"
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        columns: 4
                        columnSpacing: 4
                        rowSpacing: 4

                        Repeater {
                            model: AmeStateService.stickers
                            delegate: Rectangle {
                                required property var modelData
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                color: stMouse.containsMouse ? WindosePalette.titleActive : "#55FFF8FF"
                                border.width: stMouse.containsMouse ? 2 : 1
                                border.color: stMouse.containsMouse ? WindosePalette.ink : WindosePalette.bevelDark

                                Image {
                                    anchors.centerIn: parent
                                    width: 44
                                    height: 44
                                    source: Qt.resolvedUrl("../../assets/stickers/" + modelData.key + ".png")
                                    smooth: false
                                    fillMode: Image.PreserveAspectFit
                                }

                                MouseArea {
                                    id: stMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: AmeStateService.sendSticker(modelData)
                                }
                            }
                        }
                    }

                    // Tab 2: Direct Ame / KAngel Interactions
                    GridLayout {
                        visible: jine.drawerTab === "actions"
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        columns: 2
                        columnSpacing: 5
                        rowSpacing: 5

                        WindoseButton {
                            Layout.fillWidth: true; Layout.fillHeight: true; compact: true
                            text: "♡ Headpat"; fontSize: Typography.xs; bold: true
                            onClicked: AmeStateService.performActivity("pat")
                        }
                        WindoseButton {
                            Layout.fillWidth: true; Layout.fillHeight: true; compact: true
                            text: "♪ Music Vibe"; fontSize: Typography.xs
                            onClicked: AmeStateService.performActivity("music")
                        }
                        WindoseButton {
                            Layout.fillWidth: true; Layout.fillHeight: true; compact: true
                            text: "Game Time"; fontSize: Typography.xs
                            onClicked: AmeStateService.performActivity("game")
                        }
                        WindoseButton {
                            Layout.fillWidth: true; Layout.fillHeight: true; compact: true
                            text: "Read Comic"; fontSize: Typography.xs
                            onClicked: AmeStateService.performActivity("comic")
                        }
                        WindoseButton {
                            Layout.fillWidth: true; Layout.fillHeight: true; compact: true
                            text: "Handspinner"; fontSize: Typography.xs
                            onClicked: AmeStateService.performActivity("fidget")
                        }
                        WindoseButton {
                            Layout.fillWidth: true; Layout.fillHeight: true; compact: true
                            text: AmeStateService.isKAngel ? "Ame Mode" : "† KAngel LIVE"; fontSize: Typography.xs; bold: true
                            onClicked: AmeStateService.performActivity("kangel")
                        }
                    }

                    // Quick chat input bar
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 4

                        WindoseInput {
                            id: replyField
                            Layout.fillWidth: true
                            implicitHeight: 28
                            fontSize: Typography.sm
                            placeholderText: "Reply to Ame-chan..."
                            onAccepted: {
                                AmeStateService.sendUserText(replyField.text);
                                replyField.clearText();
                            }
                        }

                        WindoseButton {
                            compact: true
                            implicitHeight: 28
                            text: "Send"
                            fontSize: Typography.xs
                            bold: true
                            onClicked: {
                                AmeStateService.sendUserText(replyField.text);
                                replyField.clearText();
                            }
                        }
                    }
                }
            }
        }
    }
}
