pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Shapes
import "../common"
import "../services"

// The plate a dropdown panel sits on, with the panel inside: placed under
// the bar item it opened from, sized to its contents, faded and lowered
// in. On the plate, the game's furniture: a rule from a
// dot along the top that bends down the right side, a dotted rule down the
// left with a point of light that runs down it on opening, and the plate's
// code with a barcode in the corner. PanelHost puts it in a window.
Crystal {
    id: root

    property string current: ""
    property bool shown: false
    // Build the panel a little at a time (it is not open yet).
    property bool patient: false
    // The window it sits in.
    property real areaWidth: 1920
    property real areaHeight: 1080

    readonly property var widths: ({
            "cc": 420,
            "media": 480,
            "network": 392,
            "thermals": 392,
            "storage": 432,
            "gpu": 392,
            "calendar": 792,
            "terminal": 572,
            "tray": 360,
            "battery": 360
        })
    // The plate's corner code, as the game prints one on its screens.
    readonly property var codes: ({
            "cc": "CC-01",
            "media": "SN-02",
            "calendar": "CL-03",
            "network": "NT-04",
            "thermals": "TH-05",
            "storage": "ST-06",
            "gpu": "GP-07",
            "terminal": "TM-00",
            "tray": "TR-08",
            "battery": "BT-09"
        })
    // The equalizer page is laid out wide, its picture beside the bands.
    readonly property int panelWidth: root.current === "media" && ShellState.soundTab === "eq" ? 860 : (root.widths[root.current] ?? 412)
    // Room on the left for the marker that sits outside a selected row.
    readonly property int padLeft: 32
    readonly property int padRight: 28
    readonly property int padTop: 24
    readonly property int padBottom: 34

    // Where the bar item is, in the plate's own measure.
    readonly property real under: ShellState.anchorX < 0 ? -1 : ShellState.anchorX / Theme.zoom

    readonly property real wantedX: {
        const w = root.panelWidth, max = root.areaWidth - w - Theme.panelGap;
        if (root.current === "cc" || root.under < 0)
            return root.current === "calendar" ? (root.areaWidth - w) / 2 : max;
        return Math.max(Theme.panelGap, Math.min(max, root.under - w / 2));
    }

    cut: 12
    tint: Theme.panel
    // Each panel has its own sky.
    scene: true
    sceneSeed: {
        const i = Object.keys(root.codes).indexOf(root.current);
        return ((i + 1) * 0.381966) % 1;
    }
    sceneMirrored: root.current === "terminal" || root.current === "network" || root.current === "gpu"
    sceneRunning: root.shown
    sceneAim: over.hovered ? Qt.point(over.point.position.x / root.width * 2 - 1, over.point.position.y / root.height * 2 - 1) : Qt.point(0, 0)
    art: Settings.o.panelArt !== "" ? "file://" + encodeURI(Settings.o.panelArt) : ""
    artOpacity: Settings.o.panelArtOpacity / 100
    artPlay: root.shown
    tintTop: Theme.panelTop
    x: root.wantedX
    y: Theme.panelGap + (root.shown ? 0 : -8)
    width: root.panelWidth
    height: Math.min(content.implicitHeight + root.padTop + root.padBottom, root.areaHeight - 2 * Theme.panelGap)
    opacity: root.shown ? 1 : 0
    anchor: root.under < 0 ? 0.85 : Math.max(0.08, Math.min(0.92, (root.under - root.x) / Math.max(1, root.width)))

    // Open: 200 ms to show, 300 to land from 8 px above; close: 140 ms.
    // Nothing may hide or unload this plate's
    // window as a direct result of these values: PanelHost hides it from a
    // timer once the fade has landed (see the note there).
    Behavior on opacity {
        NumberAnimation {
            duration: root.shown ? Theme.t200 : Theme.quick
            easing.type: root.shown ? Easing.OutCubic : Easing.InCubic
        }
    }
    Behavior on y {
        NumberAnimation {
            duration: root.shown ? Theme.t300 : Theme.quick
            easing.type: root.shown ? Easing.OutQuint : Easing.InCubic
        }
    }
    Behavior on x {
        enabled: root.shown && root.opacity > 0.99
        NumberAnimation {
            duration: Theme.menu
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.curve
        }
    }
    Behavior on width {
        enabled: root.shown && root.opacity > 0.99 && Theme.k > 0
        NumberAnimation {
            duration: Theme.t300
            easing.type: Easing.OutCubic
        }
    }
    // A page that grows or shrinks (a tab, a list unfolding) eases there.
    Behavior on height {
        enabled: root.shown && root.opacity > 0.99 && Theme.k > 0
        NumberAnimation {
            duration: Theme.t300
            easing.type: Easing.OutCubic
        }
    }

    // The point of light down the dotted rule, once per opening.
    Connections {
        target: ShellState
        function onPanelEpochChanged() {
            if (root.shown && Theme.k > 0)
                runnerStart.restart();
        }
    }
    // Once the contents have set the plate's height.
    Timer {
        id: runnerStart
        interval: Math.round(140 * Theme.k)
        onTriggered: runnerAnim.restart()
    }

    HoverHandler {
        id: over
    }

    Item {
        id: furniture
        anchors.fill: parent

        Shape {
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer

            ShapePath {
                strokeColor: Theme.alpha(Theme.text1, 0.26)
                strokeWidth: 1
                fillColor: "transparent"
                PathSvg {
                    path: `M 22 10 L ${root.width - 44} 10 Q ${root.width - 12} 10 ${root.width - 12} 42 L ${root.width - 12} ${Math.min(170, root.height * 0.4)}`
                }
            }
        }
        Rectangle {
            x: 17
            y: 7.5
            width: 5
            height: 5
            radius: 2.5
            color: Theme.alpha(Theme.text1, 0.5)
        }
        Rectangle {
            x: root.width - 14.5
            y: Math.min(170, root.height * 0.4)
            width: 5
            height: 5
            radius: 2.5
            color: Theme.alpha(Theme.text1, 0.5)
        }

        Column {
            id: dots
            x: 10
            y: 44
            spacing: 6

            Repeater {
                model: Math.max(0, Math.floor((root.height - 100) / 8))

                delegate: Rectangle {
                    width: 2
                    height: 2
                    radius: 1
                    color: Theme.asMain(Qt.rgba(0.647, 0.714, 0.757, 0.4))
                }
            }
        }
        Star {
            id: runner
            x: 11 - width / 2
            y: dots.y
            size: 10
            stretchY: 1.6
            color: Theme.select
            glow: 1
            opacity: 0
        }

        Row {
            x: 18
            y: root.height - 18
            spacing: 3

            Repeater {
                model: 2

                delegate: Rectangle {
                    width: 3
                    height: 3
                    radius: 1.5
                    color: Theme.asMain(Qt.rgba(0.647, 0.714, 0.757, 0.8))
                }
            }
        }
        Row {
            anchors.right: parent.right
            anchors.rightMargin: 22
            y: root.height - 20
            spacing: 8

            Txt {
                anchors.verticalCenter: parent.verticalCenter
                text: "SF · " + (root.codes[root.current] ?? "00")
                mono: true
                font.pixelSize: 9
                font.letterSpacing: 1.2
                color: Theme.alpha(Theme.text1, 0.4)
            }
            Barcode {
                anchors.verticalCenter: parent.verticalCenter
            }
        }
    }

    Flickable {
        anchors.fill: parent
        anchors.topMargin: root.padTop
        anchors.bottomMargin: root.padBottom
        contentHeight: content.implicitHeight
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        interactive: contentHeight > height
        Component.onCompleted: Theme.still(this)

        Loader {
            id: content
            asynchronous: root.patient
            x: root.padLeft
            width: root.width - root.padLeft - root.padRight
            sourceComponent: {
                switch (root.current) {
                case "cc":
                    return cc;
                case "media":
                    return media;
                case "network":
                    return network;
                case "thermals":
                    return thermals;
                case "storage":
                    return storage;
                case "gpu":
                    return gpu;
                case "calendar":
                    return calendar;
                case "terminal":
                    return terminal;
                case "tray":
                    return tray;
                case "battery":
                    return battery;
                }
                return null;
            }
        }
    }

    ParallelAnimation {
        id: runnerAnim

        NumberAnimation {
            property: "y"
            target: runner
            from: dots.y - runner.height / 2
            to: dots.y + dots.height - runner.height / 2
            duration: Math.max(1, Math.round(1100 * Theme.k))
            easing.type: Easing.InOutCubic
        }
        SequentialAnimation {
            NumberAnimation {
                property: "opacity"
                target: runner
                from: 0
                to: 1
                duration: Math.max(1, Theme.t200)
            }
            PauseAnimation {
                duration: Math.round(600 * Theme.k)
            }
            NumberAnimation {
                property: "opacity"
                target: runner
                from: 1
                to: 0
                duration: Math.max(1, Theme.t300)
            }
        }
    }

    Component {
        id: cc
        ControlCenter {}
    }
    Component {
        id: media
        MediaPanel {}
    }
    Component {
        id: network
        NetworkPanel {}
    }
    Component {
        id: thermals
        ThermalsPanel {}
    }
    Component {
        id: storage
        StoragePanel {}
    }
    Component {
        id: gpu
        GpuPanel {}
    }
    Component {
        id: calendar
        CalendarPanel {}
    }
    Component {
        id: terminal
        TerminalPanel {}
    }
    Component {
        id: tray
        TrayPanel {}
    }
    Component {
        id: battery
        BatteryPanel {}
    }
}
