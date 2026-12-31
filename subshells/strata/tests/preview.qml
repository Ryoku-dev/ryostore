import QtQuick
import Quickshell
import Quickshell.Wayland

// Standalone zero-risk preview: `qs -p ryoku-subshell-strata/tests/preview.qml`
// Tests the v3.0 Specimen Slide Rail, frameless clock, micro battery, and click-through tray.
ShellRoot {
    id: sandbox
    property int activeWs: 1
    property bool trayOpen: false
    property bool lightMode: false

    readonly property color bg: lightMode ? "#e8f2f5fa" : "#d810151d"
    readonly property color card: lightMode ? "#ffffff" : "#1a2230"
    readonly property color fg: lightMode ? "#121721" : "#eef4fc"
    readonly property color muted: lightMode ? "#56647a" : "#97a8c0"
    readonly property color acc: lightMode ? "#2563eb" : "#8ab4f8"
    readonly property color accFg: lightMode ? "#ffffff" : "#0e131b"

    PanelWindow {
        id: win
        anchors { left: true; top: true; bottom: true }
        exclusiveZone: 60
        implicitWidth: 420
        color: "transparent"
        WlrLayershell.namespace: "strata-sandbox-v3"

        mask: Region {
            id: sbMask
            x: rail.x; y: rail.y; width: rail.width; height: rail.height
            Region {
                x: tray.x; y: tray.y
                width: sandbox.trayOpen ? tray.width : 0
                height: sandbox.trayOpen ? tray.height : 0
            }
        }

        SystemClock { id: clk; precision: SystemClock.Minutes }

        Rectangle {
            id: rail
            x: 8; y: 10; width: 52; height: win.height - 20
            radius: 18; color: sandbox.bg
            border.width: 1; border.color: Qt.alpha(sandbox.fg, 0.14)

            Column {
                anchors { top: parent.top; topMargin: 14; horizontalCenter: parent.horizontalCenter }
                spacing: 8

                Item {
                    width: 30; height: 30; anchors.horizontalCenter: parent.horizontalCenter
                    Column {
                        anchors.centerIn: parent; spacing: 4
                        Rectangle { width: 16; height: 2; radius: 1; x: -2; color: sandbox.acc }
                        Rectangle { width: 16; height: 2; radius: 1; x: 0;  color: sandbox.fg }
                        Rectangle { width: 16; height: 2; radius: 1; x: 2;  color: sandbox.acc }
                    }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: sandbox.lightMode = !sandbox.lightMode }
                }

                Repeater {
                    model: 5
                    Rectangle {
                        id: st
                        required property int index
                        readonly property bool active: index === sandbox.activeWs
                        width: active ? 28 : 22; height: active ? 30 : 20; radius: 8
                        anchors.horizontalCenter: parent.horizontalCenter
                        color: active ? sandbox.acc : sandbox.card
                        Text {
                            anchors.centerIn: parent
                            text: "0" + (st.index + 1)
                            color: st.active ? sandbox.accFg : sandbox.fg
                            font { family: "JetBrainsMono Nerd Font"; pixelSize: 10; weight: Font.Bold }
                        }
                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: sandbox.activeWs = st.index }
                    }
                }
            }

            Rectangle {
                anchors.centerIn: parent
                width: 34; height: 34; radius: 11
                color: sandbox.trayOpen ? sandbox.acc : sandbox.card
                Text {
                    anchors.centerIn: parent; text: "≡"
                    color: sandbox.trayOpen ? sandbox.accFg : sandbox.fg
                    font { family: "JetBrainsMono Nerd Font"; pixelSize: 14; weight: Font.Bold }
                }
                MouseArea {
                    anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                    onClicked: { sandbox.trayOpen = !sandbox.trayOpen; sbMask.changed(); }
                }
            }

            // Frameless editorial clock + micro battery capsule
            Column {
                anchors { bottom: parent.bottom; bottomMargin: 14; horizontalCenter: parent.horizontalCenter }
                spacing: 8
                Column {
                    anchors.horizontalCenter: parent.horizontalCenter; spacing: 1
                    Text { anchors.horizontalCenter: parent.horizontalCenter; text: Qt.formatDateTime(clk.date, "HH"); color: sandbox.fg; font { family: "Barlow Condensed"; pixelSize: 17; weight: Font.Bold } }
                    Rectangle { anchors.horizontalCenter: parent.horizontalCenter; width: 10; height: 1.5; radius: 1; color: sandbox.acc }
                    Text { anchors.horizontalCenter: parent.horizontalCenter; text: Qt.formatDateTime(clk.date, "mm"); color: sandbox.acc; font { family: "Barlow Condensed"; pixelSize: 17; weight: Font.Bold } }
                }
                Rectangle {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: 12; height: 19; radius: 3; color: sandbox.card
                    border.width: 1; border.color: Qt.alpha(sandbox.fg, 0.35)
                    Rectangle { anchors { bottom: parent.bottom; bottomMargin: 2; horizontalCenter: parent.horizontalCenter } width: 8; height: 11; radius: 1.5; color: sandbox.acc }
                }
            }
        }

        Rectangle {
            id: tray
            x: sandbox.trayOpen ? 68 : 44
            y: Math.round((win.height - height) / 2)
            width: 320; height: 210
            radius: 18; color: sandbox.bg
            border.width: 1; border.color: Qt.alpha(sandbox.fg, 0.14)
            opacity: sandbox.trayOpen ? 1 : 0
            visible: opacity > 0.01
            Behavior on x { NumberAnimation { duration: 220; easing.type: Easing.OutExpo } }
            Behavior on opacity { NumberAnimation { duration: 160 } }

            Column {
                anchors { fill: parent; margins: 18 }
                spacing: 10
                Text { text: "Strata 3.0.0 Sandbox"; color: sandbox.fg; font { pixelSize: 16; weight: Font.Bold } }
                Text { width: parent.width; wrapMode: Text.WordWrap; text: "Click-through unfolding tray with frameless clock and micro battery. Click the top emblem to toggle Light/Dark mode."; color: sandbox.muted; font { pixelSize: 12 } }
                Rectangle {
                    width: parent.width; height: 26; radius: 7; color: sandbox.card
                    Row {
                        anchors { fill: parent; margins: 3 }
                        spacing: 4
                        Rectangle { width: 120; height: parent.height; radius: 5; color: sandbox.acc }
                        Rectangle { width: 80; height: parent.height; radius: 5; color: Qt.alpha(sandbox.acc, 0.4) }
                        Rectangle { width: 64; height: parent.height; radius: 5; color: Qt.alpha(sandbox.fg, 0.2) }
                    }
                }
            }
        }
    }
}
