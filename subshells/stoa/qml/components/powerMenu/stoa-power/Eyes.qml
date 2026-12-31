import QtQuick
import Quickshell
import Ryoku.Ui.Singletons
import shell.services as Ryoku
import "../../../kit"

// Five pairs of eyes. The chosen one opens, the others narrow; what cannot be undone turns red and asks once more.
Leaf {
    id: win
    name: "power"
    veil: 0.975
    readonly property var acts: [
        { id: "lock", name: I18n.tr("Lock"), note: I18n.tr("Everything stays open behind the lock."), eyes: "eyes-hood" },
        { id: "suspend", name: I18n.tr("Sleep"), note: I18n.tr("Stops here and carries on later."), eyes: "eyes-faustina" },
        { id: "logout", name: I18n.tr("Log out"), note: I18n.tr("Closes your apps and signs you out."), eyes: "eyes-antinous" },
        { id: "reboot", name: I18n.tr("Restart"), note: I18n.tr("Closes everything and starts again."), eyes: "eyes-gallus", ask: true },
        { id: "shutdown", name: I18n.tr("Power off"), note: I18n.tr("Closes everything and switches off."), eyes: "eyes-stern", ask: true }]
    property int at: 0
    property bool asking: false
    property int secs: 20
    property string going: ""
    // the pointer chooses only once it moves: opening the menu, or a strip sliding under it, must not change the choice
    property point rest: Qt.point(-1, -1)
    function moved(x, y) { const far = rest.x >= 0 && Math.hypot(x - rest.x, y - rest.y) > 6; if (rest.x < 0 || far) rest = Qt.point(x, y); return far }
    function move(d) { if (win.asking) win.asking = false; win.at = (win.at + d + acts.length) % acts.length }
    function pick(i) { if (win.going || !win.open) return; win.at = i; if (acts[i].ask && !win.asking) { win.secs = 20; win.asking = true } else win.run() }
    function back() { if (win.asking) win.asking = false; else win.ctl.hide() }
    function run() { win.asking = false; win.going = win.acts[win.at].id; blink.start() }
    onOpenChanged: if (open) { going = ""; asking = false; lid.k = 0; keys.forceActiveFocus() }
    Component.onCompleted: Ryoku.Session.watchers++
    Component.onDestruction: Ryoku.Session.watchers--
    Timer { running: win.asking && win.open; interval: 1000; repeat: true; onTriggered: if (--win.secs <= 0) win.run() }

    Item {
        id: keys
        focus: true
        Component.onCompleted: forceActiveFocus()
        Keys.onPressed: e => {
            const n = e.key - Qt.Key_1;
            if (e.key === Qt.Key_Escape) win.back();
            else if (e.key === Qt.Key_Down || e.key === Qt.Key_Right || e.key === Qt.Key_Tab) win.move(1);
            else if (e.key === Qt.Key_Up || e.key === Qt.Key_Left || e.key === Qt.Key_Backtab) win.move(-1);
            else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter || e.key === Qt.Key_Space) win.pick(win.at);
            else if (n >= 0 && n < win.acts.length) { if (win.at !== n) win.asking = false; win.pick(n) }
            else return;
            e.accepted = true;
        }
    }
    component Note: Rectangle {
        property alias text: line.text
        property int horizontalAlignment: 0
        color: "transparent"; height: Look.px(26)
        Rectangle { x: parent.horizontalAlignment === Text.AlignRight ? parent.width - width : 0; width: line.width + Look.px(16); height: parent.height; color: Look.ground; Say { id: line; anchors.centerIn: parent; size: 13; weight: 560; width: Math.min(implicitWidth, parent.parent.width - Look.px(16)) } }
    }
    Column {
        id: stack
        anchors.centerIn: parent; width: Math.min(parent.width * 0.62, Look.px(1100)); spacing: Look.px(10)
        readonly property real slim: Math.min(Look.px(84), win.height * 0.085)
        readonly property real big: Math.min(Look.px(300), win.height * 0.31, width * 0.34)
        Item {
            width: parent.width; height: Look.px(22)
            Say { voice: "micro"; text: I18n.tr("Up %1").arg(Ryoku.Session.uptimeText) }
            Spark { width: Look.px(16); anchors.horizontalCenter: parent.horizontalCenter }
            Say { anchors.right: parent.right; voice: "micro"; text: Ryoku.Session.user }
        }
        Repeater {
            model: win.acts
            Item {
                id: strip
                required property var modelData
                required property int index
                readonly property bool here: win.at === index
                readonly property bool red: here && win.asking
                readonly property real own: win.step(index)
                width: stack.width * own; anchors.horizontalCenter: parent.horizontalCenter; clip: true
                height: here ? stack.big : stack.slim
                Behavior on height { NumberAnimation { duration: Look.ms(380); easing.type: Easing.BezierSpline; easing.bezierCurve: Look.enter } }
                Accessible.role: Accessible.Button; Accessible.name: modelData.name; Accessible.onPressAction: win.pick(index)
                Rectangle { anchors.fill: parent; color: Look.ground }
                Etching {
                    anchors.fill: parent; source: Look.art(strip.modelData.eyes); how: "grain"; cy: 0.5
                    opacity: strip.here ? 1 : 0.42; light: strip.red ? "#E0302F" : Look.stone; tear: strip.red ? 0.14 : 0
                    Behavior on opacity { NumberAnimation { duration: Look.swift } }
                }
                Rectangle { anchors.fill: parent; color: "transparent"; border.width: 1; border.color: strip.red ? Look.red : strip.here ? Look.paper : Look.line }
                // the name lies over them, on the left and on the right in turn
                Rectangle {
                    id: plate
                    height: strip.here ? Look.px(74) : Look.px(40); width: word.width + Look.px(30); color: strip.red ? Look.red : strip.here ? Look.paper : Look.ground
                    x: strip.index % 2 ? parent.width - width : 0; anchors.bottom: parent.bottom
                    Behavior on height { NumberAnimation { duration: Look.swift; easing.type: Easing.OutCubic } }
                    Worn { id: word; anchors.centerIn: parent; height: parent.height * 0.66; width: height * aspect; text: strip.modelData.name; color: strip.red ? "#FFFFFF" : strip.here ? Look.ground : Look.ash; amount: Prefs.wear * 0.5 }
                }
                Note {
                    visible: strip.here && strip.height > stack.big * 0.8
                    x: strip.index % 2 ? Look.px(14) : plate.width + Look.px(16); width: strip.width - plate.width - Look.px(32); horizontalAlignment: strip.index % 2 ? Text.AlignLeft : Text.AlignRight
                    anchors.bottom: parent.bottom; anchors.bottomMargin: Look.px(12)
                    text: strip.red ? I18n.tr("Press again to go ahead. It goes by itself in %1 s.").arg(win.secs) : strip.modelData.note
                }
                MouseArea { anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onPositionChanged: m => { const p = mapToItem(null, m.x, m.y); if (win.moved(p.x, p.y) && win.at !== strip.index) { win.asking = false; win.at = strip.index } } onClicked: win.pick(strip.index) }
            }
        }
    }
    // the screen closes its own eyes, then it happens
    QtObject { id: lid; property real k: 0 }
    Rectangle { visible: lid.k > 0; width: parent.width; height: parent.height / 2 * lid.k; color: "#000000" }
    Rectangle { visible: lid.k > 0; width: parent.width; height: parent.height / 2 * lid.k; anchors.bottom: parent.bottom; color: "#000000" }
    SequentialAnimation {
        id: blink
        NumberAnimation { target: lid; property: "k"; from: 0; to: 1; duration: Look.ms(240); easing.type: Easing.InCubic }
        PauseAnimation { duration: 60 }
        ScriptAction { script: Ryoku.SessionActions.run(win.going) }
        PauseAnimation { duration: 700 }
        ScriptAction { script: win.ctl.hide() }
    }
}
