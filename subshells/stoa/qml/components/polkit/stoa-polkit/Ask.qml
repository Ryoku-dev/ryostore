import QtQuick
import Quickshell
import Quickshell.Wayland
import Ryoku.Ui.Singletons
import "../../../kit"

// A warrant: who asks for what, a line to sign on, and a stern face beside it. A wrong password tears the picture.
PanelWindow {
    id: win
    required property var auth
    readonly property bool open: auth.active
    signal gone()
    color: "transparent"
    anchors { left: true; right: true; top: true; bottom: true }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "stoa-polkit"
    WlrLayershell.keyboardFocus: win.open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    mask: Region { item: win.open ? all : null }
    property string shownMessage: ""
    property string shownError: ""
    property bool details: false
    readonly property bool finger: auth.fingerprint === "scanning"
    readonly property bool refused: auth.refused === true          // older shells have no refused or asked
    readonly property bool wrong: shownError !== "" || auth.fingerprint === "fail"
    // the dialog keeps its words while it leaves
    function sync() {
        if (!auth.active) return;
        const asked = auth.asked ?? 0, bad = auth.error !== "" && (auth.error !== shownError || asked !== seen);
        if (asked !== seen) { seen = asked; input.clear() }
        shownMessage = auth.message; shownError = auth.error;
        if (bad) { input.clear(); if (!Look.still) rip.restart() }
        input.forceActiveFocus();
    }
    property int seen: -1
    function send() { if (!auth.busy && !win.refused && input.text !== "") auth.submit(input.text) }
    Connections { target: win.auth; function onRefreshed() { win.sync() } }
    onOpenChanged: if (open) sync()
    property bool born: false
    Component.onCompleted: { born = true; sync() }
    Component.onDestruction: Look.boil(win, false)
    property real k: born && open ? 1 : 0
    Behavior on k { NumberAnimation { duration: win.open ? Look.ms(420) : Look.ms(160); easing.type: Easing.BezierSpline; easing.bezierCurve: win.open ? Look.enter : Look.leave } }
    onKChanged: if (k <= 0 && !open) Qt.callLater(() => { if (!win.open) win.gone() })
    property real tear: 0
    SequentialAnimation { id: rip; onRunningChanged: Look.boil(win, running); NumberAnimation { target: win; property: "tear"; to: 1; duration: 60 } PauseAnimation { duration: 260 } NumberAnimation { target: win; property: "tear"; to: 0; duration: 220 } }

    Item {
        id: all
        anchors.fill: parent
        Rectangle { anchors.fill: parent; color: "#000000"; opacity: 0.72 * win.k }
        MouseArea { anchors.fill: parent; onClicked: input.forceActiveFocus() }
        Item {
            id: page
            readonly property real fit: Math.min(1, (win.width - Look.px(40)) / width, (win.height - Look.px(40)) / height)
            width: Look.px(800); height: Look.px(430); anchors.centerIn: parent; scale: fit
            Item {
                anchors.centerIn: parent; width: (parent.width + Look.px(20)) * win.k; height: parent.height + Look.px(20); clip: true
                Slip {
                    width: page.width; height: page.height; anchors.centerIn: parent; edge: win.wrong ? Look.red : Look.line
                    Item {
                        id: pic
                        width: Look.px(280); height: parent.height - 2; x: 1; y: 1; clip: true
                        Rectangle { anchors.fill: parent; color: Look.panel }
                        Etching { height: parent.height * 1.02; width: height * aspect; anchors.horizontalCenter: parent.horizontalCenter; y: Look.px(18); source: Look.art("gallus"); how: "grain"; tear: win.tear; light: win.wrong ? "#E0302F" : Look.stone; whole: true }
                        Rectangle { width: parent.width; height: Look.px(34); y: parent.height * 0.36 + win.tear * Look.px(10); color: Look.ground; Say { anchors.centerIn: parent; voice: "wide"; size: 14; text: win.wrong ? I18n.tr("Refused") : win.auth.busy ? I18n.tr("Checking") : Quickshell.env("USER") } }
                    }
                    Rectangle { x: pic.width; width: 1; height: parent.height; color: Look.line }
                    Column {
                        x: pic.width + Look.px(28); y: Look.px(24); width: parent.width - x - Look.px(28); spacing: Look.px(12)
                        Worn { width: parent.width; height: Look.px(62); text: win.finger ? I18n.tr("Touch or type") : I18n.tr("Permission"); tear: win.tear }
                        Say { width: parent.width; height: Look.px(66); voice: "serif"; size: 24; wrapMode: Text.WordWrap; maximumLineCount: 3; lineHeight: 0.95; text: win.shownMessage }
                        Item {
                            width: parent.width; height: Look.px(58); visible: !win.refused
                            TextInput {
                                id: input
                                anchors.fill: parent; verticalAlignment: TextInput.AlignVCenter; clip: true
                                echoMode: win.auth.echo ? TextInput.Normal : TextInput.NoEcho
                                readOnly: win.auth.busy || win.refused
                                color: Look.paper; selectionColor: Look.paper; selectedTextColor: Look.ground
                                font.family: Look.f1.name; font.pixelSize: Look.px(22)
                                cursorVisible: false; cursorDelegate: Item {}
                                Accessible.name: win.auth.prompt || I18n.tr("Password"); Accessible.passwordEdit: !win.auth.echo
                                onTextEdited: if (win.shownError !== "") win.shownError = ""
                                onAccepted: win.send()
                                Keys.onEscapePressed: win.auth.cancel()
                            }
                            Say { visible: input.text === ""; anchors.verticalCenter: parent.verticalCenter; size: 15; color: Look.dim; text: I18n.tr("Type your password") }
                            // one pen stroke per character, crossed in fives
                            Tally { visible: !win.auth.echo; count: input.text.length; anchors.verticalCenter: parent.verticalCenter; height: Look.px(30) }
                            Scrawl { kind: "line"; width: parent.width; height: Look.px(9); anchors.bottom: parent.bottom; thick: Look.px(2); hot: input.text !== ""; ink: win.wrong ? Look.red : Look.paper }
                        }
                        Say { width: parent.width; size: 12.5; maximumLineCount: 2; wrapMode: Text.WordWrap; color: win.wrong ? "#E8505F" : Look.ash; text: win.shownError !== "" ? win.shownError : win.auth.fingerprint === "fail" ? I18n.tr("That finger did not match.") : win.refused ? I18n.tr("This request was refused.") : win.details ? I18n.tr("Signing as %1. The system asks: %2").arg(Quickshell.env("USER")).arg(win.auth.prompt.trim() || "…") : win.auth.info || " " }
                    }
                    Row {
                        anchors { right: parent.right; bottom: parent.bottom; margins: Look.px(24) } spacing: Look.px(10)
                        Key { bare: true; size: 10.5; text: I18n.tr("Details"); onClicked: { win.details = !win.details; input.forceActiveFocus() } }
                        Key { width: Look.px(130); implicitHeight: Look.px(42); text: I18n.tr("Cancel"); onClicked: win.auth.cancel() }
                        Key { width: Look.px(130); implicitHeight: Look.px(42); text: I18n.tr("Allow"); on: enabled_; enabled_: !win.refused && !win.auth.busy && input.text !== ""; onClicked: win.send() }
                    }
                }
            }
        }
    }
}
