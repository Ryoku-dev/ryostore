import QtQuick
import Quickshell
import Ryoku.Ui.Singletons
import shell.services as Ryoku
import "../../../kit"

// Preault's Silence keeps the screen. The hour stands as tall as the wall, a strip over the eyes says how it goes,
// and every character you type is one stroke of a pen.
FocusScope {
    id: root
    property var screen: null
    property var lock: null
    readonly property bool lockReady: true
    anchors.fill: parent
    focus: true
    clip: true
    readonly property string state_: lock?.state ?? "idle"
    readonly property bool busy: state_ === "busy"
    readonly property bool opened: state_ === "ok"
    readonly property bool failed: state_ === "failed" && input.text === ""
    readonly property bool tall: height > width
    readonly property real u: tall ? Math.min(width / 1080, height / 1920) : Math.min(width / 1920, height / 1080)      // drawn for 1920x1080
    function d(n) { return n * u }
    function send() { if (root.lock && !root.busy && !root.opened && input.text !== "") root.lock.authenticate(input.text) }
    onState_Changed: { if (state_ === "failed") { input.clear(); rip.restart() } input.forceActiveFocus() }
    Component.onCompleted: { input.forceActiveFocus(); intro.start() }
    onActiveFocusChanged: if (activeFocus) input.forceActiveFocus()
    MouseArea { anchors.fill: parent; onClicked: input.forceActiveFocus() }
    SystemClock { id: clock; precision: SystemClock.Seconds }
    readonly property string hh: Prefs.hhmm(clock.date).split(":")[0].padStart(2, Prefs.half ? " " : "0").trim()
    readonly property string mm: Qt.formatTime(clock.date, "mm")

    property real come: 0
    NumberAnimation { id: intro; target: root; property: "come"; from: 0; to: 1; duration: Look.ms(720); easing.type: Easing.BezierSpline; easing.bezierCurve: Look.enter }
    Component.onDestruction: intro.stop()
    property real gone: opened ? 1 : 0
    Behavior on gone { NumberAnimation { duration: Look.ms(300); easing.type: Easing.InCubic } }
    property real tear: 0
    SequentialAnimation { id: rip; NumberAnimation { target: root; property: "tear"; to: 1; duration: 40 } NumberAnimation { target: root; property: "tear"; to: 0.5; duration: Look.ms(120) } NumberAnimation { target: root; property: "tear"; to: 0; duration: Look.ms(260) } }

    Rectangle { anchors.fill: parent; color: Look.ground }
    Dust { anchors.fill: parent; opacity: 0.7 }

    // ---- the figure, and the rings around it that turn once a minute
    Item {
        id: figure
        readonly property real size: root.tall ? root.width * 0.94 : Math.min(root.height * 0.94, root.width * 0.54)
        width: size; height: size
        x: root.tall ? (root.width - size) / 2 : root.width - size - root.d(46) + root.gone * root.d(300)
        y: root.tall ? root.height - size - root.d(330) : (root.height - size) / 2
        opacity: 1 - root.gone
        Repeater {
            model: 60
            Item {
                required property int index
                anchors.fill: parent; rotation: index * 6
                Rectangle { antialiasing: true; anchors.horizontalCenter: parent.horizontalCenter; y: -root.d(index === clock.seconds ? 26 : 10); width: Math.max(1.6, root.d(index % 5 === 0 ? 3.4 : 2)); height: root.d(index === clock.seconds ? 30 : index % 5 === 0 ? 14 : 8); color: index <= clock.seconds ? Look.paper : Look.line; Behavior on height { NumberAnimation { duration: Look.quick } } Behavior on y { NumberAnimation { duration: Look.quick } } }
            }
        }
        Etching { id: face; anchors.fill: parent; anchors.margins: root.d(16); source: Look.art("silence"); how: "grain"; whole: true; shown: root.come; tear: root.tear * 0.5; light: root.failed ? "#E0302F" : Look.stone }
        // the strip over the eyes
        Rectangle {
            id: strip
            readonly property string words: root.opened ? I18n.tr("Open") : root.busy ? I18n.tr("Checking") : root.failed ? I18n.tr("Wrong password") : input.text !== "" ? I18n.tr("Go on") : I18n.tr("Locked")
            width: parent.width * 0.52 * Math.max(0, Math.min(1, root.come * 2 - 1)); height: root.d(76); x: parent.width * 0.255 + (root.failed ? (root.tear * root.d(40)) : 0); y: parent.height * 0.365 - height / 2 - (input.text !== "" && !root.busy ? root.d(150) : 0)
            color: root.failed ? Look.red : Look.paper; clip: true; rotation: root.failed ? -3 : input.text !== "" && !root.busy ? 2 : 0
            Behavior on y { NumberAnimation { duration: Look.ms(380); easing.type: Easing.OutBack } }
            Behavior on rotation { NumberAnimation { duration: Look.swift } }
            Worn { anchors.centerIn: parent; height: root.d(50); width: Math.min(strip.width - root.d(30), height * aspect * 1.25); text: strip.words; color: root.failed ? "#FFFFFF" : Look.ground; tear: root.tear }
        }
    }

    // ---- the hour, as tall as the wall
    Item {
        id: hour
        x: root.d(root.tall ? 60 : 70) - root.gone * root.d(400); y: root.d(60)
        width: root.tall ? root.width - 2 * x : root.width - figure.size - root.d(190); height: root.tall ? root.d(560) : root.height - y - root.d(300); opacity: 1 - root.gone
        readonly property real each: (height - root.d(22)) / 2
        Worn { width: root.tall ? parent.width * 0.48 : parent.width; height: root.tall ? parent.height : hour.each; text: root.hh; shown: root.come; tear: root.tear * 0.4 }
        Worn { x: root.tall ? parent.width * 0.52 : 0; y: root.tall ? 0 : hour.each + root.d(22); width: root.tall ? parent.width * 0.48 : parent.width; height: root.tall ? parent.height : hour.each; text: root.mm; shown: Math.max(0, root.come * 1.3 - 0.3); tear: root.tear * 0.4; onTextChanged: turn.restart(); NumberAnimation on tear { id: turn; running: false; from: 1; to: 0; duration: Look.ms(420) } }
    }
    // ---- the password
    Item {
        id: below
        x: hour.x; width: root.tall ? hour.width : hour.width; y: root.height - height - root.d(56); height: root.d(200); opacity: Math.max(0, root.come * 2 - 1) * (1 - root.gone)
        Say { voice: "wide"; size: 1; font.pixelSize: root.d(30); text: clock.date.toLocaleDateString(Qt.locale(), "dddd d MMMM"); width: parent.width - root.d(150) }
        Barcode { anchors.right: parent.right; width: root.d(130); height: root.d(34); text: Qt.formatTime(clock.date, "HHmm") }
        TextInput {
            id: input
            y: root.d(66); width: parent.width; height: root.d(70); focus: true; echoMode: TextInput.NoEcho; readOnly: root.busy || root.opened; cursorVisible: false; cursorDelegate: Item {}
            Accessible.name: I18n.tr("Password"); Accessible.passwordEdit: true
            onAccepted: root.send()
            Keys.onEscapePressed: clear()
        }
        Tally { x: root.d(8); y: root.d(72); height: root.d(50); count: input.text.length; most: 60; ink: Look.paper }
        Say { visible: input.text === "" && !root.busy && !root.opened; y: root.d(78); font.pixelSize: root.d(34); voice: "serif"; color: root.failed ? "#E0302F" : Look.ash; width: parent.width; text: root.failed ? (root.lock?.message || I18n.tr("That was not it. Try again.")) : root.lock?.fingerprintAvailable ? I18n.tr("%1, type your password or touch the sensor").arg(root.lock?.user ?? "") : I18n.tr("%1, type your password").arg(root.lock?.user ?? "") }
        Scrawl { kind: "line"; y: root.d(132); width: parent.width; height: root.d(14); thick: root.d(3); hot: root.busy || input.text !== ""; ink: root.failed ? Look.red : Look.paper; seed: 4 }
        Row {
            anchors.bottom: parent.bottom; spacing: root.d(26); height: root.d(28)
            component Fact: Say { voice: "micro"; font.pixelSize: root.d(15); anchors.verticalCenter: parent.verticalCenter }
            Fact { visible: Ryoku.Battery.present; text: (Ryoku.Battery.charging ? I18n.tr("Charging %1") : I18n.tr("Battery %1")).arg(Ryoku.Battery.pct); color: Ryoku.Battery.pct < 15 && !Ryoku.Battery.charging ? "#E0302F" : Look.ash }
            Fact { text: Ryoku.Network.kind === "wifi" ? Ryoku.Network.activeSsid || I18n.tr("Wi-Fi") : Ryoku.Network.kind === "" ? I18n.tr("Offline") : I18n.tr("Wired") }
            Fact { visible: text !== ""; text: (Ryoku.KeyboardLayout.variant || "").toUpperCase() }
        }
        // what plays
        Row {
            readonly property var p: Ryoku.Media.present ? Ryoku.Media.player : null
            id: media
            visible: p !== null; anchors { right: parent.right; bottom: parent.bottom } spacing: root.d(8); height: root.d(28)
            Say { font.pixelSize: root.d(17); anchors.verticalCenter: parent.verticalCenter; text: media.p?.trackTitle ?? ""; width: Math.min(implicitWidth, root.d(260)) }
            Repeater {
                model: [["skip_previous", I18n.tr("Previous"), () => media.p?.previous()], [media.p?.isPlaying ? "pause" : "play_arrow", I18n.tr("Play or pause"), () => media.p?.togglePlaying()], ["skip_next", I18n.tr("Next"), () => media.p?.next()]]
                Item { required property var modelData; width: root.d(30); height: root.d(28); Accessible.role: Accessible.Button; Accessible.name: modelData[1]; Icon { anchors.centerIn: parent; name: modelData[0]; size: 1; font.pixelSize: root.d(26); color: mm_.containsMouse ? Look.paper : Look.ash } MouseArea { id: mm_; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: { modelData[2](); input.forceActiveFocus() } } }
            }
        }
    }
}
