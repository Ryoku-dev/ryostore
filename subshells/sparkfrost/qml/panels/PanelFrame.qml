pragma ComponentBehavior: Bound

import QtQuick
import "../common"
import "../services"

// The plate a dropdown panel sits on: placed under the bar item it opened
// from, sized to its contents, faded and lowered in. PanelHost puts it in a
// window.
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
            "battery": 360,
            "ai": 440
        })
    // Each panel has its own sky, by its place here.
    readonly property var skies: ["cc", "media", "calendar", "network", "thermals", "storage", "gpu", "terminal", "tray", "battery", "ai"]
    // The equalizer page is laid out wide, its picture beside the bands.
    readonly property int panelWidth: Math.min(root.wish, Math.floor(root.areaWidth - 2 * Theme.panelGap))
    readonly property int wish: root.current === "media" && ShellState.soundTab === "eq" ? 860 : root.current === "calendar" && root.areaWidth < 792 + 2 * Theme.panelGap ? 430 : (root.widths[root.current] ?? 412)
    readonly property int pad: 24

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
    scene: true
    // Ice's line of stars would run through the words.
    constellation: Theme.ryoku
    sceneSeed: ((root.skies.indexOf(root.current) + 1) * 0.381966) % 1
    sceneMirrored: root.current === "terminal" || root.current === "network" || root.current === "gpu"
    sceneRunning: root.shown
    sceneAim: over.hovered ? Qt.point(over.point.position.x / root.width * 2 - 1, over.point.position.y / root.height * 2 - 1) : Qt.point(0, 0)
    art: Profile.expand(Settings.o.panelArt)
    artOpacity: Settings.o.panelArtOpacity / 100
    artPlay: root.shown
    tintTop: Theme.panelTop
    x: root.wantedX
    y: Theme.panelGap + (root.shown ? 0 : -8)
    width: root.panelWidth
    height: Math.min(content.implicitHeight + 2 * root.pad, root.areaHeight - 2 * Theme.panelGap)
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

    HoverHandler {
        id: over
    }

    // A press between the controls is not a press outside the panel.
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
    }

    // Quiet behind the words; the scene shows at the foot.
    Rectangle {
        anchors.fill: parent
        anchors.margins: 3
        gradient: Gradient {
            GradientStop {
                position: 0
                color: Theme.alpha(Theme.panel, 0.8)
            }
            GradientStop {
                position: 0.7
                color: Theme.alpha(Theme.panel, 0.62)
            }
            GradientStop {
                position: 1
                color: Theme.alpha(Theme.panel, 0)
            }
        }
    }

    Flickable {
        anchors.fill: parent
        anchors.topMargin: root.pad
        anchors.bottomMargin: root.pad
        contentHeight: content.implicitHeight
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        interactive: contentHeight > height
        Component.onCompleted: Theme.still(this)

        Loader {
            id: content
            asynchronous: root.patient
            x: root.pad
            width: root.width - 2 * root.pad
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
                case "ai":
                    return ai;
                }
                return null;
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
    Component {
        id: ai
        AiPanel {}
    }
}
