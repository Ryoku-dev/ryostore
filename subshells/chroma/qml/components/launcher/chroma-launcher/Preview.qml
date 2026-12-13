import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import shell.services as Platform

// Hub preview of CHROMA's launcher: the spotlight card as ChromaLauncher draws
// it (search row, two results, footer), in Ryoku's palette roles the way
// ChromaShell maps them. Visual only: no settings store, nothing launches.
Rectangle {
    id: root

    readonly property string face: Platform.Theme.designFont("JetBrainsMono Nerd Font")
    readonly property color accent: Platform.Theme.primary
    readonly property var rows: [
        { name: "Terminal", detail: "TERMINAL EMULATOR", icon: "utilities-terminal" },
        { name: "Files", detail: "FILE MANAGER", icon: "system-file-manager" }
    ]

    implicitWidth: 720
    implicitHeight: 250
    color: Platform.Theme.surfaceContainerLow
    radius: Platform.Theme.cuts.large
    border.width: 1
    border.color: accent
    clip: true

    Rectangle {
        anchors { left: parent.left; top: parent.top; bottom: parent.bottom }
        width: 5
        color: root.accent
    }

    ColumnLayout {
        anchors { fill: parent; leftMargin: 18; rightMargin: 14; topMargin: 4; bottomMargin: 4 }
        spacing: 0

        RowLayout {
            Layout.fillWidth: true
            Layout.preferredHeight: 73
            spacing: 14

            Text {
                text: "⌕"
                color: root.accent
                font.pixelSize: 27
                font.weight: Font.Black
            }

            Text {
                Layout.fillWidth: true
                text: "Search applications…"
                color: Platform.Theme.outline
                font.family: root.face
                font.pixelSize: 16
                font.weight: Font.Medium
            }

            Rectangle {
                width: 52
                height: 28
                radius: Platform.Theme.cuts.small
                color: Platform.Theme.surfaceContainer
                border.width: 1
                border.color: Platform.Theme.outlineVariant

                Text {
                    anchors.centerIn: parent
                    text: "ESC"
                    color: Platform.Theme.onSurfaceVariant
                    font.family: root.face
                    font.pixelSize: 9
                    font.weight: Font.Black
                    font.letterSpacing: 1
                }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 1
            color: Platform.Theme.surfaceContainerHighest
        }

        Repeater {
            model: root.rows

            Rectangle {
                id: row

                required property var modelData
                required property int index
                readonly property bool selected: index === 0

                Layout.fillWidth: true
                Layout.preferredHeight: 56
                radius: Platform.Theme.cuts.small
                color: selected ? Platform.Theme.error : "transparent"

                RowLayout {
                    anchors { fill: parent; leftMargin: 10; rightMargin: 12 }
                    spacing: 12

                    Rectangle {
                        Layout.preferredWidth: 40
                        Layout.preferredHeight: 40
                        radius: Platform.Theme.cuts.small
                        color: row.selected ? Platform.Theme.ink(Platform.Theme.primary, 4.5) : Platform.Theme.surfaceContainer

                        IconImage {
                            anchors.centerIn: parent
                            implicitSize: 28
                            asynchronous: true
                            source: Quickshell.iconPath(row.modelData.icon, "application-x-executable")
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 1

                        Text {
                            Layout.fillWidth: true
                            text: row.modelData.name
                            color: row.selected ? Platform.Theme.onError : Platform.Theme.onSurface
                            font.family: root.face
                            font.pixelSize: 13
                            font.weight: Font.Black
                            elide: Text.ElideRight
                        }

                        Text {
                            Layout.fillWidth: true
                            text: row.modelData.detail
                            color: row.selected ? Platform.Theme.onError : Platform.Theme.onSurfaceVariant
                            font.family: root.face
                            font.pixelSize: 8
                            font.weight: Font.Bold
                            font.letterSpacing: 1
                            elide: Text.ElideRight
                        }
                    }

                    Text {
                        text: row.selected ? "↵" : ""
                        color: Platform.Theme.onError
                        font.pixelSize: 18
                        font.weight: Font.Black
                    }
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.preferredHeight: 27

            Text {
                text: "2 FAVOURITES"
                color: Platform.Theme.outline
                font.family: root.face
                font.pixelSize: 8
                font.weight: Font.Black
                font.letterSpacing: 1.2
            }

            Item { Layout.fillWidth: true }

            Text {
                text: "↑↓ NAVIGATE   ↵ OPEN"
                color: Platform.Theme.outline
                font.family: root.face
                font.pixelSize: 8
                font.weight: Font.Black
                font.letterSpacing: 1
            }
        }
    }
}
