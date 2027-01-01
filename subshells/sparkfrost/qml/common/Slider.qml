import QtQuick

// Horizontal slider in the game's manner: a pointed channel with
// light flowing in it, a scale of teeth that lights up to the value, and a
// four-point star for the thumb. Hover turns the star;
// dragging (or the wheel) shows the value over it. `level` (0..1, -1 for
// none) draws the live sound behind the fill, fast up and slow down like a
// meter. The value is owned by the caller: bind `value` and write it back
// in `onMoved`.
Item {
    id: root

    property real from: 0
    property real to: 100
    property real value: 0
    property real step: 1
    property real wheelStep: root.step
    // On a page that scrolls, only once it was pressed: the wheel is the
    // page's, and a slider passing under the pointer keeps its value.
    property bool wheels: true
    property string label: ""
    property real level: -1
    property bool readout: true
    property string unit: ""
    property bool muted: false
    property color fillColor: Theme.gold
    property color starColor: Theme.select
    readonly property real ratio: root.to > root.from ? Math.max(0, Math.min(1, (root.value - root.from) / (root.to - root.from))) : 0
    readonly property bool hot: mouse.containsMouse || mouse.pressed

    signal moved(real value)

    function set(v) {
        const snapped = Math.round(v / root.step) * root.step;
        const bounded = Math.max(root.from, Math.min(root.to, snapped));
        if (bounded !== root.value)
            root.moved(bounded);
    }

    implicitWidth: 200
    implicitHeight: 26
    activeFocusOnTab: true
    Accessible.role: Accessible.Slider
    Accessible.name: root.label
    Keys.onLeftPressed: root.set(root.value - root.step)
    Keys.onRightPressed: root.set(root.value + root.step)

    // Glide to a new value unless a finger is on it.
    property real shown: root.ratio
    Behavior on shown {
        enabled: !mouse.pressed && Theme.k > 0
        NumberAnimation {
            duration: Theme.t200
            easing.type: Easing.OutCubic
        }
    }

    // The meter: quick to rise, slow to fall.
    property real meter: Math.max(0, root.level)
    onLevelChanged: {
        const l = Math.max(0, Math.min(1, root.level));
        root.meter = l > root.meter ? l : root.meter * 0.8 + l * 0.2;
    }

    // The channel, the light that flows in it, its teeth and the sound.
    ShaderEffect {
        anchors.fill: parent
        anchors.leftMargin: -pad
        anchors.rightMargin: -pad
        readonly property vector2d size: Qt.vector2d(width, height)
        readonly property real pad: 12
        readonly property real value: root.shown
        readonly property real zero: 0
        readonly property real sound: root.level >= 0 && !root.muted ? root.shown * root.meter : 0
        property real hot: root.hot || root.activeFocus ? 1 : 0
        property real live: root.muted ? 0 : 1
        readonly property real seed: Math.abs(Math.sin(root.width * 0.37 + root.from + root.to)) % 1
        readonly property real t: pulse.t
        readonly property real lying: 1
        readonly property color tone: Theme.accent
        readonly property color gold: root.fillColor
        readonly property color line: Theme.text1
        readonly property real day: Theme.light ? 1 : 0
        fragmentShader: Qt.resolvedUrl("../shaders/vgauge.frag.qsb")
        Behavior on hot {
            NumberAnimation {
                duration: Theme.t200
            }
        }
        Behavior on live {
            NumberAnimation {
                duration: Theme.t300
            }
        }
    }
    Pulse {
        id: pulse
        anchors.fill: parent
        want: !root.muted
    }

    Item {
        id: thumb
        x: root.shown * root.width - width / 2
        anchors.verticalCenter: parent.verticalCenter
        width: 22
        height: 22

        Rectangle {
            visible: root.activeFocus
            anchors.centerIn: parent
            width: 17
            height: 17
            rotation: 45
            antialiasing: true
            color: "transparent"
            border.width: 1
            border.color: Theme.khaki
        }

        Star {
            anchors.centerIn: parent
            size: 16
            color: root.muted ? Theme.text3 : root.starColor
            glow: root.muted ? 0 : 1
            rotation: root.hot ? 45 : 0
            scale: mouse.pressed ? 1.3 : (root.hot ? 1.15 : 1)

            Behavior on rotation {
                NumberAnimation {
                    duration: Theme.t300
                    easing.type: Easing.OutCubic
                }
            }
            Behavior on scale {
                NumberAnimation {
                    duration: Theme.t200
                    easing.type: Easing.OutCubic
                }
            }
        }
    }

    Tag {
        anchors.horizontalCenter: thumb.horizontalCenter
        y: thumb.y - height - 2
        text: Math.round(root.value) + root.unit
        shown: root.readout && (mouse.pressed || wheelShow.running)
    }

    Timer {
        id: wheelShow
        interval: 700
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        anchors.topMargin: -6
        anchors.bottomMargin: -6
        // At either end half of the star stands outside: it is held there too.
        anchors.leftMargin: -mouse.over
        anchors.rightMargin: -mouse.over
        readonly property real over: 8
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        preventStealing: true

        function valueAt(mx) {
            const r = Math.max(0, Math.min(1, (mx - mouse.over) / Math.max(1, root.width)));
            return root.from + r * (root.to - root.from);
        }

        onPressed: mouse => root.set(valueAt(mouse.x))
        onPositionChanged: mouse => {
            if (pressed)
                root.set(valueAt(mouse.x));
        }
        onWheel: wheel => {
            if (!root.wheels && !root.activeFocus) {
                wheel.accepted = false;
                return;
            }
            const n = notches.take(wheel);
            if (n === 0)
                return;
            root.set(root.value + n * root.wheelStep);
            wheelShow.restart();
        }
        Notches {
            id: notches
        }
    }
}
