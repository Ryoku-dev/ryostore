import QtQuick
import Ryoku.Ui.Singletons
import shell.services as Ryoku
import "../../../kit"

// A ticket: printed picture, the words, and a stub with the time and a barcode of the sender. Urgent ones are printed on red.
// Ryoku keeps the server and the column; this is one card.
Item {
    id: root
    property var notification: null
    property real us: 1
    property int lifespanMs: 0
    property string position: "Right"
    property bool showImages: true
    readonly property var n: notification
    readonly property bool critical: n?.urgency === 2
    readonly property color ground: critical ? Look.red : Look.ground
    readonly property color ink: critical ? "#FFFFFF" : Look.paper
    readonly property color soft: critical ? "#F3C9CF" : Look.ash
    readonly property var actions: Array.from(n?.actions ?? []).filter(a => a.identifier !== "default" && a.text).slice(0, 3)
    readonly property var primary: Array.from(n?.actions ?? []).find(a => a.identifier === "default") ?? null
    readonly property string body: String(n?.body || "").replace(/<img[^>]*>/g, "").replace(/<[^>]*>/g, "").replace(/&lt;/g, "<").replace(/&gt;/g, ">").replace(/&quot;/g, "\"").replace(/&amp;/g, "&").trim()
    readonly property string picture: showImages && n ? Ryoku.Notifs.imageUrl(n.image, false) : ""
    readonly property string appIcon: n ? Ryoku.Notifs.imageUrl(n.appIcon, true) || (n.desktopEntry || n.appName ? Ryoku.Icons.appIcon(n.desktopEntry || n.appName) : "") : ""
    property bool expanded: false
    property string when: ""
    opacity: Stagehand.control ? 0 : 1      // they are in the inbox of the open sheet
    Behavior on opacity { NumberAnimation { duration: Look.quick } }
    implicitWidth: Look.px(400); implicitHeight: card.height + Look.px(8)
    Behavior on implicitHeight { NumberAnimation { duration: Look.quick; easing.type: Easing.OutCubic } }
    Accessible.role: Accessible.AlertMessage; Accessible.name: (n?.summary || "") + ". " + body
    Timer { interval: 30000; repeat: true; running: root.visible; triggeredOnStart: true; onTriggered: root.when = Ryoku.Notifs.shortTimeLabel(root.n, Date.now()) }

    // ---- life: the hatching at the foot is used up; hovering holds it
    property real life: 1
    NumberAnimation { id: drain; target: root; property: "life"; from: 1; to: 0; duration: root.lifespanMs; running: root.lifespanMs > 0 }
    function hold(on) {
        if (root.lifespanMs <= 0 || !root.n) return;
        if (on) { drain.pause(); Ryoku.Notifs.cancelPopupTimeout(root.n.id); return }
        drain.resume();
        const due = Object.assign({}, Ryoku.Notifs.popupExpireAt);
        due[root.n.id] = Date.now() + Math.max(400, root.life * root.lifespanMs);
        Ryoku.Notifs.popupExpireAt = due;
        Ryoku.Notifs.schedulePopupReap();
    }
    HoverHandler { id: over; onHoveredChanged: root.hold(hovered) }
    function open() { if (!root.expanded && words.truncated) { root.expanded = true; return } root.primary?.invoke(); Ryoku.Notifs.removePopup(root.n) }
    function fling(dir) { away.to = dir * root.width * 1.2; away.start() }
    NumberAnimation { id: away; target: card; property: "x"; duration: Look.ms(150); easing.type: Easing.InCubic; onFinished: Ryoku.Notifs.dismiss(root.n) }
    NumberAnimation { id: home; target: card; property: "x"; to: 0; duration: Look.ms(220); easing.type: Easing.OutBack }
    property real printed: Look.still ? 1 : 0
    property real slip: 0
    SequentialAnimation {
        running: !Look.still
        onRunningChanged: Look.boil(root, running)
        NumberAnimation { target: root; property: "printed"; from: 0; to: 1; duration: 360; easing.type: Easing.OutCubic }
        NumberAnimation { target: root; property: "slip"; from: 0.6; to: 0; duration: 420; easing.type: Easing.OutQuad }
    }
    Component.onDestruction: Look.boil(root, false)

    Item {
        id: card
        width: root.width; height: Math.max(Look.px(92), stack.height + Look.px(30))
        opacity: 1 - Math.min(0.8, Math.abs(x) / width)
        rotation: x / width * 5
        Item {
            width: parent.width; height: parent.height * root.printed; clip: true
            Rectangle { width: card.width; height: card.height; color: root.ground; border.width: 1; border.color: root.critical ? Look.red : over.hovered ? Look.paper : Look.line; Dust { anchors.fill: parent } }
            // the picture
            Item {
                id: pic
                x: 1; y: 1; width: Look.px(84); height: card.height - 2; clip: true
                Rectangle { anchors.fill: parent; color: root.critical ? "#A00C24" : Look.panel }
                Etching {
                    id: img
                    anchors.centerIn: parent; width: root.picture ? parent.width : Look.px(54); height: root.picture ? parent.height : width
                    source: root.picture || root.appIcon || Look.art("trajan"); whole: !root.picture; how: root.picture && Prefs.prints !== "colour" ? Prefs.prints : "photo"
                    colour: Prefs.prints === "colour" || over.hovered ? 1 : 0; wide: 220; tear: root.slip; light: root.critical ? "#FFFFFF" : Look.paper; dark: root.critical ? "#6A0014" : Look.shade
                }
                Etching { visible: img.status === Image.Error; anchors.fill: parent; source: Look.art("trajan"); how: "grain"; tear: root.slip }
            }
            Column {
                id: stack
                x: Look.px(98); y: Look.px(12); width: stub.x - x - Look.px(10); spacing: Look.px(3)
                Say { width: parent.width; voice: "micro"; size: 9.5; color: root.soft; text: root.n?.appName || I18n.tr("System") }
                Say { width: parent.width; voice: "gothic"; size: 25; font.capitalization: Font.MixedCase; maximumLineCount: root.expanded ? 3 : 1; wrapMode: Text.Wrap; lineHeight: 0.95; text: root.n?.summary || ""; color: root.ink }
                Say { id: words; width: parent.width; visible: text !== ""; size: 12.5; color: root.soft; wrapMode: Text.Wrap; maximumLineCount: root.expanded ? 10 : 2; lineHeight: 1.08; text: root.body }
                Flow { width: parent.width; spacing: Look.px(6); visible: root.actions.length > 0; topPadding: Look.px(6); Repeater { model: root.actions; Key { required property var modelData; implicitHeight: Look.px(27); size: 10; on: root.critical; text: modelData.text; onClicked: { modelData.invoke(); Ryoku.Notifs.removePopup(root.n) } } } }
            }
            // the perforation and the stub
            Column { x: stub.x - Look.px(1); y: Look.px(5); spacing: Look.px(4); Repeater { model: Math.floor((card.height - Look.px(6)) / Look.px(8)); Rectangle { width: Look.px(1.5); height: Look.px(4); color: root.critical ? "#F3C9CF" : Look.dim } } }
            Item {
                id: stub
                x: card.width - width; width: Look.px(46); height: card.height
                Barcode { upright: true; x: Look.px(10); y: Look.px(10); width: Look.px(14); height: parent.height - Look.px(20); ink: root.ink; text: (root.n?.appName || "STOA").slice(0, 8) }
                Say { voice: "micro"; size: 8.5; color: root.soft; text: root.when; rotation: 90; width: implicitWidth; elide: Text.ElideNone; anchors.verticalCenter: parent.verticalCenter; x: Look.px(34) - width / 2 }
            }
            Hatch { visible: root.lifespanMs > 0; x: Look.px(98); y: card.height - Look.px(9); width: (stub.x - x - Look.px(10)) * root.life; height: Look.px(4); step: Look.px(4); ink: over.hovered ? root.ink : root.critical ? "#F3C9CF" : Look.dim }
        }
        Rectangle { visible: root.printed < 1; width: parent.width; height: Look.px(2); y: parent.height * root.printed; color: root.ink }
        MouseArea {
            anchors.fill: parent; z: -1
            acceptedButtons: Qt.LeftButton | Qt.MiddleButton; cursorShape: Qt.PointingHandCursor
            property real from: 0
            property real moved: 0
            property real stamp: 0
            property real speed: 0
            onPressed: m => { home.stop(); from = mapToItem(root, m.x, 0).x - card.x; moved = 0; speed = 0; stamp = Date.now() }
            onPositionChanged: m => { if (!pressed) return; const x = mapToItem(root, m.x, 0).x - from, now = Date.now(); speed = (x - card.x) / Math.max(1, now - stamp); stamp = now; moved = Math.max(moved, Math.abs(x)); card.x = x }
            onReleased: m => { if (m.button === Qt.MiddleButton) { root.fling(1); return } if (Math.abs(card.x) > Look.px(120) || Math.abs(speed) > 0.9 && Math.abs(card.x) > Look.px(24)) root.fling(card.x > 0 ? 1 : -1); else { home.start(); if (moved < 6) root.open() } }
        }
        // struck out by hand
        Item {
            width: Look.px(24); height: width; x: Look.px(6); y: Look.px(6); opacity: over.hovered ? 1 : 0; visible: opacity > 0
            Rectangle { anchors.fill: parent; color: root.ground }
            Scrawl { kind: "cross"; anchors.fill: parent; anchors.margins: Look.px(5); on: over.hovered; ink: root.ink; hot: shut.containsMouse; thick: Look.px(2.4); span: 220 }
            Press { id: shut; anchors.fill: parent; onActed: root.fling(1); Accessible.role: Accessible.Button; Accessible.name: I18n.tr("Dismiss") }
        }
    }
}
