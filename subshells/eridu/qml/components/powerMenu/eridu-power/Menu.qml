import QtQuick
import Quickshell
import Quickshell.Wayland
import Ryoku.Ui.Singletons
import shell.services as Ryoku
import "../../../kit"

PanelWindow {
    id: win
    property bool open: false
    signal closeAsked()
    signal gone()
    color: "transparent"
    anchors { left: true; right: true; top: true; bottom: true }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "eridu-power"
    WlrLayershell.keyboardFocus: win.open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    mask: Region { item: win.open ? all : null }

    // the kit's button can't recolour while volt pulses, so focus gets its own ring
    component Ring: Rectangle {
        anchors.fill: parent; anchors.margins: -Look.px(6)
        radius: height / 2; color: "transparent"
        border.width: Look.px(4); border.color: Look.volt
        visible: parent.activeFocus
    }

    readonly property var acts: [
        { id: "lock", name: I18n.tr("Lock"), note: I18n.tr("Keep everything, hide the screen"), tone: "#6E5AE0" },
        { id: "suspend", name: I18n.tr("Sleep"), note: I18n.tr("Rest now, carry on later"), tone: "#1F63D8" },
        { id: "logout", name: I18n.tr("Log out"), note: I18n.tr("Close your apps and sign out"), tone: "#0E9E93" },
        { id: "reboot", name: I18n.tr("Restart"), note: I18n.tr("Everything closes, then comes back"), tone: "#F0A806", ask: I18n.tr("Restart this computer?"), verb: I18n.tr("Restart") },
        { id: "shutdown", name: I18n.tr("Power off"), note: I18n.tr("Call it a day"), tone: "#E9500A", ask: I18n.tr("Power off this computer?"), verb: I18n.tr("Power off") }
    ]
    property int at: 0
    property var asking: null      // restart or power off, waiting for a second yes
    property int secs: 20
    property string going: ""      // the screen is switching off, then this runs
    readonly property real fit: Math.min(1, (width - Look.px(60)) / Look.px(1360), height / Look.px(880))

    function move(d) { if (!win.asking) win.at = (win.at + d + win.acts.length) % win.acts.length }
    function pick(i) {
        if (win.going || !win.open) return;
        win.at = i;
        const a = win.acts[i];
        if (a.ask) { win.secs = 20; win.asking = a; yes.forceActiveFocus() }
        else win.run(a.id);
    }
    function back() { if (win.asking) { win.asking = null; sink.forceActiveFocus() } else win.closeAsked() }
    function enter() { if (!win.asking) win.pick(win.at); else if (no.activeFocus) win.back(); else win.run(win.asking.id) }
    function swap() { (yes.activeFocus ? no : yes).forceActiveFocus() }
    function run(id) { win.asking = null; win.going = id; off.start() }
    function fire() {
        Ryoku.SessionActions.run(win.going);
        after.start();
    }

    onOpenChanged: if (open) { after.stop(); off.stop(); win.going = ""; win.asking = null; dark.k = 0; band.on = true; sink.forceActiveFocus() } else { band.on = false }
    Component.onCompleted: { Ryoku.Session.watchers++; if (open) { band.on = true; sink.forceActiveFocus() } }
    Component.onDestruction: Ryoku.Session.watchers--

    Timer { running: win.asking !== null && win.open; interval: 1000; repeat: true; onTriggered: if (--win.secs <= 0) win.run(win.asking.id) }
    Timer { id: after; interval: 700; onTriggered: { win.closeAsked(); win.gone() } }

    Item {
        id: all
        anchors.fill: parent

        Item {
            id: veil
            anchors.fill: parent
            opacity: win.open ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: win.open ? Look.quick : Look.ms(150) } }
            Rectangle { anchors.fill: parent; color: "#000000"; opacity: 0.66 }
            Pattern { anchors.fill: parent; kind: "hatch"; strength: 0.06 }
        }
        MouseArea { anchors.fill: parent; onClicked: win.back() }

        FocusScope {
            id: keys
            anchors.fill: parent
            focus: true
            Keys.onEscapePressed: win.back()
            Keys.onLeftPressed: win.asking ? win.swap() : win.move(-1)
            Keys.onRightPressed: win.asking ? win.swap() : win.move(1)
            Keys.onTabPressed: win.asking ? win.swap() : win.move(1)
            Keys.onBacktabPressed: win.asking ? win.swap() : win.move(-1)
            Keys.onReturnPressed: win.enter()
            Keys.onEnterPressed: win.enter()
            Keys.onPressed: e => {
                const n = e.key - Qt.Key_1;
                if (!win.asking && n >= 0 && n < win.acts.length) { win.pick(n); e.accepted = true }
            }

            Item { id: sink; focus: true }

            Band {
                id: band
                word: "SIGN OFF"
                width: parent.width
                height: Look.px(640) * win.fit
                anchors.verticalCenter: parent.verticalCenter
                onClosed: if (!win.going) win.gone()
                MouseArea { anchors.fill: parent; onClicked: if (win.asking) win.back() }

                Item {
                    width: Look.px(1360); height: Look.px(640)
                    anchors.centerIn: parent
                    scale: win.fit

                    Column {
                        anchors { horizontalCenter: parent.horizontalCenter; top: parent.top; topMargin: Look.px(28) }
                        Say { anchors.horizontalCenter: parent.horizontalCenter; voice: "micro"; size: 15; text: I18n.tr("Up for %1").arg(Ryoku.Session.uptimeText) }
                        Say { anchors.horizontalCenter: parent.horizontalCenter; voice: "title"; size: 34; font.weight: Font.ExtraBold; text: win.asking ? win.asking.ask : I18n.tr("Done for now?") }
                    }

                    Row {
                        id: row
                        anchors { horizontalCenter: parent.horizontalCenter; top: parent.top; topMargin: Look.px(132) }
                        spacing: Look.px(16)
                        Repeater {
                            model: win.acts
                            PowerCard {
                                required property var modelData
                                required property int index
                                act: modelData
                                number: index + 1
                                chosen: win.at === index
                                faded: win.asking !== null && win.at !== index
                                shown: win.open
                                late: index
                                onHovered: if (!win.asking) win.at = index
                                onClicked: win.asking ? (win.at === index ? win.run(win.asking.id) : win.back()) : win.pick(index)
                            }
                        }
                    }

                    Say {
                        anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: Look.px(24) }
                        visible: !win.asking
                        size: 17; color: Look.steel
                        text: win.acts[win.at].note
                    }
                    Say {
                        anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: Look.px(42) }
                        visible: win.asking !== null
                        size: 17; color: Look.steel
                        textFormat: Text.StyledText
                        text: I18n.tr("Goes ahead by itself in %1 s.").arg("<font color='" + Look.amber + "'>" + win.secs + "</font>")
                    }
                }
            }

            // the two answers straddle the band's lower edge
            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                y: band.y + band.height - height / 2
                spacing: Look.px(32)
                opacity: win.asking ? 1 : 0
                enabled: win.asking !== null
                scale: win.asking ? 1 : 0.8
                Behavior on opacity { NumberAnimation { duration: Look.snap } }
                Behavior on scale { NumberAnimation { duration: Look.quick; easing.type: Easing.OutBack } }
                Act { id: no; width: Look.px(280); height: Look.px(56); icon: "close"; disk: Look.danger; text: I18n.tr("Not yet"); onClicked: win.back(); Ring {} }
                Act { id: yes; width: Look.px(280); height: Look.px(56); icon: "check"; disk: Look.ok; text: win.asking?.verb ?? ""; onClicked: if (win.asking) win.run(win.asking.id); Ring {} }
            }

            Closer {
                x: Look.px(30); y: Look.px(28)
                opacity: veil.opacity
                onClicked: win.back()
            }
        }
    }

    // the whole screen switches off like a tube
    Item {
        id: dark
        anchors.fill: parent
        property real k: 0          // 0 on, 1 a line, 2 gone
        visible: win.going !== ""
        readonly property real flat: Math.min(1, k)
        readonly property real thin: Math.max(0, k - 1)
        Rectangle { anchors.fill: parent; color: "#000000"; opacity: Math.min(1, dark.k * 2.5) }
        Rectangle {
            anchors.centerIn: parent
            width: parent.width * (1 - dark.thin)
            height: Math.max(3, parent.height * (1 - dark.flat))
            color: "#ffffff"
            opacity: dark.thin >= 1 ? 0 : Math.min(1, dark.k * 1.3) * 0.95
        }
        SequentialAnimation {
            id: off
            NumberAnimation { target: dark; property: "k"; from: 0; to: 1; duration: Look.ms(150); easing.type: Easing.InQuad }
            NumberAnimation { target: dark; property: "k"; to: 2; duration: Look.ms(120); easing.type: Easing.InQuad }
            PauseAnimation { duration: 90 }
            ScriptAction { script: win.fire() }
        }
    }
}
