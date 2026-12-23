/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import "../../theme"
import "../../primitives"

PanelWindow {
    id: win

    property bool active: false
    property string message: "Administrator authentication is required."
    property string errorText: ""
    property bool busy: false

    signal submitted(string password)
    signal cancelled()

    visible: active
    screen: Quickshell.screens.length > 0 ? Quickshell.screens[0] : null
    anchors { left: true; right: true; top: true; bottom: true }
    color: "#66160A3C"

    WlrLayershell.namespace: "internet-angel-polkit"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: active ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    onActiveChanged: if (active) Qt.callLater(function() { pwd.forceInputFocus(); })

    WindoseWindow {
        title: "Windose Security — Admin Permission"
        iconSource: Qt.resolvedUrl("../../assets/icons/Badge.png")
        showMinimize: false
        showMaximize: false
        statusText: win.busy ? "Verifying..." : "Polkit"
        width: 412
        height: 230
        anchors.centerIn: parent
        onCloseClicked: win.cancelled()

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 14
            spacing: 10

            Text {
                Layout.fillWidth: true
                text: win.message
                color: WindosePalette.ink
                font.family: Typography.pixelBold
                font.pixelSize: Typography.sm
                wrapMode: Text.WordWrap
                renderType: Text.NativeRendering
            }

            WindoseInput {
                id: pwd
                Layout.fillWidth: true
                echoMode: TextInput.Password
                placeholderText: "Administrator password..."
                readOnly: win.busy
                onAccepted: {
                    var p = pwd.text;
                    pwd.clearText();
                    win.submitted(p);
                }
                onEscapePressed: win.cancelled()
            }

            Text {
                visible: win.errorText.length > 0
                Layout.fillWidth: true
                text: "! " + win.errorText
                color: WindosePalette.danger
                font.family: Typography.pixelBold
                font.pixelSize: Typography.xs
                renderType: Text.NativeRendering
            }

            RowLayout {
                Layout.fillWidth: true
                Item { Layout.fillWidth: true }
                WindoseButton {
                    text: "Cancel"
                    enabled: !win.busy
                    onClicked: win.cancelled()
                }
                WindoseButton {
                    text: win.busy ? "Checking..." : "Authenticate"
                    bold: true
                    enabled: !win.busy
                    onClicked: {
                        var p = pwd.text;
                        pwd.clearText();
                        win.submitted(p);
                    }
                }
            }
        }
    }
}
