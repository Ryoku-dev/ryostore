//@ pragma Env QT_QUICK_CONTROLS_STYLE=Basic
//@ pragma Env QSG_RENDER_LOOP=threaded

// Draws every shader of the shell once, unseen, so the graphics driver has
// them built and kept on the disk. A driver holds the whole program while it
// builds one it has not met, so this is a program apart. WarmUp.qml starts it
// after an install or an update; it ends by itself. The files are in WARM,
// one on a line.

import QtQuick
import Quickshell
import Quickshell.Wayland

ShellRoot {
    id: root

    readonly property var files: String(Quickshell.env("WARM") ?? "").split("\n").filter(f => f !== "")
    property int at: -1

    function next() {
        one.active = false;
        root.at++;
        if (root.at >= root.files.length)
            Qt.quit();
        else
            one.active = true;
    }

    // Should no frame ever come (a screen that is off).
    Timer {
        interval: 100000
        running: true
        onTriggered: Qt.exit(3)
    }

    PanelWindow {
        anchors {
            bottom: true
            left: true
        }
        implicitWidth: 1
        implicitHeight: 1
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        mask: Region {}
        WlrLayershell.namespace: "sparkfrost-warm"
        WlrLayershell.layer: WlrLayer.Background
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

        Item {
            id: room
            anchors.fill: parent

            // A breath between two, for whatever else the computer does.
            Timer {
                id: breath
                interval: 60
                running: true
                onTriggered: root.next()
            }
            Connections {
                target: one.active ? room.Window.window : null
                function onFrameSwapped() {
                    breath.start();
                }
            }
            Loader {
                id: one
                active: false
                sourceComponent: ShaderEffect {
                    width: 40
                    height: 20
                    opacity: 0.01
                    readonly property vector2d size: Qt.vector2d(40, 20)
                    fragmentShader: "file://" + root.files[root.at].split("/").map(encodeURIComponent).join("/")
                }
            }
        }
    }
}
