/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import QtQuick.Layouts
import "../../theme"
import "../../primitives"

// Authentic Windose 20 notification card matching tuuti.png (#CDECFD + 4px #4D23CF right/bottom shadow)
Item {
    id: card

    property string appName: ""
    property string summary: ""
    property string body: ""
    property string timeStr: ""
    property string iconSource: ""
    property var actions: []
    property int lifespanMs: 5500

    signal activated()
    signal closed()
    signal dismissed()
    signal actionInvoked(var act)

    implicitWidth: 360
    implicitHeight: Math.max(82, innerCol.implicitHeight + 28)

    Timer {
        interval: card.lifespanMs > 0 ? card.lifespanMs : 5500
        running: card.lifespanMs > 0
        repeat: false
        onTriggered: card.closed()
    }

    // Thick 4px #4D23CF right/bottom border/shadow (tuuti.png signature!)
    Rectangle {
        x: 4
        y: 4
        width: card.width - 4
        height: card.height - 4
        color: WindosePalette.ink
    }

    Rectangle {
        id: box
        x: 0
        y: 0
        width: card.width - 4
        height: card.height - 4
        color: WindosePalette.toastBg
        border.width: 2
        border.color: WindosePalette.ink

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: card.activated()
        }

        RowLayout {
            anchors.fill: parent
            anchors.margins: 10
            spacing: 10

            // Pixel Avatar / Icon Frame
            Rectangle {
                Layout.preferredWidth: 44
                Layout.preferredHeight: 44
                Layout.alignment: Qt.AlignTop
                color: WindosePalette.paper
                border.width: 2
                border.color: WindosePalette.ink

                Image {
                    anchors.fill: parent
                    anchors.margins: 2
                    source: card.iconSource.length > 0 && card.iconSource.indexOf("material:") !== 0
                        ? card.iconSource
                        : Qt.resolvedUrl("../../assets/icons/icon_jine_ame.png")
                    smooth: false
                    fillMode: Image.PreserveAspectFit
                }
            }

            ColumnLayout {
                id: innerCol
                Layout.fillWidth: true
                spacing: 4

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 6

                    Text {
                        Layout.fillWidth: true
                        text: card.summary.length > 0 ? card.summary : (card.appName || "Windose Alert")
                        color: WindosePalette.ink
                        font.family: Typography.pixelBold
                        font.pixelSize: Typography.md
                        font.bold: true
                        elide: Text.ElideRight
                        renderType: Text.NativeRendering
                    }

                    Text {
                        visible: card.timeStr.length > 0
                        text: card.timeStr
                        color: WindosePalette.inkMuted
                        font.family: Typography.pixel
                        font.pixelSize: Typography.xs
                        renderType: Text.NativeRendering
                    }

                    WindoseButton {
                        compact: true
                        implicitWidth: 20
                        implicitHeight: 20
                        horizontalPadding: 2
                        text: "×"
                        fontSize: Typography.xs
                        onClicked: card.dismissed()
                    }
                }

                Text {
                    visible: card.body.length > 0
                    Layout.fillWidth: true
                    text: card.body
                    color: WindosePalette.ink
                    font.family: Typography.pixel
                    font.pixelSize: Typography.sm
                    wrapMode: Text.WordWrap
                    maximumLineCount: 3
                    elide: Text.ElideRight
                    renderType: Text.NativeRendering
                }

                Row {
                    visible: card.actions && card.actions.length > 0
                    spacing: 6
                    Repeater {
                        model: card.actions ? card.actions.slice(0, 3) : []
                        delegate: WindoseButton {
                            required property var modelData
                            compact: true
                            implicitHeight: 24
                            text: String(modelData.text || modelData.label || "Open")
                            fontSize: Typography.xs
                            onClicked: card.actionInvoked(modelData)
                        }
                    }
                }
            }
        }
    }
}
