import QtQuick
import QtQuick.Effects
import QtQuick.Shapes
import Quickshell
import Ryoku.Ui.Singletons
import shell.services

// A rev counter around the time: the needle runs through the seconds and drops
// back at the full minute. Shift lights stand in for the password dots. Ryoku
// checks the password itself, this file only hands it over through `lock`.
Item {
    id: root

    property var screen: null
    property var lock: null
    readonly property bool lockReady: true

    readonly property string state_: root.lock ? root.lock.state : "idle"
    readonly property real dial: Math.min(root.width * 0.78, root.height * 0.58)
    readonly property real unit: root.dial / 100
    readonly property real startAngle: 150
    readonly property real sweep: 240

    // The picture is dimmed, so ink is always light and the accent is lifted.
    readonly property color ink: "#f6f4f1"
    readonly property color quiet: Qt.rgba(1, 1, 1, 0.68)
    readonly property color accent: Qt.hsla(Math.max(0, Theme.primary.hslHue), Math.min(0.75, Theme.primary.hslSaturation), 0.7, 1)
    readonly property color red: "#ff4438"
    readonly property color yellow: "#ffc233"
    readonly property color green: "#45d06a"

    SystemClock { id: clock; precision: SystemClock.Seconds }
    readonly property real needle: root.state_ === "ok" ? 60 : clock.seconds

    function submit() {
        if (field.text.length > 0 && root.lock)
            root.lock.authenticate(field.text);
    }
    Connections {
        target: root.lock
        function onStateChanged() {
            if (root.lock.state === "failed") {
                field.clear();
                shake.restart();
            }
            field.forceActiveFocus();
        }
    }

    Rectangle { anchors.fill: parent; color: "#101012" }

    // Ryoku's own wallpaper feed; without it the plain background stays.
    Loader {
        id: feed
        Component.onCompleted: {
            const dir = Quickshell.env("RYOKU_SHELL_DIR");
            const config = Quickshell.env("XDG_CONFIG_HOME") || Quickshell.env("HOME") + "/.config";
            feed.setSource("file://" + (dir ? dir + "/quickshell" : config + "/quickshell") + "/shell/modules/wallpaper/Wallpaper.qml", { screen: root.screen });
        }
    }
    Image {
        id: wall
        anchors.fill: parent
        source: feed.item ? feed.item.wallpaperUrl : ""
        sourceSize: Qt.size(root.width, root.height)
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        visible: false
    }
    MultiEffect {
        anchors.fill: parent
        source: wall
        blurEnabled: true
        blurMax: 32
        blur: 0.45
        brightness: -0.1
        autoPaddingEnabled: false
        opacity: wall.status === Image.Ready ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Tokens.dur(260) } }
    }
    Rectangle { anchors.fill: parent; color: Qt.rgba(0, 0, 0, 0.42) }

    MouseArea {
        anchors.fill: parent
        onPressed: field.forceActiveFocus()
    }

    Item {
        id: gauge
        width: root.dial
        height: root.dial
        anchors.horizontalCenter: parent.horizontalCenter
        y: Math.round(root.height * 0.43 - height / 2)

        Rectangle {
            anchors.fill: parent
            radius: width / 2
            color: Qt.rgba(0.04, 0.04, 0.05, 0.62)
            border.width: 1
            border.color: Qt.rgba(1, 1, 1, 0.14)
        }

        component Arc: Shape {
            id: arc
            property real from: 0
            property real to: 60
            property color tint: root.ink
            property real thick: root.unit * 0.8
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                strokeColor: arc.tint
                strokeWidth: arc.thick
                fillColor: "transparent"
                capStyle: ShapePath.FlatCap
                PathAngleArc {
                    centerX: gauge.width / 2; centerY: gauge.height / 2
                    radiusX: root.unit * 46; radiusY: root.unit * 46
                    startAngle: root.startAngle + arc.from / 60 * root.sweep
                    sweepAngle: (arc.to - arc.from) / 60 * root.sweep
                }
            }
        }
        Arc { to: 50; tint: Qt.rgba(1, 1, 1, 0.2) }
        Arc { from: 50; tint: root.red }
        Arc { to: hand.at; tint: hand.at > 50 ? root.red : root.accent; thick: root.unit * 1.5 }

        Repeater {
            model: 31
            Item {
                id: tick
                required property int index
                readonly property int value: tick.index * 2
                readonly property bool major: tick.value % 10 === 0
                anchors.fill: parent
                rotation: root.startAngle + 90 + tick.value / 60 * root.sweep
                Rectangle {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: root.unit * 5.6
                    width: Math.max(1, root.unit * (tick.major ? 0.7 : 0.3))
                    height: root.unit * (tick.major ? 4.2 : 2.4)
                    radius: width / 2
                    antialiasing: true
                    color: tick.value >= 50 ? root.red : tick.major ? root.ink : root.quiet
                }
                Text {
                    visible: tick.major
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: root.unit * 11
                    rotation: -tick.rotation
                    text: tick.value / 10
                    color: tick.value >= 50 ? root.red : root.ink
                    font.family: Tokens.ui
                    font.pixelSize: root.unit * 4.6
                    font.weight: Font.DemiBold
                }
            }
        }

        Item {
            id: hand
            property real at: root.needle
            Behavior on at { NumberAnimation { duration: Tokens.dur(320); easing.type: Easing.OutCubic } }
            anchors.fill: parent
            rotation: root.startAngle + 90 + hand.at / 60 * root.sweep
            // short enough to leave the numbers readable
            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                y: root.unit * 1.6
                width: root.unit * 1.3
                height: root.unit * 8.6
                radius: width / 2
                antialiasing: true
                color: root.red
            }
        }

        Column {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: root.unit * 1
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: Qt.formatTime(clock.date, "HH:mm")
                color: root.ink
                font.family: Tokens.ui
                font.pixelSize: root.unit * 21
                font.weight: Font.DemiBold
                font.letterSpacing: -root.unit * 0.5
                font.features: { "tnum": 1 }
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: Qt.locale().toString(clock.date, "dddd, d. MMMM")
                color: root.quiet
                font.family: Tokens.ui
                font.pixelSize: root.unit * 3.9
            }
        }

        // the fuel gauge, in the open end of the dial
        Column {
            visible: Battery.present
            anchors.horizontalCenter: parent.horizontalCenter
            y: root.unit * 80
            spacing: root.unit * 1.4
            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                width: root.unit * 20
                height: root.unit * 1.2
                radius: height / 2
                color: Qt.rgba(1, 1, 1, 0.2)
                Rectangle {
                    width: parent.width * Battery.pct / 100
                    height: parent.height
                    radius: height / 2
                    color: Battery.low ? root.red : root.accent
                }
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: Battery.pct + "%"
                color: root.quiet
                font.family: Tokens.ui
                font.pixelSize: root.unit * 3.4
                font.weight: Font.DemiBold
            }
        }
    }

    Rectangle {
        id: pill
        readonly property int lights: 10
        readonly property int lit: field.text.length
        property real push: 0

        width: Math.min(340, root.width - 32)
        height: 56
        radius: height / 2
        x: Math.round((root.width - width) / 2 + pill.push)
        y: Math.round(gauge.y + gauge.height + root.height * 0.045)
        color: Qt.rgba(0.04, 0.04, 0.05, 0.72)
        border.width: 1
        border.color: root.state_ === "failed" && pill.lit === 0 ? root.red : Qt.rgba(1, 1, 1, 0.2)

        SequentialAnimation {
            id: shake
            NumberAnimation { target: pill; property: "push"; to: 10; duration: Tokens.dur(50) }
            NumberAnimation { target: pill; property: "push"; to: -10; duration: Tokens.dur(80) }
            NumberAnimation { target: pill; property: "push"; to: 6; duration: Tokens.dur(70) }
            NumberAnimation { target: pill; property: "push"; to: 0; duration: Tokens.dur(60) }
        }

        Row {
            anchors.centerIn: parent
            spacing: pill.width * 0.035
            Repeater {
                model: pill.lights
                Rectangle {
                    id: light
                    required property int index
                    readonly property bool on: root.state_ === "ok" || light.index < pill.lit
                    readonly property color tint: root.state_ === "ok" || light.index < 4 ? root.green : light.index < 7 ? root.yellow : root.red
                    width: pill.width * 0.041
                    height: width
                    radius: width / 2
                    color: light.on ? light.tint : Qt.rgba(1, 1, 1, 0.12)
                    Behavior on color { ColorAnimation { duration: Tokens.dur(90) } }
                    // past the last light, each key still blinks it
                    opacity: root.state_ === "busy" ? 0.55 : light.index === pill.lights - 1 && pill.lit > pill.lights && pill.lit % 2 ? 0.5 : 1
                }
            }
        }

        // holds the password; the lights show its length
        TextInput {
            id: field
            anchors.fill: parent
            opacity: 0
            focus: true
            echoMode: TextInput.Password
            inputMethodHints: Qt.ImhHiddenText | Qt.ImhSensitiveData | Qt.ImhNoPredictiveText | Qt.ImhNoAutoUppercase
            readOnly: root.state_ === "busy" || root.state_ === "ok"
            cursorDelegate: Item {}
            Accessible.role: Accessible.EditableText
            Accessible.name: note.text
            Accessible.passwordEdit: true
            Keys.onReturnPressed: root.submit()
            Keys.onEnterPressed: root.submit()
            Keys.onEscapePressed: field.clear()
            Component.onCompleted: field.forceActiveFocus()
        }
    }

    Text {
        id: note
        anchors.horizontalCenter: parent.horizontalCenter
        y: pill.y + pill.height + 14
        text: root.state_ === "failed" && pill.lit === 0 && root.lock.message ? root.lock.message
            : root.lock && root.lock.fingerprintAvailable ? I18n.tr("Touch the sensor")
            : I18n.tr("Password")
        color: root.state_ === "failed" && pill.lit === 0 ? root.red : root.quiet
        font.family: Tokens.ui
        font.pixelSize: 14
    }
}
