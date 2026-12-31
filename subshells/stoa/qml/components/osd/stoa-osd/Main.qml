import QtQuick
import Ryoku.Ui.Singletons
import shell.services as Ryoku
import "../../../kit"

// A slip with a giant number; hairlines stand up as far as the level goes.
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
    implicitWidth: Look.px(460); implicitHeight: Look.px(170)     // the empty foot keeps it above the dock
    Accessible.role: Accessible.ProgressBar; Accessible.name: kind + " " + label
    readonly property bool level: kind === "volume" || kind === "mic" || kind === "brightness"
    readonly property int percent: Math.round(value * 100)
    readonly property bool quiet: muted && kind !== "brightness"
    readonly property string word: kind === "volume" ? (quiet ? I18n.tr("Muted") : I18n.tr("Volume")) : kind === "mic" ? (quiet ? I18n.tr("Microphone off") : I18n.tr("Microphone")) : kind === "brightness" ? I18n.tr("Brightness") : kind === "keyboard" ? I18n.tr("Keyboard") : ""
    property real k: 0
    state: shown ? "up" : ""
    states: State { name: "up"; PropertyChanges { root.k: 1 } }
    transitions: [
        Transition { to: "up"; NumberAnimation { property: "k"; duration: Look.ms(240); easing.type: Easing.BezierSpline; easing.bezierCurve: Look.enter } },
        Transition { from: "up"; NumberAnimation { property: "k"; duration: Look.ms(150); easing.type: Easing.BezierSpline; easing.bezierCurve: Look.leave } }
    ]
    property real jolt: 0
    onQuietChanged: if (quiet && !Look.still) shake.restart()
    SequentialAnimation { id: shake; onRunningChanged: Look.boil(root, running); NumberAnimation { target: root; property: "jolt"; to: 1; duration: 60 } PauseAnimation { duration: 180 } NumberAnimation { target: root; property: "jolt"; to: 0; duration: 140 } }
    Component.onDestruction: Look.boil(root, false)
    Item {
        x: (parent.width - width) / 2; y: Look.px(12); width: Look.px(430); height: Look.px(96) * root.k; clip: true
        Slip {
            marks: false; width: parent.width; height: Look.px(96)
            Worn { id: num; visible: root.level; x: Look.px(16); y: Look.px(14); height: Look.px(68); width: Math.min(Look.px(104), height * aspect); text: String(root.percent); color: root.percent > 100 ? "#E0302F" : root.quiet ? Look.dim : Look.paper; amount: Prefs.wear * 0.7; tear: root.jolt }
            Rectangle { visible: root.level; x: Look.px(134); y: Look.px(14); width: 1; height: Look.px(68); color: Look.line }
            Say { visible: root.level; x: Look.px(150); y: Look.px(12); voice: "micro"; text: root.word }
            Rake { visible: root.level; x: Look.px(150); y: Look.px(34); width: Look.px(262); height: Look.px(46); value: root.value; to: root.maxValue || 1; ink: root.quiet ? Look.dim : root.percent > 100 ? Look.red : Look.paper; count: 52; enabled: false }
            Column { visible: !root.level; anchors.verticalCenter: parent.verticalCenter; x: Look.px(20); width: parent.width - 2 * x; Say { visible: text !== ""; voice: "micro"; text: root.word } Say { width: parent.width; voice: "gothic"; size: 46; text: root.label } }
        }
    }
    Rectangle { visible: root.k > 0 && root.k < 1; x: (parent.width - width) / 2; width: Look.px(430); height: Look.px(2); y: Look.px(12) + Look.px(96) * root.k; color: Look.paper }
}
