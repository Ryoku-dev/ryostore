/* SPDX-License-Identifier: GPL-3.0-only */
pragma ComponentBehavior: Bound
import QtQuick
import "../../theme"
import "../../primitives"
import "../../services"

// session rail + live notification inbox.
Item {
    id: root

    property var panelHost: null

    readonly property var notifsSvc: Runtime.hostNotifs
    readonly property var inbox: (notifsSvc && notifsSvc.inbox) ? notifsSvc.inbox : []
    readonly property bool dndOn: notifsSvc ? !!notifsSvc.dnd
        : (Runtime.hostToggles ? !!Runtime.hostToggles.dnd : false)
    readonly property string userName: Runtime.hostSession ? String(Runtime.hostSession.user || "user") : "user"
    readonly property string hostName: Runtime.hostSession ? String(Runtime.hostSession.host || "desk") : "desk"
    readonly property string uptimeText: Runtime.hostSession ? String(Runtime.hostSession.uptimeText || "") : ""

    property string armedAction: ""
    property int hovActionIdx: -1
    property int hovNotifIdx: -1
    property real fuseFrac: 1.0

    readonly property var actions: [
        { id: "lock",     label: "LOCK",  desc: "lock desk now",       danger: false, confirm: false },
        { id: "suspend",  label: "SLEEP", desc: "suspend system",      danger: false, confirm: true  },
        { id: "logout",   label: "OUT",   desc: "end desktop session", danger: true,  confirm: true  },
        { id: "reboot",   label: "BOOT",  desc: "restart machine",     danger: true,  confirm: true  },
        { id: "shutdown", label: "OFF",   desc: "power off machine",   danger: true,  confirm: true  }
    ]

    function _actionDesc(id) {
        for (let i = 0; i < actions.length; i++) if (actions[i].id === id) return actions[i].desc;
        return id;
    }

    function _fireAction(id) {
        armedAction = "";
        fuseAnim.stop();
        if (root.panelHost) root.panelHost.closeRequested();
        if (Runtime.hostSessionActions && typeof Runtime.hostSessionActions.run === "function")
            Runtime.hostSessionActions.run(id);
    }

    function _tapAction(act) {
        if (!act.confirm) {
            _fireAction(act.id);
            return;
        }
        if (armedAction === act.id) {
            _fireAction(act.id);
        } else {
            armedAction = act.id;
            fuseFrac = 1.0;
            fuseAnim.restart();
        }
    }

    function _urgencyColor(n) {
        const u = n ? Number(n.urgency || 1) : 1;
        if (u === 2) return Pyro.ember;
        if (u === 0) return Pyro.smoke;
        return Pyro.flame;
    }

    function _notifTime(n) {
        if (!notifsSvc || !n) return "";
        if (typeof notifsSvc.timeLabel === "function") return String(notifsSvc.timeLabel(n) || "");
        return "";
    }

    function _notifIcon(n) {
        if (!notifsSvc || !n) return "";
        const raw = n.image || n.appIcon || "";
        if (!raw) return "";
        if (typeof notifsSvc.imageUrl === "function")
            return String(notifsSvc.imageUrl(raw, !n.image) || "");
        return String(raw);
    }

    onVisibleChanged: {
        if (visible) {
            if (notifsSvc && typeof notifsSvc.markSeen === "function") notifsSvc.markSeen();
            if (Runtime.hostSession) Runtime.hostSession.watchers = (Runtime.hostSession.watchers || 0) + 1;
        } else {
            armedAction = "";
            fuseAnim.stop();
            if (Runtime.hostSession && Runtime.hostSession.watchers > 0)
                Runtime.hostSession.watchers = Runtime.hostSession.watchers - 1;
        }
    }
    Component.onDestruction: {
        if (visible && Runtime.hostSession && Runtime.hostSession.watchers > 0)
            Runtime.hostSession.watchers = Runtime.hostSession.watchers - 1;
    }

    SequentialAnimation {
        id: fuseAnim
        NumberAnimation { target: root; property: "fuseFrac"; from: 1.0; to: 0.0; duration: 4200; easing.type: Easing.Linear }
        ScriptAction { script: root.armedAction = "" }
    }

    implicitHeight: root.height > 0 ? root.height : 520

    Column {
        id: mainCol
        anchors.fill: parent
        spacing: 12

        Row {
            width: parent.width
            spacing: 8

            Column {
                width: parent.width - settingsBtn.width - 8
                anchors.verticalCenter: parent.verticalCenter
                spacing: 1
                Label {
                    voice: "display"; size: 20
                    color: Pyro.bone
                    text: "SESSION"
                }
                Label {
                    width: parent.width
                    voice: "mono"; size: 10
                    color: Pyro.ash
                    text: root.userName + "@" + root.hostName
                        + (root.uptimeText.length > 0 ? ("  \u00B7  up " + root.uptimeText) : "")
                }
            }

            Item {
                id: settingsBtn
                width: 82; height: 30
                anchors.verticalCenter: parent.verticalCenter
                BoneSlab {
                    anchors.fill: parent; small: true
                    hovered: setHov.hovered
                    pressed: setTap.pressed
                    fill: setHov.hovered ? Pyro.ember : Pyro.char2
                    Label {
                        anchors.centerIn: parent
                        voice: "mono"; size: 10
                        color: setHov.hovered ? Pyro.hot : Pyro.bone2
                        text: "settings"
                    }
                }
                HoverHandler { id: setHov; cursorShape: Qt.PointingHandCursor }
                TapHandler {
                    id: setTap
                    onTapped: {
                        if (root.panelHost) {
                            root.panelHost.closeRequested();
                            Runtime.toggleSettings(root.panelHost.targetScreen);
                        }
                    }
                }
            }
        }

        Item {
            id: actionRail
            width: parent.width
            height: 44
            readonly property real slotW: Math.floor((width - 4 * 6) / 5)
            readonly property int armedIdx: {
                for (let i = 0; i < root.actions.length; i++)
                    if (root.actions[i].id === root.armedAction) return i;
                return -1;
            }
            property real glideX: 0
            Connections {
                target: root
                function onHovActionIdxChanged() {
                    if (root.hovActionIdx >= 0)
                        actionRail.glideX = root.hovActionIdx * (actionRail.slotW + 6);
                }
            }
            onArmedIdxChanged: if (armedIdx >= 0) glideX = armedIdx * (slotW + 6)
            Behavior on glideX {
                enabled: !Settings.motionReduced
                NumberAnimation { duration: 155; easing.type: Easing.OutBack; easing.overshoot: 1.15 }
            }

            // Gliding hover / arm outline
            Chamfer {
                visible: root.hovActionIdx >= 0 || actionRail.armedIdx >= 0
                x: Math.round(actionRail.glideX) - 2
                y: -2
                width: actionRail.slotW + 4; height: 48
                cut: 5; fill: "transparent"
                strokeColor: actionRail.armedIdx >= 0 ? Pyro.ember : Pyro.core
                strokeW: 2
                z: 2
            }

            Row {
                anchors.fill: parent
                spacing: 6
                z: 1
                Repeater {
                    model: root.actions
                    delegate: Item {
                        id: actBtn
                        required property var modelData
                        required property int index
                        readonly property bool armed: root.armedAction === modelData.id
                        width: actionRail.slotW
                        height: 44

                        Chamfer {
                            x: 2; y: 2; width: parent.width; height: parent.height
                            cut: 4; fill: Pyro.ink; strokeW: 0
                        }
                        Chamfer {
                            anchors.fill: parent; cut: 4
                            fill: actBtn.armed ? (actBtn.modelData.danger ? Pyro.blood : Pyro.ember)
                                : (actHov.hovered ? Pyro.char2 : Pyro.char0)
                            strokeColor: Pyro.ink; strokeW: 2
                        }

                        Column {
                            anchors.centerIn: parent
                            spacing: 2
                            Rectangle {
                                anchors.horizontalCenter: parent.horizontalCenter
                                width: 12; height: 3
                                color: actBtn.armed ? Pyro.hot
                                    : (actBtn.modelData.danger ? Pyro.blood : Pyro.flame)
                            }
                            Label {
                                anchors.horizontalCenter: parent.horizontalCenter
                                voice: "mono"; size: 10
                                color: actBtn.armed ? Pyro.bone : (actHov.hovered ? Pyro.core : Pyro.bone2)
                                text: actBtn.modelData.label
                            }
                        }

                        HoverHandler {
                            id: actHov; cursorShape: Qt.PointingHandCursor
                            onHoveredChanged: {
                                if (hovered) root.hovActionIdx = actBtn.index;
                                else if (root.hovActionIdx === actBtn.index) root.hovActionIdx = -1;
                            }
                        }
                        TapHandler { onTapped: root._tapAction(actBtn.modelData) }
                    }
                }
            }
        }

        Item {
            id: confirmStrip
            width: parent.width
            height: root.armedAction.length > 0 ? 40 : 0
            clip: true
            Behavior on height {
                enabled: !Settings.motionReduced
                NumberAnimation { duration: 165; easing.type: Easing.OutBack; easing.overshoot: 1.08 }
            }

            Chamfer {
                anchors.fill: parent; cut: 5
                fill: Pyro.coal
                strokeColor: Pyro.ember; strokeW: 2
            }

            // Shrinking fuse timer bar along bottom edge
            Rectangle {
                anchors { left: parent.left; bottom: parent.bottom; margins: 2 }
                height: 3
                width: Math.max(0, Math.round((parent.width - 4) * root.fuseFrac))
                color: Pyro.flame
            }

            Row {
                anchors { fill: parent; leftMargin: 10; rightMargin: 8; bottomMargin: 3 }
                spacing: 8
                Label {
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width - 122
                    voice: "mono"; size: 10
                    color: Pyro.hot
                    text: "tap " + root.armedAction.toUpperCase() + " again \u00B7 " + root._actionDesc(root.armedAction)
                }
                Item {
                    width: 58; height: 24
                    anchors.verticalCenter: parent.verticalCenter
                    BoneSlab {
                        anchors.fill: parent; small: true
                        fill: Pyro.char2
                        Label { anchors.centerIn: parent; voice: "mono"; size: 9; color: Pyro.ash; text: "cancel" }
                    }
                    HoverHandler { cursorShape: Qt.PointingHandCursor }
                    TapHandler { onTapped: { root.armedAction = ""; fuseAnim.stop(); } }
                }
                Item {
                    width: 48; height: 24
                    anchors.verticalCenter: parent.verticalCenter
                    BoneSlab {
                        anchors.fill: parent; small: true
                        fill: Pyro.ember
                        Label { anchors.centerIn: parent; voice: "mono"; size: 9; color: Pyro.hot; text: "do it" }
                    }
                    HoverHandler { cursorShape: Qt.PointingHandCursor }
                    TapHandler { onTapped: if (root.armedAction.length > 0) root._fireAction(root.armedAction) }
                }
            }
        }

        Rectangle {
            width: parent.width
            height: 2
            color: Pyro.ink
        }

        Row {
            id: notifHeader
            width: parent.width
            height: 28
            spacing: 8

            Row {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - 134
                spacing: 8
                Label {
                    anchors.verticalCenter: parent.verticalCenter
                    voice: "label"; size: 13
                    color: Pyro.bone
                    text: "Notifications"
                }
                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: Math.max(22, cntLbl.implicitWidth + 10)
                    height: 18
                    color: root.inbox.length > 0 ? Pyro.ember : Pyro.char2
                    border.width: 1; border.color: Pyro.ink
                    Label {
                        id: cntLbl
                        anchors.centerIn: parent
                        voice: "mono"; size: 10
                        color: root.inbox.length > 0 ? Pyro.hot : Pyro.ash
                        text: String(root.inbox.length)
                    }
                }
            }

            // DND toggle chip
            Item {
                width: 56; height: 26
                anchors.verticalCenter: parent.verticalCenter
                BoneSlab {
                    anchors.fill: parent; small: true
                    selected: root.dndOn
                    hovered: dndHov.hovered && !root.dndOn
                    pressed: dndTap.pressed
                    fill: root.dndOn ? Pyro.ember : Pyro.char2
                    Label {
                        anchors.centerIn: parent
                        voice: "mono"; size: 9
                        color: root.dndOn ? Pyro.hot : Pyro.ash
                        text: "dnd"
                    }
                }
                HoverHandler { id: dndHov; cursorShape: Qt.PointingHandCursor }
                TapHandler {
                    id: dndTap
                    onTapped: if (Runtime.hostToggles && typeof Runtime.hostToggles.toggleDnd === "function")
                        Runtime.hostToggles.toggleDnd()
                }
            }

            // Clear all button
            Item {
                width: 62; height: 26
                anchors.verticalCenter: parent.verticalCenter
                opacity: root.inbox.length > 0 ? 1.0 : 0.45
                BoneSlab {
                    anchors.fill: parent; small: true
                    hovered: clrHov.hovered && root.inbox.length > 0
                    pressed: clrTap.pressed && root.inbox.length > 0
                    fill: (clrHov.hovered && root.inbox.length > 0) ? Pyro.blood : Pyro.char2
                    Label {
                        anchors.centerIn: parent
                        voice: "mono"; size: 9
                        color: (clrHov.hovered && root.inbox.length > 0) ? Pyro.bone : Pyro.bone2
                        text: "clear"
                    }
                }
                HoverHandler { id: clrHov; cursorShape: root.inbox.length > 0 ? Qt.PointingHandCursor : Qt.ArrowCursor }
                TapHandler {
                    id: clrTap
                    onTapped: if (root.inbox.length > 0 && root.notifsSvc && typeof root.notifsSvc.clearAll === "function")
                        root.notifsSvc.clearAll()
                }
            }
        }

        Item {
            id: listHost
            width: parent.width
            height: Math.max(120, mainCol.height - y)

            // Empty quiet desk state
            Chamfer {
                visible: root.inbox.length === 0
                anchors.fill: parent
                cut: 8; fill: Pyro.char0; strokeColor: Pyro.ink; strokeW: 2

                Column {
                    anchors.centerIn: parent
                    spacing: 6
                    Rectangle {
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: 24; height: 4
                        color: root.dndOn ? Pyro.ember : Pyro.char3
                    }
                    Label {
                        anchors.horizontalCenter: parent.horizontalCenter
                        voice: "mono"; size: 12
                        color: Pyro.ash
                        text: root.dndOn ? "do not disturb active" : "no notifications"
                    }
                    Label {
                        anchors.horizontalCenter: parent.horizontalCenter
                        voice: "mono"; size: 10
                        color: Pyro.smoke
                        text: root.notifsSvc ? "desk is quiet" : "notifications unavailable standalone"
                    }
                }
            }

            Flickable {
                id: notifFlick
                visible: root.inbox.length > 0
                anchors.fill: parent
                clip: true
                contentWidth: width
                contentHeight: notifCol.implicitHeight + 6
                boundsBehavior: Flickable.StopAtBounds

                Column {
                    id: notifCol
                    width: notifFlick.width
                    spacing: 8

                    Repeater {
                        model: root.inbox
                        delegate: Item {
                            id: nCard
                            required property var modelData
                            required property int index
                            readonly property string nApp: String((modelData && modelData.appName) || "app")
                            readonly property string nSum: String((modelData && modelData.summary) || "")
                            readonly property string nBody: String((modelData && modelData.body) || "")
                            readonly property string nTime: root._notifTime(modelData)
                            readonly property string nIcon: root._notifIcon(modelData)
                            readonly property color urgCol: root._urgencyColor(modelData)
                            readonly property bool isHov: nHov.hovered

                            width: notifCol.width
                            height: Math.max(66, nContent.implicitHeight + 20)

                            Chamfer {
                                x: 3; y: 3; width: parent.width; height: parent.height
                                cut: 6; fill: Pyro.ink; strokeW: 0
                            }
                            Chamfer {
                                anchors.fill: parent; cut: 6
                                fill: nCard.isHov ? Pyro.char2 : Pyro.char0
                                strokeColor: nCard.isHov ? Pyro.core : Pyro.ink
                                strokeW: 2
                            }

                            // Hard left urgency bar
                            Rectangle {
                                x: 2; y: 6
                                width: 4
                                height: Math.max(12, parent.height - 12)
                                color: nCard.urgCol
                            }

                            Row {
                                id: nContent
                                anchors {
                                    left: parent.left; right: parent.right; top: parent.top
                                    leftMargin: 12; rightMargin: 34; topMargin: 10
                                }
                                spacing: 9

                                // Dithered app icon (optional)
                                Rectangle {
                                    visible: nCard.nIcon.length > 0
                                    width: 26; height: 26
                                    anchors.top: parent.top
                                    color: Pyro.ink
                                    border.width: 1; border.color: Pyro.char3
                                    PyroIcon {
                                        anchors.centerIn: parent
                                        width: 22; height: 22
                                        source: nCard.nIcon
                                        sampleSize: 20
                                        pixel: 2
                                    }
                                }

                                Column {
                                    width: parent.width - (nCard.nIcon.length > 0 ? 35 : 0)
                                    spacing: 3

                                    Row {
                                        width: parent.width
                                        spacing: 6
                                        Label {
                                            width: parent.width - (timeLbl.visible ? timeLbl.implicitWidth + 6 : 0)
                                            voice: "mono"; size: 9
                                            color: nCard.urgCol
                                            text: nCard.nApp
                                        }
                                        Label {
                                            id: timeLbl
                                            visible: nCard.nTime.length > 0
                                            voice: "mono"; size: 9
                                            color: Pyro.smoke
                                            text: nCard.nTime
                                        }
                                    }

                                    Label {
                                        visible: nCard.nSum.length > 0
                                        width: parent.width
                                        voice: "label"; size: 12
                                        color: Pyro.bone
                                        wrapMode: Text.Wrap
                                        maximumLineCount: 2
                                        text: nCard.nSum
                                    }

                                    Label {
                                        visible: nCard.nBody.length > 0
                                        width: parent.width
                                        voice: "mono"; size: 10
                                        color: Pyro.ash
                                        wrapMode: Text.Wrap
                                        maximumLineCount: 3
                                        text: nCard.nBody
                                    }
                                }
                            }

                            // Per-notification dismiss button
                            Item {
                                anchors { top: parent.top; right: parent.right; topMargin: 7; rightMargin: 7 }
                                width: 22; height: 22
                                BoneSlab {
                                    anchors.fill: parent; small: true
                                    hovered: disHov.hovered
                                    pressed: disTap.pressed
                                    fill: disHov.hovered ? Pyro.ember : Pyro.char1
                                    Label {
                                        anchors.centerIn: parent
                                        voice: "mono"; size: 11
                                        color: disHov.hovered ? Pyro.hot : Pyro.ash
                                        text: "\u00D7"
                                    }
                                }
                                HoverHandler { id: disHov; cursorShape: Qt.PointingHandCursor }
                                TapHandler {
                                    id: disTap
                                    onTapped: if (root.notifsSvc && typeof root.notifsSvc.dismiss === "function")
                                        root.notifsSvc.dismiss(nCard.modelData)
                                }
                            }

                            HoverHandler { id: nHov }
                        }
                    }
                }
            }
        }
    }
}
