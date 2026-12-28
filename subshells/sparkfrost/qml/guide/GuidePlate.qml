pragma ComponentBehavior: Bound

import QtQuick
import "../common"
import "../services"
import "../settings"

// The guide's pages on one plate, over a desktop frozen, or inked, at its
// edges. Everything chosen applies at once and is an ordinary setting, so
// there is nothing here to confirm or to lose.
FocusScope {
    id: root

    property bool shown: false
    readonly property bool drawn: Theme.k > 0 && !ShellState.safe && !ShellState.quiet && GraphicsInfo.api !== GraphicsInfo.Software
    signal dismissed

    readonly property var pages: [["hello", "language"], ["look", "star"], ["colour", "appearance"], ["bar", "layout"], ["motion", "wave"], ["daily", "shield"], ["ready", "check"]]
    property int at: 0
    property int way: 1
    readonly property string page: root.pages[root.at][0]
    readonly property bool last: root.at === root.pages.length - 1

    // 0 gone, 1 all there; the way out; and a page coming in.
    property real p: 0
    property real q: 0
    property real f: 1
    readonly property int coming: Math.max(1, root.drawn ? Math.round(1200 * Theme.k) : Theme.t200)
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
            root.q = 0;
            root.p = 0;
            root.at = 0;
            root.f = 1;
            root.forceActiveFocus();
            arrive.restart();
        } else {
            arrive.stop();
            leave.restart();
        }
    }
    function go(i) {
        if (i < 0 || i >= root.pages.length || i === root.at || !root.shown)
            return;
        root.way = i > root.at ? 1 : -1;
        flick.stop();
        root.f = 0;
        root.at = i;
        // The page that held the keys is gone.
        root.forceActiveFocus();
        flick.restart();
    }
    function next() {
        if (root.last)
            root.dismissed();
        else
            root.go(root.at + 1);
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
        id: flick
        target: root
        property: "f"
        from: 0
        to: 1
        duration: Math.max(1, Math.round(420 * Theme.k))
        easing.type: Easing.OutCubic
    }
    function part(at, len) {
        const u = Math.max(0, Math.min(1, (root.p - at) / len));
        return root.drawn ? 1 - Math.pow(1 - u, 3) : root.p;
    }

    Keys.onPressed: event => {
        event.accepted = true;
        if (event.key === Qt.Key_Escape)
            root.dismissed();
        else if (event.key === Qt.Key_Left || event.key === Qt.Key_PageUp)
            root.go(root.at - 1);
        else if (event.key === Qt.Key_Right || event.key === Qt.Key_PageDown)
            root.go(root.at + 1);
        else if ((event.key === Qt.Key_Return || event.key === Qt.Key_Enter) && !event.isAutoRepeat)
            root.next();
        else
            event.accepted = false;
    }

    Pulse {
        id: pulse
        want: root.shown && root.drawn
    }

    ShaderEffect {
        anchors.fill: parent
        visible: root.drawn
        opacity: 1 - root.q
        readonly property vector2d size: Qt.vector2d(width, height)
        readonly property real kind: Theme.ryoku ? 1 : 0
        readonly property real come: root.part(0, 0.8)
        readonly property real shut: 0
        readonly property real dim: 0.6
        readonly property real t: pulse.t
        readonly property real level: 0.5
        readonly property color accent: Theme.accent
        readonly property color deep: Theme.deepest
        readonly property vector4d shift: Theme.shift
        fragmentShader: Qt.resolvedUrl("../shaders/powerveil.frag.qsb")
    }
    Rectangle {
        anchors.fill: parent
        visible: !root.drawn
        color: Theme.deepest
        opacity: 0.6 * root.p * (1 - root.q)
    }
    // A click beside the plate does nothing: it is easily made by accident.
    MouseArea {
        anchors.fill: parent
    }

    Item {
        id: plate
        anchors.horizontalCenter: parent.horizontalCenter
        width: Math.min(900, root.width - 40)
        height: Math.min(660, root.height - 32)
        y: (root.height - height) / 2 + 26 * (1 - root.part(0.15, 0.6))
        opacity: root.part(0.15, 0.5) * (1 - root.q)

        Rectangle {
            anchors.fill: parent
            color: Theme.alpha(Theme.page, 0.95)
            border.width: 1
            border.color: Theme.hairlineStrong
        }
        Scene {
            anchors.fill: parent
            anchors.margins: 1
            visible: root.drawn && Settings.o.scenes
            opacity: 0.5
            cut: 0
            seed: 0.62
            centred: true
            running: root.shown
        }
        // A finer line inside, cut at the corners by small crosses.
        Rectangle {
            anchors.fill: parent
            anchors.margins: 7
            color: "transparent"
            border.width: 1
            border.color: Theme.alpha(Theme.gold, 0.18)
        }
        Repeater {
            model: 4
            delegate: Item {
                id: corner
                required property int index
                x: corner.index % 2 ? plate.width - 7.5 : 7.5
                y: corner.index > 1 ? plate.height - 7.5 : 7.5
                Star {
                    x: -width / 2
                    y: -height / 2
                    size: 15
                    color: Theme.gold
                    glow: 0.4
                }
            }
        }

        GuidePath {
            id: path
            y: 22
            anchors.horizontalCenter: parent.horizontalCenter
            width: Math.min(620, parent.width - 60)
            icons: root.pages.map(p => p[1])
            at: root.at
            drawn: root.drawn
            come: root.part(0.35, 0.6)
            clock: pulse.t
            onPicked: i => root.go(i)
        }

        Column {
            id: head
            y: path.y + path.height + 10
            anchors.horizontalCenter: parent.horizontalCenter
            width: parent.width - 80
            spacing: 6
            opacity: root.f
            transform: Translate {
                x: (1 - root.f) * 46 * root.way
            }
            Txt {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: I18n.t("gd_" + root.page)
                font.pixelSize: 27
                weight: Font.Medium
            }
            Txt {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
                text: I18n.t("gd_" + root.page + "Desc")
                font.pixelSize: 14
                color: Theme.text2
            }
        }

        Flickable {
            id: view
            anchors.top: head.bottom
            anchors.topMargin: 10
            anchors.bottom: foot.top
            anchors.horizontalCenter: parent.horizontalCenter
            width: parent.width - 48
            contentHeight: body.height
            interactive: contentHeight > height
            Component.onCompleted: Theme.still(this)
            boundsBehavior: Flickable.StopAtBounds
            clip: true
            opacity: root.f
            transform: Translate {
                x: (1 - root.f) * 80 * root.way
            }

            Loader {
                id: body
                width: view.width
                // In the middle when there is room to spare.
                y: Math.max(0, (view.height - height) / 2)
                sourceComponent: ({
                        hello: hello,
                        look: look,
                        colour: colour,
                        bar: bar,
                        motion: motion,
                        daily: daily,
                        ready: ready
                    })[root.page]
            }
        }

        Item {
            id: foot
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.margins: 30
            height: 44

            Btn {
                visible: !root.last
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                size: 40
                ends: false
                text: I18n.t("gdSkip")
                onClicked: root.dismissed()
            }
            Btn {
                visible: root.last
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                size: 40
                icon: "gear"
                text: I18n.t("gdAll")
                onClicked: ShellState.openSettings("")
            }
            Txt {
                anchors.centerIn: parent
                text: (root.at + 1) + " / " + root.pages.length
                mono: true
                font.pixelSize: 12
                color: Theme.text3
            }
            Row {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                spacing: 18
                Btn {
                    visible: root.at > 0
                    size: 40
                    text: I18n.t("gdBack")
                    onClicked: root.go(root.at - 1)
                }
                Btn {
                    size: 40
                    primary: true
                    text: I18n.t(root.last ? "gdStart" : "gdNext")
                    onClicked: root.next()
                }
            }
        }
    }

    component OnOff: Seg {
        options: [
            {
                label: I18n.t("on"),
                value: true
            },
            {
                label: I18n.t("off"),
                value: false
            }
        ]
    }

    // ── The pages
    Component {
        id: hello
        GuideCards {
            clock: pulse.t
            current: Settings.o.language
            options: [["auto", I18n.t("langAuto"), I18n.t("gdAutoDesc")], ["ro", "Română", "Barele, ceasul și meniurile în română"], ["en", "English", "Bars, clock and menus in English"], Theme.cjk ? ["ja", "日本語", "バー、時計、メニューを日本語で"] : ["ja", "Japanese", "Needs the Noto Sans CJK font"]].map(l => ({
                        value: l[0],
                        title: l[1],
                        desc: l[2],
                        icon: l[0] === "auto" ? "gear" : "language",
                        stars: 1,
                        orbits: 1,
                        haze: 1,
                        speed: 1
                    }))
            onPicked: v => Settings.o.language = v
        }
    }
    Component {
        id: look
        EditionCards {
            cell: 260
        }
    }
    Component {
        id: colour
        ColourCards {
            cell: 210
        }
    }
    Component {
        id: bar
        FormCards {}
    }
    Component {
        id: motion
        Column {
            GuideCards {
                width: parent.width
                cell: 112
                clock: pulse.t
                current: !Settings.o.motion ? "none" : Settings.o.ambientFps >= 60 ? "full" : Settings.o.ambientFps >= 30 ? "even" : "light"
                options: [["full", "bolt", 1.2, 1.2, 1.3, 1.6], ["even", "wave", 1, 1, 1, 1], ["light", "battery", 0.6, 0, 0.6, 0.5], ["none", "pause", 0.4, 0, 0, 0]].map(m => ({
                            value: m[0],
                            title: I18n.t("gdMo_" + m[0]),
                            desc: I18n.t("gdMo_" + m[0] + "Desc"),
                            icon: m[1],
                            stars: m[2],
                            orbits: m[3],
                            haze: m[4],
                            speed: m[5]
                        }))
                onPicked: v => {
                    Settings.o.motion = v !== "none";
                    if (v === "none")
                        return;
                    Settings.o.ambientFps = v === "full" ? 60 : v === "even" ? 30 : 20;
                    Settings.o.scenes = v !== "light";
                }
            }
            SettingRow {
                last: true
                key: "uiScale"
                desc: I18n.t("gdScaleDesc")
                Seg {
                    label: I18n.t("uiScale")
                    options: [90, 100, 110, 125, 150, 175, 200].filter(v => v <= 100 * Theme.zoomMost).map(v => ({
                                label: v + "%",
                                value: v
                            }))
                    current: Settings.o.uiScale
                    onPicked: v => Settings.o.uiScale = v
                }
            }
        }
    }
    Component {
        id: daily
        Column {
            SettingRow {
                index: 0
                label: I18n.t("gdGame")
                desc: I18n.t("gdGameDesc")
                OnOff {
                    label: I18n.t("gdGame")
                    current: Settings.o.gameAuto
                    onPicked: v => Settings.o.gameAuto = v
                }
            }
            SettingRow {
                index: 1
                label: I18n.t("gdShare")
                desc: I18n.t("gdShareDesc")
                OnOff {
                    label: I18n.t("gdShare")
                    current: Settings.o.streamAuto
                    onPicked: v => Settings.o.streamAuto = v
                }
            }
            SettingRow {
                index: 2
                label: I18n.t("clipKeep")
                desc: I18n.t("gdClipDesc")
                OnOff {
                    label: I18n.t("clipKeep")
                    current: Settings.o.clipKeep
                    onPicked: v => Settings.o.clipKeep = v
                }
            }
            SettingRow {
                index: 3
                last: true
                label: I18n.t("hearOn")
                desc: I18n.t("gdHearDesc")
                OnOff {
                    label: I18n.t("hearOn")
                    current: Settings.o.hearOn
                    onPicked: v => Settings.o.hearOn = v
                }
            }
            Txt {
                x: Theme.s5
                width: parent.width - 2 * x
                topPadding: 8
                wrapMode: Text.WordWrap
                text: I18n.t("gdNet")
                font.pixelSize: 12
                color: Theme.gold
            }
        }
    }
    Component {
        id: ready
        GuideCards {
            still: true
            columns: 3
            cell: 132
            options: [["star", "gdT_star", I18n.t("gdN_star")], ["sliders", "controlCenter", I18n.t("gdN_cc")], ["search", "gdT_launcher", Host.inRyoku ? "SUPER + SPACE" : "sparkfrost launcher"], ["layout", "winOverview", Host.inRyoku ? "SUPER + TAB" : "sparkfrost windows"], ["gear", "settings", Host.inRyoku ? "SUPER + ." : "sparkfrost settings"], ["power", "powerMenu", Host.inRyoku ? I18n.t("gdN_power") : "sparkfrost power"]].map((c, i) => ({
                        value: i,
                        icon: c[0],
                        title: I18n.cap(I18n.t(c[1])),
                        desc: I18n.t("gdD_" + c[0]),
                        note: c[2]
                    }))
        }
    }
}
