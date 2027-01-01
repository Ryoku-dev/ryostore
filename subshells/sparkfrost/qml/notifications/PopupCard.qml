pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import "../common"
import "../services"

// One notification. It freezes over from its icon and breaks into cells at
// the end; in the Ryoku edition a brush stroke lays it down and a blade cuts
// it (notify.frag). A line along the foot counts its seconds, and waits while
// the pointer is on it. A click opens it, a swipe or a right click puts it
// away; critical ones stay until you do.
Item {
    id: root

    property var notification: null
    // Its time is up, or it was put away: `gone` once it has left.
    property bool leaving: false
    property int serial: 0
    signal gone

    // What it says is kept, since the sender may take it back while it leaves.
    property string app: ""
    property string title: ""
    property string words: ""
    property string picture: ""
    property bool critical: false
    property var buttons: []
    property var first: null
    // An alarm of ours (services/Alarms.qml) rather than a program's.
    readonly property bool ours: root.notification?.alarm === true
    // It waits for an answer, however long that takes.
    readonly property bool hold: Notifs.waits(root.notification)
    readonly property var ai: Notifs.ofClaude(root.notification) ? ({
            mark: "claude",
            icon: "",
            name: "Claude"
        }) : root.notification?.ai ?? null
    property real born: 0

    function iconFor(value) {
        // Quickshell hands an icon's name over as image://icon/name, and that
        // draws a magenta checker when no theme here has it: ask by name.
        const v = String(value ?? "").replace(/^image:\/\/icon\/([^?]*).*$/, "$1");
        if (v === "")
            return "";
        if (v.startsWith("/"))
            return "file://" + v.split("/").map(encodeURIComponent).join("/");
        // Never from the network: whoever sends one would learn it was seen.
        if (/^https?:/.test(v))
            return "";
        return /^(file|image):/.test(v) ? v : Quickshell.iconPath(v, true);
    }
    function read() {
        const n = root.notification;
        if (!n)
            return;
        root.app = n.appName || I18n.t("notification");
        root.title = Notifs.summaryOf(n);
        root.words = Notifs.bodyOf(n);
        root.critical = Notifs.urgent(n);
        root.picture = Notifs.sealed || root.ai ? "" : root.iconFor(n.image) || root.iconFor(n.appIcon) || root.iconFor(n.desktopEntry);
        // An alarm can be stopped whoever watches.
        const acts = Notifs.sealed && n.alarm !== true ? [] : Array.from(n.actions ?? []);
        root.first = acts.find(a => a.identifier === "default") ?? null;
        root.buttons = acts.filter(a => a !== root.first && String(a.text ?? "") !== "").slice(0, 3);
        if (Notifs.ofClaude(n) && Notifs.waits(n) && !Notifs.sealed) {
            // "View" is the app's own word for the same.
            const view = root.buttons.find(a => a.identifier === "View" || a.text === "View") ?? null;
            root.buttons = root.buttons.filter(a => a !== view).slice(0, 2).concat([
                {
                    identifier: "face",
                    text: I18n.t("aiFace"),
                    invoke: () => Ai.face(root.first ?? view)
                }
            ]);
        }
    }
    onNotificationChanged: root.read()
    // What is on the screen is covered too once it is shared.
    Connections {
        target: Notifs
        function onSealedChanged() {
            root.read();
        }
    }
    Connections {
        target: root.ours || root.notification?.own === true ? null : root.notification
        ignoreUnknownSignals: true
        // Its program wrote it anew: the new words get their full time.
        function onSummaryChanged() {
            root.read();
            root.remains = root.stay;
        }
        function onBodyChanged() {
            root.read();
            root.remains = root.stay;
        }
        function onActionsChanged() {
            Qt.callLater(root.read);
        }
        function onUrgencyChanged() {
            Qt.callLater(root.read);
        }
        function onImageChanged() {
            Qt.callLater(root.read);
        }
        function onAppIconChanged() {
            Qt.callLater(root.read);
        }
    }

    readonly property bool drawn: Settings.o.popEffect && Theme.k > 0 && !ShellState.safe && !ShellState.quiet && GraphicsInfo.api !== GraphicsInfo.Software
    readonly property int pad: 40
    property real come: 0
    property real go: 0
    readonly property bool moving: root.come < 1 || root.go > 0

    implicitHeight: face.height
    height: face.height

    function putAway() {
        if (root.leaving)
            return;
        Notifs.dismissPopup(root.notification);
    }
    function answer(action) {
        // One that comes up under a click was not meant by it.
        if (root.hold && Date.now() - root.born < 700)
            return;
        if (root.notification && action)
            action.invoke();
        root.putAway();
    }

    Component.onCompleted: {
        root.read();
        root.born = Date.now();
        arrive.start();
    }
    onLeavingChanged: if (root.leaving) {
        arrive.stop();
        root.come = 1;
        leave.start();
    }
    NumberAnimation {
        id: arrive
        target: root
        property: "come"
        from: 0
        to: 1
        duration: Math.max(1, root.drawn ? Math.round(760 * Theme.k) : Theme.t200)
        easing.type: root.drawn ? Easing.InOutSine : Easing.OutCubic
    }
    SequentialAnimation {
        id: leave
        NumberAnimation {
            target: root
            property: "go"
            from: 0
            to: 1
            duration: Math.max(1, root.drawn ? Math.round(620 * Theme.k) : Theme.t200)
            easing.type: Easing.InOutSine
        }
        ScriptAction {
            script: root.gone()
        }
    }

    // ── Its seconds
    readonly property real stay: Math.max(2, Settings.o.popStay)
    property real remains: root.stay
    readonly property bool counting: !root.critical && !root.hold && !root.leaving && root.come >= 1 && !hover.hovered && !swipe.active
    Timer {
        interval: 50
        repeat: true
        running: root.counting
        onTriggered: {
            root.remains -= 0.05;
            if (root.remains <= 0)
                root.putAway();
        }
    }

    Loader {
        id: effect
        active: root.drawn && root.moving && root.go < 1 && face.height > 0
        x: face.x - root.pad
        y: -root.pad
        width: face.width + 2 * root.pad
        height: face.height + 2 * root.pad
        sourceComponent: ShaderEffect {
            // A child, never the value of a property (see windows/Fall.qml).
            readonly property Item source: feed
            ShaderEffectSource {
                id: feed
                visible: false
                width: parent.width
                height: parent.height
                sourceItem: face
                sourceRect: Qt.rect(-root.pad, -root.pad, face.width + 2 * root.pad, face.height + 2 * root.pad)
                hideSource: true
            }
            readonly property vector2d size: Qt.vector2d(width, height)
            readonly property real pad: root.pad
            readonly property real come: root.come
            readonly property real go: root.go
            readonly property real kind: Theme.ryoku ? 1 : 0
            readonly property real seed: (root.serial * 0.377) % 1
            readonly property color accent: Theme.accent
            readonly property vector4d shift: Theme.shift
            fragmentShader: Qt.resolvedUrl("../shaders/notify.frag.qsb")
        }
    }

    Item {
        id: face
        width: root.width
        height: Math.max(78, texts.implicitHeight + 30)
        opacity: root.drawn ? (root.go < 1 ? 1 : 0) : root.come * (1 - root.go)

        Crystal {
            anchors.fill: parent
            cut: 12
            scene: true
            sceneRunning: false
            constellation: false
            sweep: false
            sceneSeed: 0.71
            tint: Theme.panel
            tintTop: Theme.panelTop
        }
        // The urgent one has a red edge.
        Rectangle {
            visible: root.critical
            x: 0
            y: 14
            width: 3
            height: parent.height - 28
            color: Theme.critical
        }

        Item {
            id: mark
            x: 16
            y: 15
            width: 46
            height: 46

            Sigil {
                anchors.centerIn: parent
                radius: 22
                bare: root.picture !== "" || !!root.ai
                icon: root.notification?.glyph ?? (root.ours ? "alarm" : "bell")
                iconSize: 20
                lit: root.critical || root.ours
            }
            AiMark {
                visible: !!root.ai
                anchors.centerIn: parent
                size: 25
                mark: root.ai?.mark ?? ""
                icon: root.ai?.icon ?? ""
                name: root.ai?.name ?? ""
                color: Theme.text1
            }
            Image {
                anchors.centerIn: parent
                width: 29
                height: 29
                visible: status === Image.Ready
                source: root.picture
                sourceSize: Qt.size(64, 64)
                fillMode: Image.PreserveAspectFit
                asynchronous: true
                smooth: true
                mipmap: true
            }
        }

        Column {
            id: texts
            x: 76
            y: 14
            width: parent.width - 76 - 16
            spacing: 3

            Item {
                width: parent.width
                height: 17

                Txt {
                    anchors.left: parent.left
                    anchors.right: when.left
                    anchors.rightMargin: 8
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.app
                    font.pixelSize: 11
                    weight: Font.Medium
                    color: root.critical ? Theme.critical : Theme.gold
                    elide: Text.ElideRight
                }
                Txt {
                    id: when
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.critical && !root.ours ? I18n.t("urgent") : I18n.t("now")
                    font.pixelSize: 11
                    color: root.critical ? Theme.critical : Theme.text3
                    opacity: hover.hovered ? 0 : 1
                }
            }
            Txt {
                width: parent.width
                text: root.title
                font.pixelSize: 15
                weight: Font.DemiBold
                color: hover.hovered ? Theme.select : Theme.text1
                wrapMode: Text.Wrap
                maximumLineCount: 2
                elide: Text.ElideRight
            }
            Txt {
                visible: text !== ""
                width: parent.width
                text: root.words
                font.pixelSize: 12
                color: Theme.text2
                wrapMode: Text.Wrap
                maximumLineCount: hover.hovered ? 10 : root.hold ? 5 : 3
                elide: Text.ElideRight
                lineHeight: 1.15
            }
            // Under one another when they are too long for one line.
            Flow {
                visible: root.buttons.length > 0
                width: parent.width
                spacing: Theme.s2
                topPadding: 6

                Repeater {
                    model: root.buttons

                    delegate: Btn {
                        required property var modelData
                        required property int index
                        ends: false
                        size: 28
                        most: texts.width
                        text: modelData.text
                        primary: index === 0
                        onClicked: root.answer(modelData)
                    }
                }
            }
        }

        // The seconds left.
        Rectangle {
            visible: !root.critical && !root.hold
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 1
            x: 14
            height: 1.5
            width: (parent.width - 28) * Math.max(0, root.remains / root.stay)
            color: Theme.alpha(Theme.accent, hover.hovered ? 0.9 : 0.55)
        }

        MouseArea {
            anchors.fill: parent
            z: -1
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            cursorShape: root.first ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: event => {
                if (event.button === Qt.LeftButton && root.first)
                    root.answer(root.first);
                else if (!root.ours)
                    root.putAway();
            }
        }
        IconBtn {
            visible: !root.ours
            anchors.right: parent.right
            anchors.rightMargin: 8
            y: 8
            implicitWidth: 26
            implicitHeight: 26
            icon: "x"
            iconSize: 14
            label: I18n.t("dismiss")
            opacity: hover.hovered ? 1 : 0
            onClicked: Notifs.dismiss(root.notification)
        }
    }

    HoverHandler {
        id: hover
    }
    DragHandler {
        id: swipe
        target: face
        enabled: !root.leaving && !root.ours
        yAxis.enabled: false
        onActiveChanged: {
            if (swipe.active)
                return;
            if (Math.abs(face.x) > 90)
                root.putAway();
            else
                back.start();
        }
    }
    NumberAnimation {
        id: back
        target: face
        property: "x"
        to: 0
        duration: Theme.t200
        easing.type: Easing.OutCubic
    }
}
