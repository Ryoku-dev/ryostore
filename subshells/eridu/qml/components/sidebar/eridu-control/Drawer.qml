import QtQuick
import Quickshell
import Ryoku.Ui.Singletons
import shell.services as Ryoku
import "../../../kit"

FocusScope {
    id: root
    property var screen: null
    property bool open: false
    signal closeRequested()
    property int tab: 0
    property string detail: ""       // "wifi" or "bt" while a socket is opened up
    readonly property real pad: Look.px(18)

    function sample(on) {
        Ryoku.Sysinfo.setActive(root, on);
        Ryoku.StatsFeed.setActive(root, on);
        Ryoku.PowerProfiles.setActive(root, on);
        Ryoku.Session.watchers = Math.max(0, Ryoku.Session.watchers + (on ? 1 : -1));
        if (on) Ryoku.Devices.startProbes(root); else Ryoku.Devices.stopProbes(root);
    }
    Component.onCompleted: sample(true)
    Component.onDestruction: sample(false)
    onOpenChanged: if (open) { detail = ""; forceActiveFocus() }
    onTabChanged: if (tab === 1) Ryoku.Notifs.markSeen()

    Keys.onEscapePressed: e => { if (root.detail) { root.detail = ""; wheel.forceActiveFocus() } else root.closeRequested(); }
    Keys.onPressed: e => {
        // the first arrow or Tab lands on the wheel; a mouse user never sees a focus ring
        if (root.tab === 0 && !root.detail && (root.Window.activeFocusItem === root || root.Window.activeFocusItem === null) && [Qt.Key_Left, Qt.Key_Right, Qt.Key_Up, Qt.Key_Down, Qt.Key_Tab].includes(e.key)) { wheel.forceActiveFocus(); e.accepted = true; return }
        if (e.key === Qt.Key_PageDown || e.key === Qt.Key_PageUp || (e.modifiers & Qt.ControlModifier && e.key === Qt.Key_Tab)) { root.tab = 1 - root.tab; e.accepted = true; }
    }

    // a volt edge runs ahead of the drawer
    Rectangle {
        width: Look.px(10); height: parent.height - Look.px(60); y: Look.px(30); radius: width / 2
        color: Look.voltA
        x: (1 - box.k) * Look.px(90) - Look.px(4)
        opacity: box.k > 0 && box.k < 0.98 ? 1 : 0
    }

    Rise {
        id: box
        anchors.fill: parent
        on: root.open
        Housing {
            width: root.width; height: root.height
            radius: Look.px(32)
            Backdrop { anchors.fill: parent; anchors.margins: Look.px(10); word: "CONTROL"; size: 190; rows: 3; tilt: -13; running: root.open; tone: Look.blend(Look.ink, Look.paper, 0.035) }
        }
    }

    Rise {
        id: head
        on: root.open; step: 1
        x: root.pad; y: root.pad; width: parent.width - root.pad * 2; height: Look.px(62)
        Profile {
            width: head.width
            onSettings: { Quickshell.execDetached(["ryoku-shell", "subshell-settings"]); root.closeRequested() }
            onPower: { Quickshell.execDetached(["ryoku-shell", "power"]); root.closeRequested() }
        }
    }
    Rise {
        id: tabs
        on: root.open; step: 2
        x: root.pad; y: head.y + head.height + Look.px(10); width: head.width; height: Look.px(46)
        Tabs {
            width: tabs.width; height: Look.px(46)
            index: root.tab
            model: [{ label: I18n.tr("Gear"), icon: "tune" }, { label: Ryoku.Notifs.inbox.length ? I18n.tr("Inbox %1").arg(Ryoku.Notifs.inbox.length) : I18n.tr("Inbox"), icon: "mail" }]
            onChosen: i => { root.detail = ""; root.tab = i }
        }
    }

    Item {
        id: pages
        x: root.pad; width: head.width
        anchors { top: tabs.bottom; topMargin: Look.px(10); bottom: parent.bottom; bottomMargin: root.pad }
        clip: true

        Flickable {
            id: flick
            anchors.fill: parent
            visible: root.tab === 0 && !links.opened
            contentHeight: gear.height + Look.px(4)
            boundsBehavior: Flickable.StopAtBounds
            interactive: contentHeight > height
            // keyboard focus is never left below the fold
            function reveal(item) {
                if (!item) return;
                const y = item.mapToItem(flick.contentItem, 0, 0).y;
                if (y < contentY) contentY = Math.max(0, y - Look.px(8));
                else if (y + item.height > contentY + height) contentY = Math.min(contentHeight - height, y + item.height - height + Look.px(8));
            }
            readonly property var focused: Window.activeFocusItem
            onFocusedChanged: { let p = focused; while (p && p !== gear) p = p.parent; if (p) reveal(focused) }
            Column {
                id: gear
                width: flick.width
                spacing: Look.px(18)
                Rise {
                    width: parent.width; on: root.open && root.tab === 0; step: 3
                    Wheel { id: wheel; width: gear.width; onDetailAsked: kind => root.detail = kind }
                }
                Rise {
                    width: parent.width; on: root.open && root.tab === 0; step: 4
                    Levels { width: gear.width }
                }
                Rise {
                    width: parent.width; on: root.open && root.tab === 0; step: 5
                    Vitals { width: gear.width }
                }
            }
        }
        Links {
            id: links
            width: parent.width; height: parent.height
            visible: opened || x < width - 1
            readonly property bool opened: root.detail !== ""
            kind: root.detail || kind
            open: opened && root.open
            x: opened ? 0 : width
            Behavior on x { NumberAnimation { duration: Look.quick; easing.type: Easing.BezierSpline; easing.bezierCurve: Look.enter } }
            onBack: { root.detail = ""; wheel.forceActiveFocus() }
        }
        Loader {
            anchors.fill: parent
            active: root.tab === 1
            sourceComponent: Inbox {
                open: root.open
                onActed: root.closeRequested()
            }
        }
    }
}
