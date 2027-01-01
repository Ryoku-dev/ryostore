/* SPDX-License-Identifier: GPL-3.0-only */
pragma ComponentBehavior: Bound
import QtQuick
import "../../theme"
import "../../primitives"
import "../../services"

// flames stay strictly outside the card perimeter in fire.frag; clicking burns the card away first.
Item {
    id: root

    property var notification: null
    property real us: 1
    property int lifespanMs: 0
    property string position: "Right"
    property bool showImages: true

    readonly property real s: Math.max(0.75, root.us)
    readonly property int fireEdge: Math.round(16 * root.s)
    readonly property int cardMarginX: Math.round(14 * root.s)
    readonly property int cardMarginTop: Math.round(18 * root.s)
    readonly property int cardMarginBottom: Math.round(10 * root.s)

    readonly property int urgency: root.notification ? Number(root.notification.urgency || 1) : 1
    readonly property bool isCritical: root.urgency === 2
    readonly property bool isLow: root.urgency === 0
    readonly property string appName: root.notification ? String(root.notification.appName || "notify") : "notify"
    readonly property string summary: root.notification ? String(root.notification.summary || "") : ""
    readonly property string body: root.notification ? String(root.notification.body || "") : ""
    readonly property string rawIcon: {
        if (!root.showImages || !root.notification) return "";
        const img = root.notification.image ? String(root.notification.image) : "";
        if (img.length > 0) return img;
        return root.notification.appIcon ? String(root.notification.appIcon) : "";
    }
    readonly property string resolvedIcon: {
        if (root.rawIcon.length === 0) return "";
        if (root.rawIcon.indexOf("/") === 0) return "file://" + root.rawIcon;
        if (root.rawIcon.indexOf(":") > 0) return root.rawIcon;
        if (typeof Apps.hostIconPath === "function") return String(Apps.hostIconPath(root.rawIcon, true) || "");
        return "image://icon/" + root.rawIcon;
    }

    readonly property color urgColor: root.isCritical ? Pyro.core : (root.isLow ? Pyro.smoke : Pyro.flame)
    readonly property real fireHeat: root.isCritical ? 1.18 : (root.isLow ? 0.56 : 0.88)

    property real fuseFrac: 1.0
    property string arrivedTime: ""
    property real _seed: ((root.notification && root.notification.id) ? (Math.abs(Number(root.notification.id)) * 0.173) % 1.0 : 0.37)

    function _stampTime() {
        const now = new Date();
        const hh = String(now.getHours()).padStart(2, "0");
        const mm = String(now.getMinutes()).padStart(2, "0");
        root.arrivedTime = hh + ":" + mm;
    }

    function _restartFuse() {
        fuseAnim.stop();
        root.fuseFrac = 1.0;
        if (root.lifespanMs > 0) {
            fuseAnim.duration = root.lifespanMs;
            fuseAnim.start();
        }
    }

    property bool _burningOut: false
    property real burnProg: 1.0
    property point burnOrigin: Qt.point(200, 48)

    function _dismissAt(localX, localY) {
        if (root._burningOut) return;
        root._burningOut = true;
        fuseAnim.stop();
        root.burnOrigin = Qt.point(
            Math.max(0, Math.min(card.width, localX)),
            Math.max(0, Math.min(card.height, localY))
        );
        if (Settings.motionReduced) {
            if (root.notification && typeof root.notification.dismiss === "function")
                root.notification.dismiss();
            return;
        }
        sparks.burstArc(card.x + root.burnOrigin.x, card.y + root.burnOrigin.y, 18, -1.2, 1.8);
        burnOutAnim.restart();
    }

    function _dismiss() {
        _dismissAt(card.width - 20, 20);
    }

    SequentialAnimation {
        id: burnOutAnim
        NumberAnimation {
            target: root
            property: "burnProg"
            from: 1.0
            to: 0.0
            duration: 360
            easing.type: Easing.InCubic
        }
        ScriptAction {
            script: {
                if (root.notification && typeof root.notification.dismiss === "function")
                    root.notification.dismiss();
            }
        }
    }

    onLifespanMsChanged: root._restartFuse()
    Component.onCompleted: {
        root._stampTime();
        root._restartFuse();
    }

    NumberAnimation {
        id: fuseAnim
        target: root
        property: "fuseFrac"
        from: 1.0
        to: 0.0
        easing.type: Easing.Linear
    }

    implicitWidth: Math.round(400 * root.s)
    implicitHeight: Math.max(Math.round(78 * root.s), cardBody.implicitHeight + Math.round(28 * root.s))
        + root.cardMarginTop + root.cardMarginBottom

    RetroFire {
        id: edgeFire
        visible: root.visible && !root._burningOut
        running: visible && !Settings.motionReduced
        mode: "frame"
        x: card.x - root.fireEdge
        y: card.y - root.fireEdge
        width: card.width + root.fireEdge * 2
        height: card.height + root.fireEdge * 2
        edge: root.fireEdge
        pixel: 3
        intensity: root.fireHeat + (cardHover.hovered ? 0.18 : 0)
        seed: root._seed
        fps: Pyro.pixelFps
        z: 1
    }

    // ── SOLID FLAME-FREE MESSAGE CARD ─────────────────────────────────
    Item {
        id: card
        x: root.cardMarginX
        y: root.cardMarginTop
        width: Math.max(120, root.width - root.cardMarginX * 2)
        height: Math.max(48, root.height - root.cardMarginTop - root.cardMarginBottom)
        z: 3

        // Hard 4 px ink offset shadow
        Chamfer {
            x: 4; y: 4
            width: parent.width; height: parent.height
            cut: Math.round(7 * root.s)
            fill: Pyro.ink
            strokeW: 0
        }

        // Solid dark flat-shaded CharMesh interior (high contrast, zero fire inside)
        Item {
            anchors.fill: parent
            clip: true

            CharMesh {
                anchors.fill: parent
                cellSize: 38
                seed: 14.3 + root._seed * 10
                lightAt: Qt.point(card.width * 0.5, -16)
                lightReach: Math.round((240 + (root.isCritical ? 140 : 0)) * root.s)
                heat: root.isCritical ? 0.62 : (root.isLow ? 0.22 : 0.40)
            }
        }

        // Crisp 3 px chamfered ink border (brightens to flame on critical / hover)
        Chamfer {
            anchors.fill: parent
            cut: Math.round(7 * root.s)
            fill: "transparent"
            strokeColor: root.isCritical ? Pyro.ember : (cardHover.hovered ? Pyro.flame : Pyro.ink)
            strokeW: Pyro.stroke
        }

        // Main content layout
        Row {
            id: cardBody
            anchors {
                left: parent.left; right: parent.right; top: parent.top
                leftMargin: Math.round(16 * root.s)
                rightMargin: Math.round(42 * root.s)
                topMargin: Math.round(11 * root.s)
            }
            spacing: Math.round(10 * root.s)

            // Optional dithered app/sender icon
            Rectangle {
                visible: root.resolvedIcon.length > 0
                width: Math.round(34 * root.s)
                height: Math.round(34 * root.s)
                anchors.top: parent.top
                anchors.topMargin: 2
                color: Pyro.ink
                border.width: 2
                border.color: root.isCritical ? Pyro.ember : Pyro.char3

                PyroIcon {
                    anchors.centerIn: parent
                    width: Math.round(28 * root.s)
                    height: Math.round(28 * root.s)
                    source: root.resolvedIcon
                    sampleSize: 28
                    pixel: 2
                    selected: root.isCritical
                }
            }

            Column {
                width: Math.max(80, cardBody.width - (root.resolvedIcon.length > 0 ? Math.round(44 * root.s) : 0))
                spacing: Math.round(3 * root.s)

                // App name + urgency tag + timestamp
                Row {
                    width: parent.width
                    spacing: Math.round(6 * root.s)

                    Label {
                        width: Math.max(20, parent.width - timeTextLbl.implicitWidth - (critTag.visible ? critTag.implicitWidth + 12 : 6))
                        voice: "mono"
                        size: Math.round(10 * root.s)
                        color: root.urgColor
                        text: root.appName
                    }

                    Rectangle {
                        id: critTag
                        visible: root.isCritical
                        anchors.verticalCenter: parent.verticalCenter
                        width: critLbl.implicitWidth + 8
                        height: Math.round(14 * root.s)
                        color: Pyro.ember
                        border.width: 1; border.color: Pyro.ink
                        Label {
                            id: critLbl
                            anchors.centerIn: parent
                            voice: "mono"
                            size: Math.round(8 * root.s)
                            color: Pyro.hot
                            text: "urgent"
                        }
                    }

                    Label {
                        id: timeTextLbl
                        anchors.verticalCenter: parent.verticalCenter
                        voice: "mono"
                        size: Math.round(9 * root.s)
                        color: Pyro.smoke
                        text: root.arrivedTime
                    }
                }

                // Notification title/summary
                Label {
                    visible: root.summary.length > 0
                    width: parent.width
                    voice: "label"
                    size: Math.round(13 * root.s)
                    color: Pyro.bone
                    wrapMode: Text.Wrap
                    maximumLineCount: 2
                    text: root.summary
                }

                // Notification body text (razor sharp on dark CharMesh)
                Label {
                    visible: root.body.length > 0
                    width: parent.width
                    voice: "mono"
                    size: Math.round(11 * root.s)
                    color: Pyro.bone2
                    wrapMode: Text.Wrap
                    maximumLineCount: 4
                    text: root.body
                }
            }
        }

        // Shrinking burning fuse bar along bottom edge (only when popup has a timeout)
        Item {
            visible: root.lifespanMs > 0
            anchors {
                left: parent.left; right: parent.right; bottom: parent.bottom
                leftMargin: Math.round(8 * root.s)
                rightMargin: Math.round(8 * root.s)
                bottomMargin: Math.round(4 * root.s)
            }
            height: 4

            Rectangle { anchors.fill: parent; color: Pyro.ink }
            Rectangle {
                height: parent.height
                width: Math.max(0, Math.round(parent.width * root.fuseFrac))
                color: root.isCritical ? Pyro.core
                    : (root.fuseFrac < 0.25 ? Pyro.ember : Pyro.flame)
            }
            // Bright burning ember tip at the end of the fuse
            Rectangle {
                visible: root.fuseFrac > 0.02
                x: Math.max(0, Math.round(parent.width * root.fuseFrac) - 3)
                y: -1
                width: 4
                height: 6
                color: Pyro.hot
            }
        }

        // Dismiss X button
        Item {
            anchors {
                top: parent.top; right: parent.right
                topMargin: Math.round(8 * root.s)
                rightMargin: Math.round(8 * root.s)
            }
            width: Math.round(24 * root.s)
            height: Math.round(24 * root.s)
            z: 5

            BoneSlab {
                anchors.fill: parent
                small: true
                hovered: xHov.hovered
                pressed: xTap.pressed
                fill: xHov.hovered ? Pyro.ember : Pyro.char1
                Label {
                    anchors.centerIn: parent
                    voice: "mono"
                    size: Math.round(11 * root.s)
                    color: xHov.hovered ? Pyro.hot : Pyro.ash
                    text: "\u00D7"
                }
            }
            HoverHandler { id: xHov; cursorShape: Qt.PointingHandCursor }
            TapHandler {
                id: xTap
                onTapped: root._dismissAt(card.width - Math.round(20 * root.s), Math.round(20 * root.s))
            }
        }

        // Clicking the card body ignites and burns the card away from the click point
        HoverHandler { id: cardHover }
        TapHandler {
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            onTapped: function(eventPoint) {
                root._dismissAt(eventPoint.position.x, eventPoint.position.y);
            }
        }
    }

    // Reverse circular burn-through shader played on click / close
    BurnReveal {
        x: card.x
        y: card.y
        width: card.width
        height: card.height
        source: card
        progress: root.burnProg
        origin: root.burnOrigin
        band: 30
        pixel: 3
        z: 4
    }

    PixelParticles {
        id: sparks
        anchors.fill: parent
        kind: "sparks"
        z: 6
    }
}
