import QtQuick
import ".."
import "../Singletons"
import "app.js" as App

Item {
    id: root
    property real s: App.shell ? App.shell.s : 1
    implicitHeight: 148 * s
    Column {
        width: parent.width
        spacing: 8 * root.s
        Text {
            text: "PREVIEW"
            color: Theme.textFaint
            font.family: Theme.font
            font.pixelSize: 11 * root.s
            font.weight: Font.DemiBold
            leftPadding: 12 * root.s
        }
        Row {
            width: parent.width
            spacing: 12 * root.s
            Repeater {
                model: ["Idle", "Hover"]
                Item {
                    id: example
                    required property string modelData
                    width: (parent.width - 12 * root.s) / 2
                    height: 110 * root.s
                    Rectangle {
                        anchors.fill: parent
                        radius: 9 * root.s
                        color: Theme.frameBg
                        border.color: Theme.frameBorder
                    }
                    Text {
                        x: 12 * root.s
                        y: 10 * root.s
                        text: example.modelData
                        color: Theme.textFaint
                        font.family: Theme.font
                        font.pixelSize: 11 * root.s
                    }
                    Item {
                        anchors.fill: parent
                        anchors.topMargin: 28 * root.s
                        clip: true
                        Rectangle {
                            anchors.centerIn: parent
                            width: Math.max((example.modelData === "Idle" ? Flags.idleWidth : 0) * root.s * 0.8, preview.implicitWidth + 36 * root.s * 0.8)
                            height: (example.modelData === "Idle" ? Flags.pillHeight : 58) * root.s * 0.8
                            scale: Math.min(1, Math.max(0, parent.width - 20 * root.s) / Math.max(1, width))
                            radius: Math.min(Flags.pillRounding, Flags.pillHeight / 2) * root.s * 0.8
                            color: Qt.alpha(Theme.cardTop, Flags.pillOpacity)
                            border.color: Theme.border
                            ModuleRow {
                                id: preview
                                anchors.centerIn: parent
                                ids: example.modelData === "Idle" ? Flags.idleModules : Flags.hoverModules
                                phase: example.modelData === "Idle" ? "rest" : "hover"
                                s: root.s * 0.8
                                live: false
                                actions: false
                                awake: false
                            }
                        }
                    }
                }
            }
        }
    }
}
