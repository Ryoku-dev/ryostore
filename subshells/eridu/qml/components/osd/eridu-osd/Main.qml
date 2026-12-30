import QtQuick
import Ryoku.Ui.Singletons
import shell.services as Ryoku
import "../../../kit"

// The leaning meter: icon disk, segmented bar that fills cell by cell, a heavy number that rolls.
Item {
    id: root
    property string kind: "volume"
    property var screen: null
    property real us: 1
    property bool shown: false
    property real value: 0
    property real maxValue: 1
    property bool muted: false
    property string icon: ""
    property url iconSource: ""
    property string label: ""
    readonly property string placement: "bottom"

    implicitWidth: Look.px(452); implicitHeight: Look.px(150)    // the empty foot keeps it above the dock
    Accessible.role: Accessible.ProgressBar
    Accessible.name: kind + " " + label

    readonly property bool level: kind === "volume" || kind === "mic" || kind === "brightness"
    readonly property int percent: Math.round(value * 100)
    readonly property bool quiet: muted && kind !== "brightness"
    readonly property bool over: percent > 100
    readonly property color tone: quiet ? Look.mute : over ? Look.orange : Look.voltA
    readonly property string glyph: kind === "brightness" ? (percent > 50 ? "light_mode" : "brightness_5")
        : kind === "mic" ? (quiet ? "mic_off" : "mic")
        : kind === "keyboard" ? "keyboard" : kind === "lock" ? "lock"
        : quiet || percent === 0 ? "volume_off" : percent > 50 ? "volume_up" : "volume_down"

    property real reveal: 0
    state: shown ? "up" : ""
    states: State { name: "up"; PropertyChanges { root.reveal: 1 } }
    transitions: [
        Transition { to: "up"; NumberAnimation { property: "reveal"; duration: Look.ms(100); easing.type: Easing.BezierSpline; easing.bezierCurve: Look.enter } },
        Transition { from: "up"; NumberAnimation { property: "reveal"; duration: Look.ms(150); easing.type: Easing.BezierSpline; easing.bezierCurve: Look.leave } }
    ]
    onQuietChanged: if (quiet && !Look.still) shake.restart()
    SequentialAnimation {
        id: shake
        NumberAnimation { target: body; property: "jolt"; to: -9; duration: 40 }
        NumberAnimation { target: body; property: "jolt"; to: 8; duration: 60 }
        NumberAnimation { target: body; property: "jolt"; to: -5; duration: 55 }
        NumberAnimation { target: body; property: "jolt"; to: 0; duration: 60 }
    }

    Item {
        id: body
        property real jolt: 0
        width: Look.px(420); height: Look.px(64)
        x: (parent.width - width) / 2 + jolt
        y: Look.px(10) + (1 - root.reveal) * Look.px(20)
        opacity: root.reveal
        scale: 0.92 + 0.08 * root.reveal

        Slab { anchors.fill: parent; lean: 0.3; radius: height / 2; color: Look.hair }
        Slab { anchors.fill: parent; anchors.margins: 1; lean: 0.3; radius: height / 2; color: root.over ? Look.orange : Look.rim }
        Slab { anchors.fill: parent; anchors.margins: Look.px(5); lean: 0.3; radius: height / 2; color: Look.void_ }
        Pattern { anchors.fill: parent; anchors.leftMargin: Look.px(30); anchors.rightMargin: Look.px(30); anchors.topMargin: Look.px(10); anchors.bottomMargin: Look.px(10) }

        Rectangle {
            id: disk
            x: Look.px(10); width: Look.px(46); height: width; radius: width / 2; anchors.verticalCenter: parent.verticalCenter
            color: root.tone
            Behavior on color { ColorAnimation { duration: Look.snap } }
            Icon { anchors.centerIn: parent; name: root.glyph; size: 27; color: Look.readable(disk.color) }
        }

        Meter {
            visible: root.level
            anchors { left: disk.right; leftMargin: Look.px(18); verticalCenter: parent.verticalCenter }
            width: Look.px(242); height: Look.px(22); count: 20
            part: root.value / (root.maxValue || 1)
            tone: root.tone
            rest: Look.shell
            gap: Look.px(4)
        }
        // the number: each digit rolls on its own drum
        Row {
            visible: root.level
            anchors { right: parent.right; rightMargin: Look.px(24); verticalCenter: parent.verticalCenter }
            Repeater {
                model: 3
                Item {
                    id: drum
                    required property int index
                    readonly property int place: [100, 10, 1][index]
                    readonly property int digit: Math.floor(root.percent / place) % 10
                    width: Look.px(19); height: Look.px(44); clip: true
                    visible: root.percent >= place || place === 1
                    Column {
                        y: -drum.digit * drum.height
                        Behavior on y { NumberAnimation { duration: Look.quick; easing.type: Easing.OutCubic } }
                        Repeater {
                            model: 10
                            Say { required property int index; width: drum.width; height: drum.height; horizontalAlignment: Text.AlignHCenter; voice: "stamp"; size: 36; text: index; color: root.quiet ? Look.mute : root.over ? Look.orange : Look.paper }
                        }
                    }
                }
            }
        }
        // layouts and locks are a word, not a level
        Say {
            visible: !root.level
            anchors { left: disk.right; leftMargin: Look.px(18); right: parent.right; rightMargin: Look.px(28); verticalCenter: parent.verticalCenter }
            voice: "act"; size: 22; text: root.label
        }
    }
}
