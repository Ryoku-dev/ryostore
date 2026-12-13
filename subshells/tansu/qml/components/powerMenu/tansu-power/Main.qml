import QtQuick
import Quickshell
import Quickshell.Wayland
import shell.services as Ryoku
import "../../../services"
import "../../../modules/common/widgets"
import "../../../modules/tansu/quickPanel"

// Tansu's power rail (upstream PowerMenu) on Ryoku's power route
// (`ryoku-shell power`). With the complete subshell running it opens beside the
// one phone, as upstream does; otherwise the rail comes up on its own on the
// selected monitor over a dimmed screen. Every action runs through Ryoku's
// session actions.
Scope {
    id: root

    property bool open: false
    property bool mounted: false
    property var targetScreen: null
    readonly property bool shown: PhoneLink.panel ? PhoneLink.panel.open && root.phoneRail : root.mounted
    property bool phoneRail: false

    function screenFor(mon) {
        for (const s of Quickshell.screens)
            if (s.name === mon) return s
        return Quickshell.screens[0] ?? null
    }
    function show(mon) {
        const screen = root.screenFor(mon)
        if (PhoneLink.panel) {
            root.phoneRail = true
            PhoneLink.panel.togglePowerOn(screen)
            return
        }
        releaseTimer.stop()
        root.targetScreen = screen
        root.mounted = true
        root.open = true
    }
    function hide() {
        if (PhoneLink.panel) {
            if (root.phoneRail)
                PhoneLink.panel.close()
            root.phoneRail = false
            return
        }
        root.open = false
        releaseTimer.restart()
    }
    function toggle(mon) {
        if (root.shown)
            root.hide()
        else
            root.show(mon)
    }
    function stateDump() {
        return { shown: root.shown, onPhone: !!PhoneLink.panel,
                 monitor: root.targetScreen ? root.targetScreen.name : "" }
    }

    function run(action) {
        root.hide()
        Ryoku.SessionActions.run(action)
    }

    Timer {
        id: releaseTimer
        interval: 260
        onTriggered: if (!root.open) root.mounted = false
    }

    LazyLoader {
        active: root.mounted && !PhoneLink.panel

        PanelWindow {
            id: win
            screen: root.targetScreen
            anchors { top: true; bottom: true; left: true; right: true }
            color: "transparent"
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.namespace: "ryoku:tansu-power"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

            readonly property real uiScale: ShellScale.forScreen(win.screen)

            Rectangle {
                anchors.fill: parent
                color: Qt.rgba(0, 0, 0, 0.35)
                MouseArea {
                    anchors.fill: parent
                    onClicked: root.hide()
                }
            }

            Item {
                anchors.fill: parent
                focus: true
                Keys.onEscapePressed: root.hide()
                Keys.onUpPressed: rail.move(-1)
                Keys.onDownPressed: rail.move(1)
                Keys.onReturnPressed: rail.trigger(rail.currentIndex)
            }

            ScaleHost {
                anchors.centerIn: parent
                width: rail.implicitWidth * win.uiScale
                height: rail.implicitHeight * win.uiScale
                factor: win.uiScale

                PowerMenu {
                    id: rail
                    // The rail pops its keys out when `open` turns true; built
                    // already open they would stay tucked away, so it opens a
                    // beat after it is made, like the bar's popups.
                    property bool ready: false
                    Component.onCompleted: Qt.callLater(() => rail.ready = true)
                    open: root.open && rail.ready
                    onDismissRequested: root.hide()
                    onPowerOffRequested: root.run("shutdown")
                    onRebootRequested: root.run("reboot")
                    onLogoutRequested: root.run("logout")
                    onLockRequested: root.run("lock")
                    onSleepRequested: root.run("suspend")
                    onSystemMonitorRequested: {
                        root.hide()
                        Quickshell.execDetached(["ryoku-shell", "hub", "open", "system"])
                    }
                }
            }
        }
    }
}
