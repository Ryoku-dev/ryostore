import QtQuick
import Quickshell
import Ryoku.Ui.Singletons
import shell.services as Ryoku
import "../../../kit"

FocusScope {
    id: root
    property bool open: false
    signal closeRequested()
    property int tab: 0
    property string detail: ""                 // "wifi" or "bt" while one of them is opened up
    readonly property real pad: Look.px(22)
    function sample(on) {
        Ryoku.PowerProfiles.setActive(root, on);
        Ryoku.Session.watchers = Math.max(0, Ryoku.Session.watchers + (on ? 1 : -1));
        if (on) Ryoku.Devices.startProbes(root); else Ryoku.Devices.stopProbes(root);
    }
    Component.onCompleted: { sample(true); born = true; Stagehand.control = open }
    Component.onDestruction: { sample(false); Stagehand.control = false }
    onOpenChanged: { Stagehand.control = open; if (open) { detail = ""; forceActiveFocus(); if (Stagehand.leaf) Stagehand.leaf.hide() } }
    onTabChanged: if (tab === 1) Ryoku.Notifs.markSeen()
    Keys.onEscapePressed: root.detail ? root.detail = "" : root.closeRequested()
    Keys.onPressed: e => { if (e.key === Qt.Key_PageDown || e.key === Qt.Key_PageUp || (e.modifiers & Qt.ControlModifier && e.key === Qt.Key_Tab)) { root.tab = 1 - root.tab; e.accepted = true } }
    property bool born: false
    property real k: born && open ? 1 : 0
    Behavior on k { NumberAnimation { duration: root.open ? Look.ms(340) : Look.ms(200); easing.type: Easing.BezierSpline; easing.bezierCurve: root.open ? Look.enter : Look.leave } }
    function step(i) { return Math.max(0, Math.min(1, root.k * 1.8 - i * 0.12)) }

    Item {
        id: page
        width: parent.width - Look.px(10); height: parent.height - Look.px(20); y: Look.px(10); x: (1 - root.k) * (width + Look.px(20))
        Slip { anchors.fill: parent; edge: Look.dim }

        // ---- somebody watches the switches
        Item {
            id: head
            x: 1; y: 1; width: parent.width - 2; height: Look.px(120); clip: true
            Etching { anchors.fill: parent; source: Look.art(root.tab ? "eyes-hood" : "eyes-hadrian"); how: "grain"; shown: root.step(0); cy: 0.45; onSourceChanged: jolt.restart(); NumberAnimation on tear { id: jolt; from: 0.8; to: 0; duration: Look.ms(300) } }
            Rectangle { anchors.bottom: parent.bottom; height: Look.px(26); width: who.implicitWidth + Look.px(18); x: root.pad - Look.px(1); color: Look.ground; Say { id: who; anchors.centerIn: parent; voice: "wide"; size: 14; text: Ryoku.Session.user } }
            Rectangle { anchors.bottom: parent.bottom; height: Look.px(26); width: up.implicitWidth + Look.px(18); anchors.right: parent.right; anchors.rightMargin: root.pad; color: Look.ground; Say { id: up; anchors.centerIn: parent; voice: "micro"; size: 10; text: I18n.tr("Up %1").arg(Ryoku.Session.uptimeText) } }
        }
        Rectangle { y: head.height; x: 1; width: parent.width - 2; height: 1; color: Look.line }
        Item {
            id: nav
            x: root.pad; y: head.height + Look.px(14); width: parent.width - 2 * x; height: Look.px(34)
            Tabs { x: Look.px(8); anchors.verticalCenter: parent.verticalCenter; size: 13; index: root.tab; model: [I18n.tr("Switches"), Ryoku.Notifs.inbox.length ? I18n.tr("Inbox %1").arg(Ryoku.Notifs.inbox.length) : I18n.tr("Inbox")]; onChosen: i => { root.detail = ""; root.tab = i } }
            Row {
                anchors { right: parent.right; verticalCenter: parent.verticalCenter } spacing: Look.px(6)
                Key { icon: "tune"; Accessible.name: I18n.tr("Stoa settings"); onClicked: { Quickshell.execDetached(["ryoku-shell", "subshell-settings"]); root.closeRequested() } }
                Key { icon: "power_settings_new"; danger: true; Accessible.name: I18n.tr("Power"); onClicked: { Quickshell.execDetached(["ryoku-shell", "power"]); root.closeRequested() } }
            }
        }
        Item {
            id: pages
            x: root.pad; y: nav.y + nav.height + Look.px(16); width: nav.width; height: parent.height - y - root.pad; clip: true
            Switches { anchors.fill: parent; visible: root.tab === 0 && links.x > 1; page: root; onDetailAsked: k => root.detail = k }
            Links {
                id: links
                width: parent.width; height: parent.height; visible: x < width - 1
                kind: root.detail || kind; open: root.detail !== "" && root.open; x: root.detail !== "" ? 0 : width
                Behavior on x { NumberAnimation { duration: Look.swift; easing.type: Easing.OutCubic } }
                onBack: root.detail = ""
            }
            Loader { anchors.fill: parent; active: root.tab === 1; sourceComponent: Inbox { onActed: root.closeRequested() } }
        }
    }
}
