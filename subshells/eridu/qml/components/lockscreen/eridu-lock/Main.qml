import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Io
import Ryoku.Ui.Singletons
import shell.services as Ryoku
import "../../../kit"

// The loading screen as a lock: a leaning black column on the left, the wallpaper grey until you type.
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
    readonly property bool awake: input.text !== "" || busy || opened
    readonly property var who: Agents.current
    readonly property color tone: Agents.accent
    // drawn for 1920x1080, then fitted to the screen
    readonly property real u: Math.max(0.1, Math.min(width / 1920, height / 1080))
    function d(n) { return Look.px(n) }

    function send() { if (root.lock && !root.busy && !root.opened && input.text !== "") root.lock.authenticate(input.text) }
    onState_Changed: {
        if (state_ === "failed") { input.clear(); glitch.restart(); shake.restart() }
        input.forceActiveFocus()
    }
    Component.onCompleted: { input.forceActiveFocus(); intro.start() }
    onActiveFocusChanged: if (activeFocus) input.forceActiveFocus()
    MouseArea { anchors.fill: parent; onClicked: input.forceActiveFocus() }

    property real come: 0
    NumberAnimation { id: intro; target: root; property: "come"; to: 1; duration: Look.ms(340); easing.type: Easing.BezierSpline; easing.bezierCurve: Look.enter }
    Component.onDestruction: intro.stop()
    property real gone: opened ? 1 : 0
    Behavior on gone { NumberAnimation { duration: Look.ms(300); easing.type: Easing.BezierSpline; easing.bezierCurve: Look.leave } }
    property real colour: awake ? 1 : 0
    Behavior on colour { NumberAnimation { duration: Look.ms(420); easing.type: Easing.OutCubic } }

    // ---- wallpaper
    readonly property string stateDir: Quickshell.env("XDG_STATE_HOME") || (Quickshell.env("HOME") + "/.local/state")
    property string wall: ""
    FileView {
        id: wallFile
        path: root.stateDir + "/ryoku-wallpaper"
        printErrors: false
        onLoaded: {
            const p = text().trim();
            root.wall = /\.(mp4|webm|mkv|mov)$/i.test(p) ? root.stateDir + "/ryoku-live-frame.png" : p;
        }
    }
    Rectangle { anchors.fill: parent; color: "#0C0C0C" }
    Image {
        id: paper
        anchors.fill: parent
        source: root.wall ? "file://" + root.wall : ""
        fillMode: Image.PreserveAspectCrop; asynchronous: true
        sourceSize: Qt.size(root.width, root.height)
        layer.enabled: root.colour < 1
        layer.effect: MultiEffect { saturation: root.colour - 1; brightness: -0.04 * (1 - root.colour) }
    }

    Item {
        id: canvas
        width: root.width / root.u; height: root.height / root.u
        scale: root.u; transformOrigin: Item.TopLeft

        // ---- the agent on their slab
        Item {
            id: agent
            width: root.d(660); height: parent.height
            x: parent.width - width - root.d(150) + (1 - root.come) * root.d(260) + root.gone * width
            visible: root.who.id !== ""
            Slab {
                x: root.d(150); width: root.d(430); height: parent.height + root.d(60); y: -root.d(30)
                lean: 0.22; radius: 0; color: "#000000"
            }
            Slab {
                x: root.d(166); width: root.d(398); height: parent.height + root.d(60); y: -root.d(30)
                lean: 0.22; radius: 0; color: Qt.darker(root.tone, 1.25)
            }
            // sprocket holes down both edges of the strip
            Repeater {
                model: Math.ceil(agent.height / root.d(64)) * 2
                Slab {
                    required property int index
                    readonly property real row: Math.floor(index / 2) * root.d(64)
                    width: root.d(22); height: root.d(34); lean: 0.22; radius: root.d(5); color: "#C8000000"
                    x: root.d(index % 2 ? 522 : 184) + 0.22 * (agent.height / 2 - row - height / 2)
                    y: row + root.d(12)
                }
            }
            Say {
                voice: "anton"; size: 250; text: root.who.name.toUpperCase()
                color: "#ffffff"; opacity: 0.16; rotation: -90
                anchors.centerIn: parent; anchors.verticalCenterOffset: -root.d(170); width: implicitWidth
            }
            Image {
                id: face
                width: root.d(720); height: width * 1.25
                anchors { horizontalCenter: parent.horizontalCenter; horizontalCenterOffset: root.d(20); bottom: parent.bottom; bottomMargin: -root.d(20) }
                source: root.who.id ? Qt.resolvedUrl("../../../select/faces/" + root.who.id + ".webp") : ""
                asynchronous: true; mipmap: true; fillMode: Image.PreserveAspectFit
            }
            Capsule {
                anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: root.d(46) }
                width: tag.width + root.d(64); height: root.d(70)
                Row {
                    id: tag
                    anchors.centerIn: parent; spacing: root.d(14)
                    Element { kind: root.who.element; size: 28; anchors.verticalCenter: parent.verticalCenter }
                    Column {
                        Say { voice: "act"; size: 22; text: root.who.name }
                        Say { voice: "micro"; size: 13; text: root.who.faction }
                    }
                }
            }
        }

        // ---- the column
        Item {
            id: column
            width: root.d(660); height: parent.height
            x: -(1 - root.come) * width - root.gone * (width + root.d(140))
            Slab { width: parent.width + root.d(130); height: parent.height + root.d(40); x: -root.d(130); y: -root.d(20); lean: 0.12; radius: 0; color: root.failed ? Look.danger : Look.voltA; Behavior on color { ColorAnimation { duration: Look.snap } } }
            Slab { width: parent.width + root.d(116); height: parent.height + root.d(40); x: -root.d(130); y: -root.d(20); lean: 0.12; radius: 0; color: "#000000" }

            Column {
                x: root.d(56); y: root.d(62)
                width: parent.width - root.d(150)
                spacing: root.d(2)
                Row {
                    spacing: root.d(10)
                    Say { voice: "stamp"; size: 30; text: "ERIDU"; color: "#ffffff" }
                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: lk.width + root.d(20); height: root.d(26); radius: height / 2; color: Look.voltA
                        Say { id: lk; anchors.centerIn: parent; voice: "act"; size: 13; text: root.opened ? I18n.tr("Welcome back") : I18n.tr("Locked"); color: Look.onVolt }
                    }
                }
                Item { width: 1; height: root.d(34) }
                Say { voice: "stamp"; size: 210; text: Prefs.hhmm(clock.date); color: "#ffffff"; width: parent.width; fontSizeMode: Text.HorizontalFit; height: root.d(214) }
                Say { voice: "title"; size: 30; text: clock.date.toLocaleDateString(Qt.locale(), "dddd d MMMM"); color: "#ffffff"; width: parent.width }
                Say {
                    width: parent.width; size: 16; color: "#A4A4A5"; wrapMode: Text.WordWrap; maximumLineCount: 2
                    text: [I18n.tr("Stretch your legs. The city can wait."), I18n.tr("Drink some water before you dive back in."), I18n.tr("Your windows are right where you left them."), I18n.tr("Rest the eyes. Look at something far away."), I18n.tr("A short break is still part of the job."), I18n.tr("Snacks first. Work after."), I18n.tr("Nobody touches your desk while this is up.")][clock.date.getDay()]
                }
            }

            // ---- the password
            Column {
                x: root.d(48); y: root.d(560)
                width: root.d(500)
                spacing: root.d(10)
                Say { x: root.d(10); voice: "micro"; size: 15; text: root.lock?.user ?? "" }
                Item {
                    id: field
                    width: parent.width; height: root.d(76)
                    transform: Translate { id: jolt }
                    SequentialAnimation {
                        id: shake
                        NumberAnimation { target: jolt; property: "x"; to: -root.d(20); duration: Look.ms(45) }
                        NumberAnimation { target: jolt; property: "x"; to: root.d(16); duration: Look.ms(70) }
                        NumberAnimation { target: jolt; property: "x"; to: -root.d(9); duration: Look.ms(60) }
                        NumberAnimation { target: jolt; property: "x"; to: 0; duration: Look.ms(55) }
                    }
                    Capsule {
                        anchors.fill: parent; rim: root.d(6); dotted: true
                        rimColor: root.failed ? Look.danger : root.opened ? Look.voltA : input.text !== "" ? Look.voltA : Look.rim
                        fill: root.opened ? Look.voltA : "#0C0C0C"
                    }
                    TextInput {
                        id: input
                        anchors { fill: parent; leftMargin: root.d(36); rightMargin: root.d(84) }
                        focus: true
                        echoMode: TextInput.NoEcho
                        readOnly: root.busy || root.opened
                        cursorVisible: false; cursorDelegate: Item {}
                        Accessible.name: I18n.tr("Password"); Accessible.passwordEdit: true
                        onAccepted: root.send()
                        Keys.onEscapePressed: clear()
                    }
                    Say {
                        x: root.d(36); anchors.verticalCenter: parent.verticalCenter
                        visible: input.text === "" && !root.busy && !root.opened
                        voice: "act"; size: 19; color: "#7A7A7A"
                        text: I18n.tr("Type your password")
                    }
                    Row {
                        x: root.d(36); anchors.verticalCenter: parent.verticalCenter
                        spacing: root.d(6)
                        visible: !root.opened
                        Repeater {
                            model: Math.min(input.text.length, 18)
                            Rectangle {
                                id: disc
                                required property int index
                                width: root.d(14); height: width; radius: width / 2; color: "#F4F4F4"
                                NumberAnimation on scale { from: 0.2; to: 1; duration: Look.ms(160); easing.type: Easing.OutBack }
                                SequentialAnimation on y {
                                    running: root.busy && !Look.calm; loops: Animation.Infinite
                                    onRunningChanged: if (!running) disc.y = 0
                                    PauseAnimation { duration: disc.index * 40 }
                                    NumberAnimation { to: -root.d(9); duration: 160; easing.type: Easing.OutQuad }
                                    NumberAnimation { to: 0; duration: 160; easing.type: Easing.InQuad }
                                    PauseAnimation { duration: (18 - disc.index) * 40 }
                                }
                            }
                        }
                    }
                    Say { visible: root.opened; anchors.centerIn: parent; voice: "act"; size: 22; text: I18n.tr("Come on in"); color: Look.onVolt }
                    Rectangle {
                        width: root.d(52); height: width; radius: width / 2
                        anchors { right: parent.right; rightMargin: root.d(12); verticalCenter: parent.verticalCenter }
                        color: input.text !== "" || root.busy ? Look.voltA : "#222222"
                        visible: !root.opened
                        Behavior on color { ColorAnimation { duration: Look.snap } }
                        Icon { anchors.centerIn: parent; name: "arrow_forward"; size: 26; color: input.text !== "" || root.busy ? Look.onVolt : "#7A7A7A" }
                        Accessible.role: Accessible.Button; Accessible.name: I18n.tr("Unlock")
                        TapHandler { onTapped: root.send() }
                        HoverHandler { cursorShape: Qt.PointingHandCursor }
                    }
                }
                Row {
                    x: root.d(10); spacing: root.d(8)
                    height: root.d(24)
                    Icon { visible: hint.fingerOnly; name: "fingerprint"; size: 20; color: Look.voltA; anchors.verticalCenter: parent.verticalCenter }
                    Say {
                        id: hint
                        readonly property bool fingerOnly: !root.failed && !root.busy && !root.opened && !!root.lock?.fingerprintAvailable
                        anchors.verticalCenter: parent.verticalCenter
                        size: 15; color: root.failed ? "#FF5B45" : "#A4A4A5"
                        text: root.failed ? (root.lock?.message || I18n.tr("Wrong password")) : root.busy ? I18n.tr("Checking…") : fingerOnly ? I18n.tr("or touch the sensor") : ""
                    }
                }
            }

            // ---- what plays
            Capsule {
                id: media
                readonly property var p: Ryoku.Media.present ? Ryoku.Media.player : null
                visible: p !== null
                x: root.d(48); y: parent.height - root.d(256)
                width: root.d(486); height: root.d(76)
                Column {
                    x: root.d(28); anchors.verticalCenter: parent.verticalCenter
                    width: parent.width - root.d(206)
                    Say { width: parent.width; size: 16; font.weight: Font.Bold; text: media.p?.trackTitle ?? ""; color: "#ffffff" }
                    Say { width: parent.width; size: 13; text: media.p?.trackArtist ?? ""; color: "#A4A4A5" }
                }
                Row {
                    anchors { right: parent.right; rightMargin: root.d(12); verticalCenter: parent.verticalCenter }
                    spacing: root.d(6)
                    Dial { size: 42; icon: "skip_previous"; tip: I18n.tr("Previous"); onClicked: { media.p?.previous(); input.forceActiveFocus() } }
                    Dial { size: 50; icon: media.p?.isPlaying ? "pause" : "play_arrow"; tip: I18n.tr("Play or pause"); onClicked: { media.p?.togglePlaying(); input.forceActiveFocus() } }
                    Dial { size: 42; icon: "skip_next"; tip: I18n.tr("Next"); onClicked: { media.p?.next(); input.forceActiveFocus() } }
                }
            }

            // ---- No.29 DECEMBER and the status discs
            Row {
                x: root.d(56); y: parent.height - root.d(138)
                spacing: root.d(14)
                Say { voice: "stamp"; size: 34; text: "No." + clock.date.getDate(); color: "#ffffff" }
                Say { anchors.verticalCenter: parent.verticalCenter; voice: "micro"; size: 17; text: clock.date.toLocaleDateString(Qt.locale(), "MMMM") }
                Item { width: root.d(10); height: 1 }
                component Pip: Rectangle {
                    property string icon: ""
                    property string words: ""
                    height: root.d(34); width: words ? row.width + root.d(22) : height; radius: height / 2
                    color: "#161616"
                    anchors.verticalCenter: parent.verticalCenter
                    Row {
                        id: row
                        anchors.centerIn: parent; spacing: root.d(5)
                        Icon { name: parent.parent.icon; size: 19; color: "#F4F4F4" }
                        Say { visible: text !== ""; voice: "digits"; size: 15; text: parent.parent.words; color: "#F4F4F4"; anchors.verticalCenter: parent.verticalCenter }
                    }
                }
                Pip { visible: Ryoku.Battery.present; icon: Ryoku.Battery.charging ? "bolt" : "battery_full"; words: Ryoku.Battery.pct + "%" }
                Pip { icon: Ryoku.Network.kind === "wifi" ? "wifi" : Ryoku.Network.kind === "" ? "wifi_off" : "lan" }
                Pip { visible: words !== ""; icon: "keyboard"; words: (Ryoku.KeyboardLayout.variant || "").slice(0, 2).toUpperCase() }
            }
        }

        // ---- NOW LOCKED
        Column {
            anchors { left: column.right; leftMargin: root.d(20); bottom: parent.bottom; bottomMargin: root.d(36) }
            opacity: root.come * (1 - root.gone)
            Say { voice: "stamp"; size: 54; text: root.opened ? I18n.tr("WELCOME BACK") : I18n.tr("NOW LOCKED"); color: "#ffffff"; style: Text.Outline; styleColor: "#000000" }
            Say { voice: "micro"; size: 14; font.letterSpacing: root.d(8); text: I18n.tr("Hold on a moment"); color: "#ffffff"; style: Text.Outline; styleColor: "#000000" }
        }

        // ---- a wrong password tears the picture once
        Item {
            id: tear
            anchors.fill: parent
            property int step: 0
            visible: step > 0
            SequentialAnimation {
                id: glitch
                PropertyAction { target: tear; property: "step"; value: 1 }
                PauseAnimation { duration: Look.ms(50) }
                PropertyAction { target: tear; property: "step"; value: 2 }
                PauseAnimation { duration: Look.ms(50) }
                PropertyAction { target: tear; property: "step"; value: 3 }
                PauseAnimation { duration: Look.ms(40) }
                PropertyAction { target: tear; property: "step"; value: 0 }
            }
            Repeater {
                model: 7
                Item {
                    required property int index
                    readonly property real at: ((index * 0.173 + tear.step * 0.29) % 1) * tear.height
                    readonly property real off: ((index + tear.step) % 2 ? 1 : -1) * root.d(20 + index * 9)
                    y: at; width: tear.width; height: root.d(5 + (index * 7) % 22)
                    Rectangle { width: parent.width; height: parent.height; x: parent.off; color: "#38FF2040" }
                    Rectangle { width: parent.width; height: parent.height / 2; x: -parent.off; color: "#3010E0FF" }
                }
            }
        }

        Rectangle {
            anchors.fill: parent; color: Look.voltA; opacity: 0
            SequentialAnimation on opacity { running: root.opened; NumberAnimation { from: 0.85; to: 0; duration: Look.ms(260); easing.type: Easing.OutQuad } }
        }
    }

    SystemClock { id: clock; precision: SystemClock.Minutes }
}
