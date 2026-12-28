pragma ComponentBehavior: Bound

import QtQuick
import "../common"
import "../services"

// The power menu: a row of seals over a desktop that freezes over, or fills
// with ink. Arrows, Tab or the pointer pick; Enter, a click or the number
// asks. What ends the session asks twice, then the night closes in and it
// happens.
FocusScope {
    id: root

    property bool shown: false
    readonly property bool drawn: Settings.o.powerEffect && Theme.k > 0 && !ShellState.safe && !ShellState.quiet && GraphicsInfo.api !== GraphicsInfo.Software
    signal dismissed

    readonly property var all: [["lock", "lock", "lock"], ["suspend", "moon", "lnSleep"], ["logout", "logout", "logout"], ["reboot", "reboot", "reboot"], ["shutdown", "power", "shutdown"]].map(a => ({
                key: a[0],
                icon: a[1],
                word: a[2],
                grave: a[0] !== "lock" && a[0] !== "suspend"
            }))
    readonly property var choices: {
        const kept = root.all.filter(c => !Array.from(Settings.o.powerSkip ?? []).includes(c.key));
        return kept.length > 0 ? kept : root.all;
    }
    property int pick: 0
    readonly property var picked: root.choices[Math.min(root.pick, root.choices.length - 1)]
    property string armed: ""
    property string doing: ""
    property int windows: 0

    // 0 gone, 1 all there; the way out; and the night closing in.
    property real p: 0
    property real q: 0
    property real shut: 0
    readonly property int coming: Math.max(1, root.drawn ? Math.round(1100 * Theme.k) : Theme.t200)
    readonly property int going: Math.max(1, root.drawn ? Math.round(320 * Theme.k) : Theme.t200)
    // See WindowsPlate: nothing moves from inside its own making.
    property bool whole: false
    onShownChanged: if (root.whole)
        root.turn()
    Component.onCompleted: Qt.callLater(() => {
        root.whole = true;
        if (root.shown)
            root.turn();
    })
    function turn() {
        if (root.shown) {
            leave.stop();
            night.stop();
            root.q = 0;
            root.p = 0;
            root.shut = 0;
            root.armed = "";
            root.doing = "";
            root.pick = 0;
            root.windows = Compositor.openWindows().length;
            root.forceActiveFocus();
            arrive.restart();
        } else {
            arrive.stop();
            leave.restart();
        }
    }
    NumberAnimation {
        id: arrive
        target: root
        property: "p"
        from: 0
        to: 1
        duration: root.coming
    }
    NumberAnimation {
        id: leave
        target: root
        property: "q"
        from: 0
        to: 1
        duration: root.going
    }
    NumberAnimation {
        id: night
        target: root
        property: "shut"
        from: 0
        to: 1
        duration: Math.max(1, Math.round(1000 * Theme.k))
        easing.type: Easing.InOutSine
        onFinished: root.finish()
    }
    // How far one part is, when each starts a little after the last.
    function part(at, len) {
        const u = Math.max(0, Math.min(1, (root.p - at) / len));
        return root.drawn ? 1 - Math.pow(1 - u, 3) : root.p;
    }

    function step(by) {
        root.choose((root.pick + by + root.choices.length) % root.choices.length);
    }
    function choose(i) {
        if (root.doing !== "" || i === root.pick)
            return;
        root.pick = i;
        root.armed = "";
    }
    function press() {
        const c = root.picked;
        // Not before the page is there: the key that opened it may repeat.
        if (!root.shown || root.doing !== "" || root.p < 0.35)
            return;
        if (c.grave && Settings.o.powerAsk && root.armed !== c.key) {
            root.armed = c.key;
            return;
        }
        root.doing = c.key;
        if (c.grave && root.drawn)
            night.restart();
        else
            root.finish();
    }
    function finish() {
        const key = root.doing;
        if (key === "" || !root.shown)
            return;
        Session.run(key);
        // Something may hold the computer awake: then the desktop comes back.
        if (key === "lock" || key === "suspend")
            root.dismissed();
        else
            stuck.restart();
    }
    Timer {
        id: stuck
        interval: 12000
        onTriggered: root.dismissed()
    }
    // Asked, and nothing said: it forgets.
    Timer {
        running: root.armed !== "" && root.doing === ""
        interval: 8000
        onTriggered: root.armed = ""
    }

    Keys.onPressed: event => {
        event.accepted = true;
        if (event.key === Qt.Key_Escape) {
            if (root.doing !== "")
                return;
            if (root.armed !== "")
                root.armed = "";
            else
                root.dismissed();
        } else if (event.key === Qt.Key_Left || event.key === Qt.Key_Backtab) {
            root.step(-1);
        } else if (event.key === Qt.Key_Right || event.key === Qt.Key_Tab) {
            root.step(1);
        } else if ((event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space) && !event.isAutoRepeat) {
            root.press();
        } else if (event.key >= Qt.Key_1 && event.key < Qt.Key_1 + root.choices.length && !event.isAutoRepeat) {
            root.choose(event.key - Qt.Key_1);
            root.press();
        }
    }

    Pulse {
        id: pulse
        want: root.shown && root.drawn
    }

    readonly property real level: 0.52
    ShaderEffect {
        anchors.fill: parent
        visible: root.drawn
        opacity: 1 - root.q
        readonly property vector2d size: Qt.vector2d(width, height)
        readonly property real kind: Theme.ryoku ? 1 : 0
        readonly property real come: root.part(0, 0.8)
        readonly property real shut: root.shut
        readonly property real dim: Settings.o.powerDim / 100
        readonly property real t: pulse.t
        readonly property real level: root.level
        readonly property color accent: Theme.accent
        readonly property color deep: Theme.deepest
        readonly property vector4d shift: Theme.shift
        fragmentShader: Qt.resolvedUrl("../shaders/powerveil.frag.qsb")
    }
    Rectangle {
        anchors.fill: parent
        visible: !root.drawn
        color: Theme.deepest
        opacity: Settings.o.powerDim / 100 * root.p * (1 - root.q)
    }
    MouseArea {
        anchors.fill: parent
        onClicked: if (root.doing === "")
            root.dismissed()
    }

    Item {
        id: stage
        anchors.fill: parent
        opacity: (1 - root.q) * (1 - Math.min(1, root.shut * 1.25))

        // ── The hour, and how long it has been on
        Column {
            anchors.horizontalCenter: parent.horizontalCenter
            y: root.height * root.level - seals.height / 2 - height - Math.max(12, root.height * 0.02) + 14 * (1 - root.part(0.15, 0.6))
            spacing: 6
            opacity: root.part(0.15, 0.6)

            Txt {
                anchors.horizontalCenter: parent.horizontalCenter
                text: I18n.time(Sys.uptime >= 0 ? new Date() : null, false)
                font.pixelSize: 64
                weight: Font.Light
            }
            Txt {
                anchors.horizontalCenter: parent.horizontalCenter
                text: I18n.cap(I18n.longDate(new Date())) + (Sys.uptime > 0 ? "   ·   " + I18n.t("upFor") + " " + Sys.formatUptime(Sys.uptime) : "")
                font.pixelSize: 14
                color: Theme.text2
            }
        }

        // ── The seals
        Row {
            id: seals
            readonly property int n: root.choices.length
            readonly property real rad: Math.max(30, Math.min(58, (root.width - 80) / n / 3.5))
            anchors.horizontalCenter: parent.horizontalCenter
            y: root.height * root.level - height / 2
            spacing: rad * 0.12

            Repeater {
                model: root.choices

                delegate: PowerSeal {
                    id: seal
                    required property var modelData
                    required property int index
                    // The middle one first, then outward on both sides.
                    readonly property real out: Math.abs(seal.index - (seals.n - 1) / 2)
                    rad: seals.rad
                    glyph: seal.modelData.icon
                    text: I18n.t(seal.modelData.word)
                    digit: String(seal.index + 1)
                    drawn: root.drawn
                    picked: root.pick === seal.index
                    armed: root.armed === seal.modelData.key
                    come: root.part(0.12 + 0.11 * seal.out, 0.6)
                    seed: 0.13 + 0.17 * seal.out
                    clock: pulse.t
                    onHovered: root.choose(seal.index)
                    onPressed: root.press()
                }
            }
        }

        // ── What it will do, or the question
        Column {
            anchors.horizontalCenter: parent.horizontalCenter
            y: seals.y + seals.height + Math.max(12, root.height * 0.028)
            spacing: 8
            opacity: root.part(0.4, 0.6)

            Txt {
                anchors.horizontalCenter: parent.horizontalCenter
                width: Math.min(root.width - 80, 760)
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.Wrap
                text: root.armed !== "" ? I18n.t("pwSure") : I18n.t("pw_" + root.picked.key)
                font.pixelSize: 18
                color: root.armed !== "" ? Theme.gold : Theme.text1
            }
            Txt {
                anchors.horizontalCenter: parent.horizontalCenter
                // Kept in its place, so nothing below it moves.
                opacity: root.picked.grave && root.windows > 0 ? 1 : 0
                text: root.windows === 1 ? I18n.t("pwOpenOne") : I18n.t("pwOpen").arg(root.windows)
                font.pixelSize: 13
                color: Theme.text2
            }
        }
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            y: root.height - height - Math.max(24, root.height * 0.045)
            spacing: 26
            opacity: root.part(0.5, 0.5)

            Repeater {
                model: [["← →", "pwKeyPick"], ["Enter", "pwKeyDo"], ["Esc", "lnKeyClose"]]

                delegate: Row {
                    id: hint
                    required property var modelData
                    spacing: 8
                    Txt {
                        text: hint.modelData[0]
                        mono: true
                        font.pixelSize: 12
                        // Under it is the ink, dark by day too.
                        color: Theme.light && Theme.ryoku ? "#D9B98C" : Theme.gold
                    }
                    Txt {
                        text: I18n.t(hint.modelData[1])
                        font.pixelSize: 12
                        color: Theme.light && Theme.ryoku ? "#CDC4BA" : Theme.text2
                    }
                }
            }
        }
    }
}
