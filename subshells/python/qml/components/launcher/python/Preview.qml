
pragma ComponentBehavior: Bound

import QtQuick
import shell.barkit as HyperionShape
import shell.services as Ryoku
import QtQuick.Layouts
import Ryoku.Ui
import Ryoku.Ui.Singletons

Item {
    id: root

    property var settings: ({})
    signal editRequested(string key, var value)

    implicitWidth: 720
    implicitHeight: 250

    readonly property color bg: Ryoku.Theme.surfaceContainerLowest
    readonly property color pill: Ryoku.Theme.surfaceContainer
    readonly property color pillHi: Ryoku.Theme.surfaceContainerHigh
    readonly property color accent: Ryoku.Theme.primary
    readonly property color ink: Ryoku.Theme.onSurface
    readonly property color dim: Ryoku.Theme.onSurfaceVariant

    Rectangle {
        anchors.fill: parent
        color: Ryoku.Theme.surface
    }

    // the bar strip the pill attaches under
    HyperionShape.StyleRect {
        id: bar
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.margins: Tokens.s4
        height: 26
        radius: Ryoku.Theme.designRadius(13, Ryoku.Theme.cuts.mid)
        color: root.bg

        Row {
            anchors.left: parent.left
            anchors.leftMargin: 10
            anchors.verticalCenter: parent.verticalCenter
            spacing: 5
            Repeater {
                model: 5
                HyperionShape.StyleRect {
                    required property int index
                    width: index === 0 ? 18 : 9
                    height: 9
                    radius: Ryoku.Theme.designRadius(5, Ryoku.Theme.cuts.small)
                    color: index === 0 ? root.accent : root.pillHi
                }
            }
        }
        Text {
            anchors.right: parent.right
            anchors.rightMargin: 10
            anchors.verticalCenter: parent.verticalCenter
            text: "21:26"
            color: root.ink
            font.family: Tokens.mono
            font.pixelSize: Tokens.fSmall
        }
    }

    // the launcher pill, docked under the bar's left edge
    HyperionShape.StyleRect {
        id: pill
        anchors.top: bar.bottom
        anchors.topMargin: 4
        anchors.left: bar.left
        anchors.leftMargin: Tokens.s6
        width: 300
        height: 150
        radius: Ryoku.Theme.designRadius(16, Ryoku.Theme.cuts.mid)
        color: root.bg
        border.color: Qt.alpha(root.pillHi, 0.6)
        border.width: 1

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 10
            spacing: 6

            RowLayout {
                Layout.fillWidth: true
                spacing: 6
                HyperionShape.StyleRect {
                    Layout.preferredWidth: 44
                    Layout.preferredHeight: 20
                    radius: Ryoku.Theme.designRadius(10, Ryoku.Theme.cuts.small)
                    color: root.pill
                    Text {
                        anchors.centerIn: parent
                        text: "Apps"
                        color: root.accent
                        font.family: Tokens.ui
                        font.pixelSize: 9
                        font.bold: true
                    }
                }
                HyperionShape.StyleRect {
                    Layout.preferredWidth: 44
                    Layout.preferredHeight: 20
                    radius: Ryoku.Theme.designRadius(10, Ryoku.Theme.cuts.small)
                    color: "transparent"
                    border.color: root.pillHi
                    border.width: 1
                    Text {
                        anchors.centerIn: parent
                        text: "Files"
                        color: root.dim
                        font.family: Tokens.ui
                        font.pixelSize: 9
                    }
                }
                Item { Layout.fillWidth: true }
            }

            HyperionShape.StyleRect {
                Layout.fillWidth: true
                Layout.preferredHeight: 22
                radius: Ryoku.Theme.designRadius(8, Ryoku.Theme.cuts.small)
                color: root.pill
                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 8
                    spacing: 5
                    Text {
                        text: "⌕"
                        color: root.dim
                        font.pixelSize: 11
                    }
                    Text {
                        Layout.fillWidth: true
                        text: "firefox"
                        color: root.ink
                        font.family: Tokens.ui
                        font.pixelSize: 10
                    }
                }
            }

            Repeater {
                model: [
                    { name: "Firefox", desc: "Web Browser" },
                    { name: "Files", desc: "File Manager" }
                ]
                delegate: HyperionShape.StyleRect {
                    required property int index
                    required property var modelData
                    Layout.fillWidth: true
                    Layout.preferredHeight: 26
                    radius: Ryoku.Theme.designRadius(8, Ryoku.Theme.cuts.small)
                    color: index === 0 ? Qt.alpha(root.accent, 0.16) : "transparent"
                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 8
                        anchors.rightMargin: 8
                        spacing: 7
                        HyperionShape.StyleRect {
                            Layout.preferredWidth: 14
                            Layout.preferredHeight: 14
                            radius: Ryoku.Theme.designRadius(4, Ryoku.Theme.cuts.small)
                            color: index === 0 ? root.accent : root.pillHi
                        }
                        Text {
                            text: modelData.name
                            color: root.ink
                            font.family: Tokens.ui
                            font.pixelSize: 10
                            font.bold: index === 0
                        }
                        Text {
                            Layout.fillWidth: true
                            text: modelData.desc
                            color: root.dim
                            font.family: Tokens.ui
                            font.pixelSize: 8
                            elide: Text.ElideRight
                        }
                    }
                }
            }
        }
    }
}
