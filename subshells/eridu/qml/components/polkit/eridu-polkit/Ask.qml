import QtQuick
import Quickshell
import Quickshell.Wayland
import Ryoku.Ui.Singletons
import "../../../kit"

// The band dialog: who asks for what, one password capsule, two answers on the edge.
PanelWindow {
    id: win
    required property var auth
    readonly property bool open: auth.active
    signal gone()
    color: "transparent"
    anchors { left: true; right: true; top: true; bottom: true }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "eridu-polkit"
    WlrLayershell.keyboardFocus: win.open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    mask: Region { item: win.open ? all : null }

    property string shownMessage: ""
    property string shownError: ""
    property bool details: false
    readonly property bool finger: auth.fingerprint === "scanning"
    readonly property bool refused: auth.refused === true          // older shells have no refused or asked
    readonly property bool wrong: shownError !== "" || auth.fingerprint === "fail"
    readonly property real fit: Math.min(1, (width - Look.px(40)) / Look.px(900), height / Look.px(720))

    // the dialog keeps its words while it leaves
    function sync() {
        if (!auth.active) return;
        const asked = auth.asked ?? 0;
        const bad = auth.error !== "" && (auth.error !== shownError || asked !== seen);
        if (asked !== seen) { seen = asked; input.clear() }
        shownMessage = auth.message;
        shownError = auth.error;
        if (bad) { input.clear(); shake.restart() }
        input.forceActiveFocus();
    }
    property int seen: -1
    function send() { if (!auth.busy && !win.refused && input.text !== "") auth.submit(input.text) }
    Connections { target: win.auth; function onRefreshed() { win.sync() } }
    onOpenChanged: { tube.on = open; if (open) sync() }
    Component.onCompleted: { tube.on = open; sync() }

    Item {
        id: all
        anchors.fill: parent
        Item {
            anchors.fill: parent
            opacity: win.open ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: win.open ? Look.quick : Look.ms(150) } }
            Rectangle { anchors.fill: parent; color: "#000000"; opacity: 0.66 }
            Pattern { anchors.fill: parent; kind: "hatch"; strength: 0.06 }
        }
        MouseArea { anchors.fill: parent; onClicked: input.forceActiveFocus() }

        Tube {
            id: tube
            width: parent.width; height: Look.px(470) * win.fit
            anchors.verticalCenter: parent.verticalCenter
            onClosed: win.gone()
            Rectangle { anchors.fill: parent; color: Look.void_ }
            Backdrop { anchors.fill: parent; word: "HOLD UP"; running: win.open; tilt: 0; size: 330 }
            Rectangle { width: parent.width; height: Look.px(5); color: win.wrong ? Look.danger : Look.rim }
            Rectangle { width: parent.width; height: Look.px(5); color: win.wrong ? Look.danger : Look.rim; anchors.bottom: parent.bottom }

            Item {
                width: Look.px(760); height: Look.px(470)
                anchors.centerIn: parent
                scale: win.fit
                Column {
                    anchors { horizontalCenter: parent.horizontalCenter; verticalCenter: parent.verticalCenter; verticalCenterOffset: -Look.px(8) }
                    width: parent.width
                    spacing: Look.px(12)
                    Rectangle {
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: Look.px(68); height: width; radius: width / 2
                        color: win.wrong ? Look.danger : Look.voltA
                        border.width: Look.px(5); border.color: "#000000"
                        Behavior on color { ColorAnimation { duration: Look.snap } }
                        Icon {
                            anchors.centerIn: parent; size: 36
                            name: win.finger ? "fingerprint" : win.refused ? "block" : "shield_lock"
                            color: win.wrong ? "#ffffff" : Look.onVolt
                        }
                    }
                    Say { anchors.horizontalCenter: parent.horizontalCenter; voice: "title"; size: 32; font.weight: Font.ExtraBold; text: I18n.tr("Permission needed") }
                    Say {
                        width: parent.width; horizontalAlignment: Text.AlignHCenter
                        size: 17; color: Look.steel
                        wrapMode: Text.WordWrap; maximumLineCount: 3
                        text: win.shownMessage
                    }

                    Item {
                        id: field
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: Look.px(470); height: Look.px(66)
                        visible: !win.refused
                        transform: Translate { id: jolt }
                        SequentialAnimation {
                            id: shake
                            NumberAnimation { target: jolt; property: "x"; to: -Look.px(18); duration: Look.ms(45) }
                            NumberAnimation { target: jolt; property: "x"; to: Look.px(14); duration: Look.ms(70) }
                            NumberAnimation { target: jolt; property: "x"; to: -Look.px(8); duration: Look.ms(60) }
                            NumberAnimation { target: jolt; property: "x"; to: 0; duration: Look.ms(55) }
                        }
                        Capsule {
                            anchors.fill: parent
                            rim: Look.px(5)
                            rimColor: win.wrong ? Look.danger : input.activeFocus && !win.auth.busy ? Look.voltA : Look.rim
                            dotted: true
                        }
                        TextInput {
                            id: input
                            anchors { fill: parent; leftMargin: Look.px(34); rightMargin: Look.px(34) }
                            verticalAlignment: TextInput.AlignVCenter; horizontalAlignment: TextInput.AlignHCenter
                            echoMode: win.auth.echo ? TextInput.Normal : TextInput.NoEcho
                            readOnly: win.auth.busy || win.refused
                            color: Look.paper; selectionColor: Look.voltA; selectedTextColor: Look.onVolt
                            font.family: "Poppins"; font.weight: Font.Bold; font.pixelSize: Look.px(22)
                            cursorVisible: false; cursorDelegate: Item {}
                            clip: true
                            Accessible.name: win.auth.prompt || I18n.tr("Password"); Accessible.passwordEdit: !win.auth.echo
                            onTextEdited: if (win.shownError !== "") win.shownError = ""
                            onAccepted: win.send()
                            Keys.onEscapePressed: win.auth.cancel()
                        }
                        Say {
                            anchors.centerIn: parent
                            visible: input.text === "" && !win.auth.busy
                            voice: "act"; size: 17; color: Look.mute
                            text: win.finger ? I18n.tr("Touch the sensor, or type") : I18n.tr("Type your password")
                        }
                        // one disc per character
                        Row {
                            anchors.centerIn: parent
                            visible: !win.auth.echo
                            spacing: Look.px(5)
                            Repeater {
                                model: Math.min(input.text.length, 22)
                                Rectangle {
                                    id: disc
                                    required property int index
                                    width: Look.px(13); height: width; radius: width / 2
                                    color: Look.paper
                                    NumberAnimation on scale { from: 0.2; to: 1; duration: Look.ms(160); easing.type: Easing.OutBack }
                                    SequentialAnimation on y {
                                        running: win.auth.busy && !Look.calm; loops: Animation.Infinite
                                        onRunningChanged: if (!running) disc.y = 0
                                        PauseAnimation { duration: disc.index * 45 }
                                        NumberAnimation { to: -Look.px(8); duration: 160; easing.type: Easing.OutQuad }
                                        NumberAnimation { to: 0; duration: 160; easing.type: Easing.InQuad }
                                        PauseAnimation { duration: Math.max(0, 22 - disc.index) * 45 }
                                    }
                                }
                            }
                        }
                    }

                    Say {
                        width: parent.width; horizontalAlignment: Text.AlignHCenter
                        size: 14; wrapMode: Text.WordWrap; maximumLineCount: 2
                        color: win.wrong ? "#FF5B45" : Look.steel
                        text: win.shownError !== "" ? win.shownError
                            : win.auth.fingerprint === "fail" ? I18n.tr("That finger did not match.")
                            : win.refused ? I18n.tr("This request was refused.")
                            : win.auth.busy ? I18n.tr("Checking…") : win.auth.info || " "
                    }
                    Row {
                        anchors.horizontalCenter: parent.horizontalCenter
                        spacing: Look.px(3)
                        Icon { name: "expand_more"; size: 16; color: Look.mute; rotation: win.details ? 180 : 0; Behavior on rotation { NumberAnimation { duration: Look.snap } } }
                        Say { voice: "micro"; size: 13; text: I18n.tr("Details") }
                        Accessible.role: Accessible.Button; Accessible.name: I18n.tr("Details")
                        TapHandler { onTapped: { win.details = !win.details; input.forceActiveFocus() } }
                        HoverHandler { cursorShape: Qt.PointingHandCursor }
                    }
                    Say {
                        width: parent.width; horizontalAlignment: Text.AlignHCenter
                        visible: win.details
                        size: 13; color: Look.mute; wrapMode: Text.WordWrap; maximumLineCount: 2
                        text: I18n.tr("Signing as %1. The system asks: %2").arg(Quickshell.env("USER")).arg(win.auth.prompt.trim() || "—")
                    }
                }
            }
        }

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            y: tube.y + tube.height - height / 2
            spacing: Look.px(32)
            opacity: win.open ? Math.max(0, tube.k * 2 - 1) : 0
            Behavior on opacity { NumberAnimation { duration: Look.snap } }
            Act { width: Look.px(280); height: Look.px(56); icon: "close"; disk: Look.danger; text: I18n.tr("Cancel"); onClicked: win.auth.cancel() }
            Act { width: Look.px(280); height: Look.px(56); icon: "check"; disk: Look.ok; text: I18n.tr("Allow"); enabled_: !win.refused && !win.auth.busy && input.text !== ""; onClicked: win.send() }
        }
    }
}
