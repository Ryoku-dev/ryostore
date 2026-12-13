import QtQuick
import Quickshell
import Quickshell.Wayland
import "../../../services"
import "../../../modules/tansu/launcher"
import "../../../modules/tansu/phone"

// One monitor's phone app drawer: upstream's LauncherFace in a PhoneBody, on an
// overlay surface that closes on a click outside the phone.
PanelWindow {
    id: win
    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "ryoku:tansu-launcher"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    signal closeRequested()
    signal exitFinished()
    property bool open: false
    property real lift: screen ? screen.height : 0
    property real tilt: 1
    property bool enterPending: false
    readonly property var enterCurve: [0.30, 0.65, 0.50, 1, 1, 1]
    readonly property var exitCurve: [0.5, 0, 0.7, 0.35, 1, 1]

    onOpenChanged: {
        if (open) {
            exitAnim.stop()
            enterPending = true
        } else {
            enterPending = false
            enterAnim.stop()
            exitAnim.restart()
        }
    }

    FrameAnimation {
        running: win.enterPending
        onTriggered: {
            win.enterPending = false
            enterAnim.restart()
        }
    }

    ParallelAnimation {
        id: enterAnim
        NumberAnimation {
            target: win; property: "lift"; to: 0; duration: 300
            easing.type: Easing.BezierSpline; easing.bezierCurve: win.enterCurve
        }
        NumberAnimation {
            target: win; property: "tilt"; to: 0; duration: 300
            easing.type: Easing.BezierSpline; easing.bezierCurve: win.enterCurve
        }
    }
    ParallelAnimation {
        id: exitAnim
        NumberAnimation {
            target: win; property: "lift"; to: win.height; duration: 300
            easing.type: Easing.BezierSpline; easing.bezierCurve: win.exitCurve
        }
        NumberAnimation {
            target: win; property: "tilt"; to: 1; duration: 300
            easing.type: Easing.BezierSpline; easing.bezierCurve: win.exitCurve
        }
        onFinished: win.exitFinished()
    }
    readonly property string query: drawer.query
    readonly property int resultCount: drawer.searching ? drawer.drawerEntries.length : 0
    function search(text) { drawer.setText(text); }
    function activateCurrent() { drawer.activateCurrent(); }

    AppSource {
        id: apps
    }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    MouseArea {
        anchors.fill: parent
        onClicked: win.closeRequested()
    }
    Item {
        id: placement
        readonly property real fit: Math.min((win.height - 100) / phone.implicitHeight,
            (win.width - 100) / phone.implicitWidth, 0.8)
        width: phone.implicitWidth * fit
        height: phone.implicitHeight * fit
        anchors.centerIn: parent
        anchors.verticalCenterOffset: win.lift

        PhoneBody {
            id: phone
            scale: placement.fit
            transformOrigin: Item.TopLeft
            renderScale: placement.fit
            yaw: 16
            pitch: 6
            rollOffset: win.tilt * 12
            pitchOffset: win.tilt * 10
            yawOffset: win.tilt * -6
            swingRoll: 12
            swingPitch: 10
            swingYaw: -6
            moving: enterAnim.running || exitAnim.running
            LauncherFace {
                id: drawer
                x: -phone.screenInset
                y: -phone.screenInset
                source: apps
                renderScale: phone.renderScale
                visibleBottom: phone.faceHeight
                visibleReach: phone.faceHeight
                screenName: win.screen ? win.screen.name : ""
                clockText: Qt.formatTime(clock.date, "hh:mmAP")
                dateText: Qt.formatDate(clock.date, "ddd, d  MMM")
                onAppActivated: app => {
                    apps.launch(app);
                    win.closeRequested();
                }
                onCloseRequested: win.closeRequested()
                onDoneRequested: win.closeRequested()
                Component.onCompleted: drawer.focusSearch()
            }
        }
    }
}
