pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Wayland
import shell.barkit as Style

PanelWindow {
    id: picker
    required property var controller
    required property bool active
    screen: controller.modelData
    visible: active
    color: "transparent"
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    WlrLayershell.namespace: "sukunabikona-style-picker"
    mask: Region { item: picker.active ? frame : null }
    Style.StyleRect {
        id: frame
        anchors.centerIn: parent
        width: Math.min(parent.width - 32, 620)
        height: Math.min(parent.height - 32, 440)
        radius: 24
        color: picker.controller.bg
        border.color: picker.controller.hairline
        border.width: 1
        clip: true
        Column {
            anchors.fill: parent
            anchors.margins: 22
            spacing: 12
            Row {
                width: parent.width
                Text {
                    width: parent.width - 54
                    text: "Morph"
                    font.family: picker.controller.fontUi
                    font.pixelSize: 26
                    font.weight: Font.DemiBold
                    color: picker.controller.ivory
                }
                Rectangle {
                    width: 44; height: 34; radius: 10
                    color: closeMouse.containsMouse ? picker.controller.raisedSoft : picker.controller.raised
                    Text { anchors.centerIn: parent; text: "×"; font.pixelSize: 22; color: picker.controller.ivory }
                    MouseArea { id: closeMouse; anchors.fill: parent; hoverEnabled: true; onClicked: picker.controller.togglePicker() }
                }
            }
            Text {
                width: parent.width
                text: "Five distinct styles, one adaptive desktop."
                font.family: picker.controller.fontUi
                font.pixelSize: 13
                color: picker.controller.soft
            }
            Flow {
                width: parent.width
                spacing: 8
                Repeater {
                    model: picker.controller.styleNames
                    Rectangle {
                        required property int index
                        required property string modelData
                        width: index === picker.controller.styleNames.length - 1 ? parent.width : (parent.width - 8) / 2
                        height: Math.min(65, (frame.height - 220) / 3)
                        radius: 10
                        color: picker.controller.layoutStyle === index ? picker.controller.raisedSoft : picker.controller.raised
                        border.color: picker.controller.layoutStyle === index ? picker.controller.accent : picker.controller.lineSoft
                        border.width: 1
                        Text {
                            x: 12; anchors.verticalCenter: parent.verticalCenter
                            text: String(index + 1).padStart(2, "0") + "   " + modelData
                            font.family: picker.controller.fontUi
                            font.pixelSize: 14
                            color: picker.controller.ivory
                        }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: picker.controller.selectStyle(index)
                        }
                    }
                }
            }
            Grid {
                columns: 2
                spacing: 8
                width: parent.width
                Repeater {
                    model: [
                        {name: "Manual expansion", value: picker.controller.manualMode},
                        {name: "Reduce motion", value: picker.controller.motionDuration === 0},
                        {name: "Telemetry", value: picker.controller.showTelemetry},
                        {name: "Media", value: picker.controller.showMedia}
                    ]
                    Rectangle {
                        required property int index
                        required property var modelData
                        width: (parent.width - 8) / 2; height: 36; radius: 8
                        color: modelData.value ? picker.controller.raisedSoft : picker.controller.raised
                        Text {
                            anchors.centerIn: parent
                            text: modelData.name + (modelData.value ? "  ON" : "  OFF")
                            color: modelData.value ? picker.controller.accent : picker.controller.soft
                            font.family: picker.controller.fontUi; font.pixelSize: 12
                        }
                        MouseArea {
                            anchors.fill: parent
                            onClicked: [picker.controller.toggleManual, picker.controller.toggleMotion, picker.controller.toggleTelemetry, picker.controller.toggleMedia][index]()
                        }
                    }
                }
            }
        }
    }
}
