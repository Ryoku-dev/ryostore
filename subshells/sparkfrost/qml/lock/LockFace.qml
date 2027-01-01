pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Window
import QtQuick.Effects
import Quickshell
import "../common"

// What the lock screen shows: the edition's scene, a large clock, you, and a line
// where each key you type sets an ice star. It only draws and asks; whether
// the password is right is told to it from outside (`state`).
FocusScope {
    id: root

    // "idle" | "busy" | "failed" | "ok"
    property string phase: "idle"
    property string message: ""
    property string user: ""
    // The keyboard is on the prompt.
    readonly property bool ready: field.activeFocus
    signal entered(string password)
    // The first key of a word.
    signal began
    // The wall clock's seconds for the scene, set from outside; -1: its own.
    property real drive: -1

    // The shell's copy, taken apart after unlocking: no entrance, no field.
    property bool still: false
    // The painting behind has been read from the disk.
    readonly property bool painted: sky.come
    readonly property real k: Math.max(0.5, Math.min(root.width / 1920, root.height / 1080)) * Math.min(1.15, Theme.zoom)
    // The middle of the clock, and of the dial or the sun round it.
    readonly property real cy: root.height * 0.4
    readonly property bool open: root.phase === "ok"
    property var now: new Date()
    property point look: Qt.point(0, 0)
    readonly property string avatar: {
        const p = String(Settings.o.avatar ?? "").replace(/^~/, Quickshell.env("HOME") ?? "");
        return p === "" ? "" : "file://" + p.split("/").map(encodeURIComponent).join("/");
    }

    focus: true

    function clear() {
        field.clear();
    }
    onPhaseChanged: {
        if (root.phase === "failed") {
            field.clear();
            shake.restart();
            crack.restart();
        }
    }
    // The clock steps with the second, and rests while nobody can see it.
    function blend(a, b, f) {
        return Qt.rgba(a.r + (b.r - a.r) * f, a.g + (b.g - a.g) * f, a.b + (b.b - a.b) * f, 1);
    }
    function tick() {
        root.now = new Date();
        step.interval = 1005 - root.now.getMilliseconds();
    }
    onVisibleChanged: if (root.visible)
        root.tick()
    Component.onCompleted: {
        if (!root.still)
            Theme.night = true;
        root.tick();
    }
    Timer {
        id: step
        interval: 1000
        running: root.visible
        repeat: true
        onTriggered: root.tick()
    }

    Rectangle {
        anchors.fill: parent
        color: Theme.deepest
    }
    LockSky {
        id: sky
        anchors.fill: parent
        now: root.now
        aim: root.look
        drive: root.drive
        want: !root.still
        unit: 1080 * root.k
        centre: Qt.vector2d(root.width / 2, root.cy)
        grown: root.still ? 1 : come.sky
        busy: root.phase === "busy" ? 1 : root.open ? 0.6 : 0
        bad: cracks.opacity
        Behavior on busy {
            NumberAnimation {
                duration: Theme.t300
            }
        }
    }
    LockDress {
        anchors.fill: parent
        now: root.now
        k: root.k
        p: root.still ? 1 : come.sky
    }
    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: typing.running ? Qt.BlankCursor : Qt.ArrowCursor
        onPositionChanged: mouse => root.look = Qt.point(mouse.x / Math.max(1, width) * 2 - 1, mouse.y / Math.max(1, height) * 2 - 1)
        onPressed: field.forceActiveFocus()
    }
    Timer {
        id: typing
        interval: 4000
    }

    Item {
        id: middle
        property real push: 0
        // Its own middle is the clock's.
        x: (root.width - width) / 2 + middle.push
        y: root.cy - height / 2
        width: 720
        height: 560
        scale: root.k
        opacity: root.still ? 1 : come.p

        // ── The time
        // Cut letters, lit from above, with a shade that lifts them off any
        // picture. Drawn anew once a minute.
        FontLoader {
            id: cut
            source: Qt.resolvedUrl("../assets/fonts/Cinzel.ttf")
        }
        Item {
            id: clock
            anchors.horizontalCenter: parent.horizontalCenter
            y: 262 - height / 2
            width: 700
            height: 210

            Txt {
                id: digits
                anchors.fill: parent
                visible: false
                layer.enabled: true
                layer.smooth: true
                layer.textureSize: Qt.size(clock.width * root.k * Screen.devicePixelRatio, clock.height * root.k * Screen.devicePixelRatio)
                horizontalAlignment: Text.AlignHCenter
                text: I18n.time(root.now, false)
                font.family: cut.status === FontLoader.Ready ? cut.font.family : Theme.sans
                font.pixelSize: 158
                font.letterSpacing: 4
                color: "white"
            }
            Rectangle {
                id: metal
                anchors.fill: parent
                visible: false
                layer.enabled: true
                gradient: Gradient {
                    GradientStop {
                        position: 0.24
                        color: "white"
                    }
                    GradientStop {
                        position: 0.52
                        color: Theme.select
                    }
                    GradientStop {
                        position: 0.78
                        color: Theme.ryoku ? root.blend(Theme.select, Theme.gold, 0.75) : root.blend(Theme.select, Theme.accent, 0.55)
                    }
                }
            }
            MultiEffect {
                anchors.fill: parent
                source: metal
                maskEnabled: true
                maskSource: digits
                maskThresholdMin: 0.5
                maskSpreadAtMin: 1
                shadowEnabled: true
                shadowColor: Theme.ryoku ? "#5a0503" : "#04101c"
                shadowOpacity: 0.75
                shadowBlur: 0.7
                shadowVerticalOffset: 5
            }
        }
        Row {
            id: day
            anchors.horizontalCenter: parent.horizontalCenter
            y: 356
            spacing: 16

            Rectangle {
                y: day.height / 2
                width: 44
                height: 1
                color: Theme.alpha(Theme.khaki, 0.7)
            }
            Txt {
                text: I18n.cap(I18n.longDate(root.now))
                font.pixelSize: 19
                font.letterSpacing: 1
                color: Theme.gold
            }
            Rectangle {
                y: day.height / 2
                width: 44
                height: 1
                color: Theme.alpha(Theme.khaki, 0.7)
            }
        }

        // ── You
        TitleTag {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 434 - height / 2
            visible: Settings.o.tagLock && Tags.own
            text: Settings.o.titleTag !== "" ? Settings.o.titleTag : I18n.t("defaultTag")
            design: Tags.current
            animate: !root.still
        }
        Item {
            id: face
            anchors.horizontalCenter: parent.horizontalCenter
            y: 498
            width: 104
            height: 104

            FramedArt {
                id: portrait
                anchors.fill: parent
                anchors.margins: 9
                visible: false
                layer.enabled: true
                source: root.avatar
                frame: Settings.o.avatarFrame ?? ({})
            }
            Rectangle {
                id: disc
                anchors.fill: portrait
                radius: width / 2
                visible: false
                layer.enabled: true
            }
            MultiEffect {
                anchors.fill: portrait
                visible: root.avatar !== "" && !Privacy.on
                source: portrait
                maskEnabled: true
                maskSource: disc
                maskThresholdMin: 0.5
                maskSpreadAtMin: 1
            }
            Icon {
                anchors.centerIn: parent
                visible: root.avatar === "" || Privacy.on
                name: "lock"
                size: 34
                color: Theme.select
            }
            Sigil {
                anchors.centerIn: parent
                radius: 50
                bare: true
                lit: true
            }
        }
        Txt {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 612
            visible: !Privacy.on
            text: Settings.o.profileName !== "" ? Settings.o.profileName : root.user
            font.pixelSize: 20
            weight: Font.DemiBold
        }

        // ── The password
        Item {
            id: line
            anchors.horizontalCenter: parent.horizontalCenter
            y: 652
            opacity: root.open ? 0 : 1
            width: 380
            height: 54

            Rectangle {
                anchors.fill: parent
                color: Theme.alpha(Theme.deepest, 0.72)
                border.width: 1
                border.color: root.phase === "failed" ? Theme.alpha(Theme.critical, 0.8) : Theme.alpha(Theme.khaki, field.activeFocus ? 0.55 : 0.3)
                Behavior on border.color {
                    ColorAnimation {
                        duration: Theme.t300
                    }
                }
            }
            // Corners.
            Repeater {
                model: 4
                delegate: Item {
                    id: corner
                    required property int index
                    x: corner.index % 2 === 0 ? -4 : line.width + 4
                    y: corner.index < 2 ? -4 : line.height + 4
                    Rectangle {
                        x: corner.index % 2 === 0 ? 0 : -12
                        y: corner.index < 2 ? 0 : -1
                        width: 12
                        height: 1
                        color: Theme.select
                    }
                    Rectangle {
                        x: corner.index % 2 === 0 ? 0 : -1
                        y: corner.index < 2 ? 0 : -12
                        width: 1
                        height: 12
                        color: Theme.select
                    }
                }
            }
            TextInput {
                id: field
                anchors.fill: parent
                focus: true
                // Drawn as stars below; the text itself is never shown.
                opacity: 0
                echoMode: TextInput.Password
                passwordMaskDelay: 0
                inputMethodHints: Qt.ImhSensitiveData | Qt.ImhNoPredictiveText | Qt.ImhNoAutoUppercase
                activeFocusOnTab: true
                maximumLength: 512
                readOnly: root.phase === "busy" || root.open
                Accessible.role: Accessible.EditableText
                Accessible.name: I18n.t("lockAsk")
                Accessible.passwordEdit: true
                onTextEdited: {
                    typing.restart();
                    sky.typed();
                    if (field.length === 1)
                        root.began();
                }
                onAccepted: {
                    if (field.text !== "" && !field.readOnly)
                        root.entered(field.text);
                }
                Keys.onEscapePressed: field.clear()
                Component.onCompleted: field.forceActiveFocus()
            }
            Txt {
                anchors.centerIn: parent
                visible: field.length === 0
                text: I18n.t("lockAsk")
                font.pixelSize: 14
                color: Theme.text3
            }
            Row {
                id: stars
                anchors.centerIn: parent
                spacing: 6
                Repeater {
                    // Past this many the row says no more, on purpose.
                    model: Math.min(14, field.length)
                    delegate: Item {
                        id: mark
                        required property int index
                        width: 17
                        height: 20
                        Star {
                            anchors.centerIn: parent
                            size: 19
                            color: mark.index % 3 === 1 ? Theme.gold : Theme.accent
                            glow: 0.55
                            scale: root.phase === "busy" ? 0.8 + 0.25 * Math.sin(pulse.t * 7 - mark.index * 0.7) : 1
                            NumberAnimation on rotation {
                                from: 90
                                to: 0
                                duration: Theme.t300
                                easing.type: Easing.OutCubic
                            }
                            NumberAnimation on opacity {
                                from: 0
                                to: 1
                                duration: Theme.t200
                            }
                        }
                    }
                }
            }
            // A crack across it when the password was wrong.
            Canvas {
                id: cracks
                anchors.fill: parent
                anchors.margins: -14
                opacity: 0
                onPaint: {
                    const c = getContext("2d"), w = width, h = height;
                    c.reset();
                    c.strokeStyle = String(Theme.critical);
                    c.lineWidth = 1.2;
                    let seed = 7 + root.now.getSeconds();
                    const r = () => (seed = (seed * 16807) % 2147483647) / 2147483647;
                    for (let i = 0; i < 9; i++) {
                        let x = w * (0.42 + 0.16 * r()), y = h / 2, a = r() * 6.283;
                        c.beginPath();
                        c.moveTo(x, y);
                        for (let j = 0; j < 6; j++) {
                            a += (r() - 0.5) * 0.9;
                            x += Math.cos(a) * w * 0.05;
                            y += Math.sin(a) * h * 0.10;
                            c.lineTo(x, y);
                        }
                        c.stroke();
                    }
                }
            }
        }
        // On its own dark strip: the sea or the snow is behind it.
        Rectangle {
            anchors.centerIn: said
            width: said.implicitWidth + 32
            height: 28
            visible: said.text !== ""
            color: Theme.alpha(Theme.deepest, 0.72)
        }
        Txt {
            id: said
            anchors.horizontalCenter: parent.horizontalCenter
            y: 720
            text: root.phase === "failed" && root.message !== "" ? root.message : root.phase === "busy" ? I18n.t("lockBusy") : ""
            font.pixelSize: 14
            color: root.phase === "failed" ? Theme.warning : Theme.text2
        }
        Pulse {
            id: pulse
            want: root.phase === "busy"
        }
    }

    // ── Coming, a wrong word, going
    ParallelAnimation {
        id: come
        property real p: 0
        property real sky: 0
        running: !root.still
        NumberAnimation {
            target: come
            property: "p"
            from: 0
            to: 1
            duration: Math.max(1, Theme.t500)
            easing.type: Easing.OutCubic
        }
        NumberAnimation {
            target: come
            property: "sky"
            from: 0
            to: 1
            duration: Math.max(1, Theme.t500 * 3)
            easing.type: Easing.OutCubic
        }
    }
    SequentialAnimation {
        id: shake
        loops: 1
        NumberAnimation {
            target: middle
            property: "push"
            to: -14
            duration: Theme.t100
        }
        NumberAnimation {
            target: middle
            property: "push"
            to: 11
            duration: Theme.t100
        }
        NumberAnimation {
            target: middle
            property: "push"
            to: 0
            duration: Theme.t300
            easing.type: Easing.OutElastic
        }
    }
    SequentialAnimation {
        id: crack
        ScriptAction {
            script: cracks.requestPaint()
        }
        NumberAnimation {
            target: cracks
            property: "opacity"
            from: 0
            to: 0.9
            duration: Theme.t100
        }
        NumberAnimation {
            target: cracks
            property: "opacity"
            to: 0
            duration: 1400
            easing.type: Easing.InQuad
        }
    }
}
