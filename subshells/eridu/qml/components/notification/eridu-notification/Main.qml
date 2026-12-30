import QtQuick
import Quickshell.Widgets
import Ryoku.Ui.Singletons
import shell.services as Ryoku
import "../../../kit"

// The speaker toast: a dotted capsule with the sender breaking out of its right end.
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
    readonly property var actions: Array.from(n?.actions ?? []).filter(a => a.identifier !== "default" && a.text).slice(0, 3)
    readonly property var primary: Array.from(n?.actions ?? []).find(a => a.identifier === "default") ?? null
    readonly property string body: String(n?.body || "").replace(/<img[^>]*>/g, "").replace(/<[^>]*>/g, "").replace(/&lt;/g, "<").replace(/&gt;/g, ">").replace(/&quot;/g, "\"").replace(/&amp;/g, "&").trim()
    readonly property string picture: showImages && n ? Ryoku.Notifs.imageUrl(n.image, false) : ""
    readonly property string appIcon: n ? Ryoku.Notifs.imageUrl(n.appIcon, true) || (n.desktopEntry || n.appName ? Ryoku.Icons.appIcon(n.desktopEntry || n.appName) : "") : ""
    readonly property bool wide: probe.status === Image.Ready && probe.implicitWidth > probe.implicitHeight * 1.3
    property bool expanded: false
    property string when: ""

    implicitWidth: Look.px(400)
    implicitHeight: card.height + Look.px(4)
    Behavior on implicitHeight { NumberAnimation { duration: Look.quick; easing.type: Easing.OutCubic } }
    Accessible.role: Accessible.AlertMessage
    Accessible.name: (n?.summary || "") + ". " + body

    Image { id: probe; visible: false; source: root.picture; asynchronous: true }
    Timer { interval: 30000; repeat: true; running: root.visible; triggeredOnStart: true; onTriggered: root.when = Ryoku.Notifs.shortTimeLabel(root.n, Date.now()) }

    // ---- life: a line that drains; hovering holds the card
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

    function open() {
        if (!root.expanded && (words.truncated)) { root.expanded = true; return }
        root.primary?.invoke();
        Ryoku.Notifs.removePopup(root.n);
    }
    function fling(dir) { away.to = dir * root.width * 1.2; away.start() }
    NumberAnimation { id: away; target: card; property: "x"; duration: Look.ms(140); easing.type: Easing.InCubic; onFinished: Ryoku.Notifs.dismiss(root.n) }
    NumberAnimation { id: home; target: card; property: "x"; to: 0; duration: Look.ms(220); easing.type: Easing.OutBack }

    // arriving: a squash against the edge it came from
    property real squash: 0
    ParallelAnimation {
        running: true
        NumberAnimation { target: root; property: "squash"; from: 1; to: 0; duration: Look.ms(190); easing.type: Easing.OutBack; easing.overshoot: 2.4 }
        NumberAnimation { target: face; property: "scale"; from: 0.3; to: 1; duration: Look.ms(330); easing.type: Easing.OutBack; easing.overshoot: 2.2 }
    }

    Item {
        id: card
        width: root.width
        height: Math.max(Look.px(82), stack.height + Look.px(26))
        opacity: 1 - Math.min(0.8, Math.abs(x) / width)
        transform: Scale { origin.x: root.position === "Left" ? 0 : root.width; origin.y: card.height / 2; xScale: 1 + 0.07 * root.squash; yScale: 1 - 0.13 * root.squash }

        Capsule {
            id: shell_
            width: parent.width - Look.px(16); height: parent.height
            radius: Math.min(height / 2, Look.px(34))
            rim: Look.px(5)
            rimColor: root.critical ? Look.danger : over.hovered ? Look.rimHi : Look.rim
            fill: Look.void_
            dotted: true
        }
        MouseArea {
            id: drag
            anchors.fill: parent
            acceptedButtons: Qt.LeftButton | Qt.MiddleButton
            cursorShape: Qt.PointingHandCursor
            property real from: 0
            property real moved: 0
            property real stamp: 0
            property real speed: 0
            onPressed: m => { home.stop(); from = mapToItem(root, m.x, 0).x - card.x; moved = 0; speed = 0; stamp = Date.now() }
            onPositionChanged: m => {
                if (!pressed) return;
                const x = mapToItem(root, m.x, 0).x - from, now = Date.now();
                speed = (x - card.x) / Math.max(1, now - stamp); stamp = now;
                moved = Math.max(moved, Math.abs(x));
                card.x = x;
            }
            onReleased: m => {
                if (m.button === Qt.MiddleButton) { root.fling(1); return }
                if (Math.abs(card.x) > Look.px(120) || Math.abs(speed) > 0.9 && Math.abs(card.x) > Look.px(24)) root.fling(card.x > 0 ? 1 : -1);
                else { home.start(); if (moved < 6) root.open() }
            }
        }

        Column {
            id: stack
            x: Look.px(24); y: Look.px(12)
            width: face.x - x - Look.px(12)
            spacing: Look.px(2)
            Row {
                width: parent.width; spacing: Look.px(6)
                Alert { visible: root.critical; size: 14; anchors.verticalCenter: parent.verticalCenter }
                Say { voice: "micro"; size: 12; color: root.critical ? "#FF5A45" : Look.mute; width: Math.min(implicitWidth, parent.width - age.width - Look.px(40)); text: root.n?.appName || I18n.tr("System") }
                Say { id: age; voice: "micro"; size: 12; text: root.when }
            }
            Say { width: parent.width; voice: "act"; size: 15; maximumLineCount: root.expanded ? 3 : 1; wrapMode: Text.Wrap; text: root.n?.summary || "" }
            Say {
                id: words
                width: parent.width; visible: text !== ""
                size: 13; font.italic: true; color: Look.blend(Look.void_, Look.paper, 0.82)
                wrapMode: Text.Wrap; maximumLineCount: root.expanded ? 10 : 2; lineHeight: 1.05
                text: root.body
            }
            ClippingRectangle {
                visible: root.wide
                width: parent.width; height: visible ? Math.min(Look.px(root.expanded ? 190 : 112), width * probe.implicitHeight / Math.max(1, probe.implicitWidth)) : 0
                radius: Look.px(10); color: Look.shell
                Image { anchors.fill: parent; source: root.wide ? root.picture : ""; fillMode: Image.PreserveAspectCrop; sourceSize.width: Look.px(640); asynchronous: true }
            }
            Flow {
                width: parent.width; spacing: Look.px(6)
                visible: root.actions.length > 0
                topPadding: Look.px(5)
                Repeater {
                    model: root.actions
                    Act {
                        required property var modelData
                        required property int index
                        height: Look.px(34)
                        width: Math.min(implicitWidth, stack.width)
                        text: modelData.text
                        onClicked: { modelData.invoke(); Ryoku.Notifs.removePopup(root.n) }
                    }
                }
            }
        }

        // life line
        Rectangle {
            visible: root.lifespanMs > 0
            x: Look.px(34); y: card.height - Look.px(10); height: Look.px(3); radius: height / 2
            width: (shell_.width - Look.px(68)) * root.life
            color: over.hovered ? Look.voltA : Look.rimHi
        }

        // the sender, breaking out of the end
        Item {
            id: face
            width: Look.px(66); height: width
            x: card.width - width; y: Math.min(Look.px(8), (card.height - height) / 2)
            Rectangle { anchors.fill: parent; radius: width / 2; color: Look.hair }
            Rectangle { anchors.fill: parent; anchors.margins: 1; radius: width / 2; color: root.critical ? Look.danger : over.hovered ? Look.rimHi : Look.rim }
            ClippingRectangle {
                anchors.fill: parent; anchors.margins: Look.px(5); radius: width / 2; color: Agents.accent
                Image {
                    id: avatar
                    anchors.fill: parent
                    anchors.margins: root.picture !== "" && !root.wide ? 0 : Look.px(10)
                    source: root.picture !== "" && !root.wide ? root.picture : root.appIcon
                    sourceSize: Qt.size(Look.px(132), Look.px(132)); fillMode: Image.PreserveAspectCrop; asynchronous: true
                }
                Say { anchors.centerIn: parent; visible: avatar.status !== Image.Ready; voice: "stamp"; size: 30; color: "#ffffff"; text: (root.n?.appName || "!").slice(0, 1).toUpperCase() }
            }
        }
        Closer {
            solid: true
            width: Look.px(36); height: Look.px(24)
            x: face.x - width * 0.45; y: -Look.px(3)
            opacity: over.hovered ? 1 : 0; visible: opacity > 0
            Behavior on opacity { NumberAnimation { duration: Look.snap } }
            onClicked: root.fling(1)
        }
    }
}
