import QtQuick
import QtQuick.Effects
import QtQuick.Shapes
import "panels"
import "parts"

// The card of the open panel: the style's surface, shadow or brackets, the
// header, and the panel's body, built when it opens and kept only until the
// card has left the screen.
Item {
    id: root

    property var look
    property var backend
    property var desk
    property string panel: ""
    readonly property alias body: loader.item
    readonly property bool open: root.panel !== ""
    // 0 just opened, 1 settled
    property real shown: 0
    // going from one panel straight to another: the card stays and changes
    // shape, only the body comes in again
    property bool swapping: false
    // 0 in place, 1 gone: the way out
    property real leaving: 0
    // something is on screen, open or on its way out
    readonly property bool present: String(loader.source) !== ""
    readonly property bool closing: root.present && !root.open
    readonly property var sources: ({
        clock: "panels/ClockPanel.qml", media: "panels/MediaPanel.qml",
        system: "panels/SystemPanel.qml", sound: "panels/SoundPanel.qml",
        bluetooth: "panels/BluetoothPanel.qml", network: "panels/NetworkPanel.qml",
        notifications: "panels/NotificationsPanel.qml", power: "panels/PowerPanel.qml",
        launcher: "panels/LauncherPanel.qml", workspace: "panels/WorkspacePanel.qml",
        window: "panels/WindowPanel.qml", phone: "panels/PhonePanel.qml", tray: "panels/TrayPanel.qml",
        traytip: "panels/TrayTipPanel.qml", traymenu: "panels/TrayMenuPanel.qml",
        menu: "panels/MenuPanel.qml", brightness: "panels/BrightnessPanel.qml",
        battery: "panels/BatteryPanel.qml"
    })

    visible: root.present
    // a card that is leaving takes no pointer and no keys
    enabled: root.open
    // as wide as the body asks: most are 366, the calendar and the phone wider
    width: loader.item ? loader.item.width + 44 : 410
    // a tip or a menu draws no header of its own on the card
    readonly property bool bare: loader.item !== null && loader.item.bare === true
    // the free strip under the content, where the decoration stands
    readonly property int foot: !root.look.ink && !root.bare ? 34 : 0
    height: loader.item ? loader.item.height + (root.bare ? 28 : 74) + Math.max(0, root.foot - 18) : 0

    // the body's own entrance, a step behind the card's
    readonly property real settled: root.look.brutal ? 1 : Math.max(0, Math.min(1, (root.shown - 0.3) / 0.7))

    function load() {
        const url = root.sources[root.panel];
        if (!url) {
            root.leave();
            return;
        }
        // called back while leaving: it returns from where it had got to
        const returning = exit.running;
        const part = 1 - root.leaving;
        exit.stop();
        // from one panel to the next the card is already there: only the new
        // body comes in, from part way
        const before = !returning && root.present;
        // which panel is drawn: it stays while the card leaves
        loader.drawn = root.panel;
        // always a fresh body: its claims and armed actions end with it
        loader.source = "";
        root.leaving = 0;
        loader.setSource(url, { look: root.look, backend: root.backend, desk: root.desk });
        root.swapping = before;
        entrance.from = before ? 0.45 : returning ? 0.6 * part : 0;
        entrance.restart();
    }
    // Closed: what the body was doing ends now, the picture follows. A hidden
    // bar, a fullscreen window and reduced motion skip the way out.
    function leave() {
        entrance.stop();
        if (loader.item)
            loader.item.retire();
        if (!root.present || !root.look.lively || !root.desk.shown || !root.backend.live)
            root.finish();
        else
            exit.restart();
    }
    function finish() {
        exit.stop();
        loader.source = "";
        root.shown = 0;
        root.leaving = 0;
        root.swapping = false;
    }
    Connections {
        target: root.backend
        function onLiveChanged() { if (root.closing && !root.backend.live) root.finish(); }
    }
    onPanelChanged: root.load()

    NumberAnimation {
        id: entrance
        target: root
        property: "shown"
        to: 1
        duration: root.look.enterMs
        easing.type: root.look.brutal ? Easing.OutQuart : Easing.OutCubic
        onFinished: root.swapping = false
    }
    // Brutalismo's shutter slams up, Galdr is cut away by a light, Shizuka
    // dissolves into the paper
    NumberAnimation {
        id: exit
        target: root
        property: "leaving"
        from: 0
        to: 1
        duration: root.look.exitMs
        easing.type: root.look.brutal ? Easing.InQuart : root.look.galdr ? Easing.InCubic : Easing.InOutSine
        onFinished: root.finish()
    }

    Item {
        id: curtain
        // wide enough for the shadow while it clips
        width: parent.width + 12
        // "cut" wipes down and back up, the others fade with a small slide
        readonly property bool wiping: root.look.brutal
            && (root.leaving > 0 || !root.swapping && root.shown < 1)
        readonly property real drawn: parent.height * (root.swapping ? 1 : root.shown) * (1 - root.leaving)
        height: wiping ? drawn : parent.height + 20
        clip: wiping
        opacity: root.look.brutal ? 1 : (root.swapping ? 1 : root.shown) * (1 - root.leaving)
        y: root.look.brutal ? 0 : (root.swapping ? 0 : (1 - root.shown) * -8)
            - root.leaving * (root.look.galdr ? 12 : 6)

        Item {
            id: card
            width: root.width
            height: root.height
            // ink loses its edges as it goes; only while leaving
            layer.enabled: root.look.ink && root.leaving > 0
            layer.effect: MultiEffect {
                blurEnabled: true
                blurMax: 32
                blur: root.leaving
            }
            Behavior on width {
                enabled: root.swapping && !root.look.brutal && root.look.lively
                NumberAnimation { duration: root.look.moveMs; easing.type: root.look.ease }
            }
            Behavior on height {
                enabled: root.swapping && !root.look.brutal && root.look.lively
                NumberAnimation { duration: root.look.moveMs; easing.type: root.look.ease }
            }

            Plate {
                visible: root.look.brutal
                x: 8; y: 9
                width: parent.width; height: parent.height
                radius: root.look.panelRadius
                fill: root.look.shade
            }
            Plate {
                anchors.fill: parent
                radius: root.look.panelRadius
                chamfer: root.look.galdr ? 14 : 0
                fill: root.look.surface
                stroke: root.look.line
                line: 1
            }
            Loader {
                anchors.fill: parent
                anchors.margins: 1
                active: !root.look.ink
                sourceComponent: root.look.galdr ? galdrDecor : brutalDecor
            }
            Component {
                id: brutalDecor
                Decor {
                    look: root.look
                    panel: loader.item ? loader.drawn : ""
                    shown: root.shown
                    bare: root.bare
                    today: root.backend.now
                }
            }
            Component {
                id: galdrDecor
                DecorGaldr {
                    look: root.look
                    panel: loader.item ? loader.drawn : ""
                    shown: root.shown
                    bare: root.bare
                }
            }
            // Galdr's brackets close in on the corners as the card arrives
            Mark {
                // and spring open again as it leaves
                readonly property real away: 10 * (1 - root.shown) + 22 * root.leaving
                visible: root.look.galdr
                // inside the card at rest, as on the notification
                readonly property real at: (root.bare ? 4 : 7) - away
                readonly property real arm: root.bare ? 9 : 20
                d: "M" + at + " " + (at + arm) + "V" + at + "H" + (at + arm)
                    + "M" + (card.width - at - arm) + " " + (card.height - at) + "H" + (card.width - at)
                    + "V" + (card.height - at - arm)
                stroke: root.look.accent
                line: 1.8
            }
            // Shizuka's wash of ink in the corner
            Item {
                visible: root.look.ink && !root.bare
                x: card.width - 58
                y: 4
                width: 52
                height: 52
                // it spreads into the paper as the card arrives, and further as
                // the card dissolves
                scale: 0.55 + 0.45 * root.shown + 2.2 * root.leaving
                Rectangle {
                    width: 52; height: 52; radius: 26
                    color: root.look.alpha(root.look.text, 0.045)
                }
                Rectangle {
                    x: 13; y: 13
                    width: 26; height: 26; radius: 13
                    color: root.look.alpha(root.look.text, 0.06)
                }
            }
            // clicks on the card stay on it, and pin it
            MouseArea {
                anchors.fill: parent
                onWheel: wheel => wheel.accepted = true
            }

            Item {
                visible: !root.bare
                id: header
                x: 22
                y: 14
                width: card.width - 44
                height: 26

                // Brutalismo's red edge drops in a moment after the card
                Rectangle {
                    id: bar
                    visible: root.look.brutal
                    anchors.verticalCenter: parent.verticalCenter
                    width: 3
                    height: Math.round(15 * Math.max(0, Math.min(1, root.shown * 2 - 0.6)))
                    color: root.look.accent
                }
                Text {
                    objectName: "panelTitle"
                    anchors { left: parent.left; verticalCenter: parent.verticalCenter }
                    anchors.leftMargin: root.look.brutal ? 12 : 0
                    textFormat: Text.PlainText
                    text: !loader.item ? "" : root.look.brutal ? loader.item.title
                        : root.look.caps(loader.item.title)
                    color: root.look.text
                    font.family: root.look.galdr ? root.look.display : root.look.family
                    font.weight: root.look.galdr ? Font.DemiBold : root.look.strongWeight
                    font.pixelSize: root.look.galdr ? 18 : root.look.ink ? 11 : 15
                    font.letterSpacing: root.look.galdr ? 1.8 : root.look.ink ? 2.6 : 0
                }
                Meta {
                    anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                    visible: loader.item !== null && !loader.item.hasSwitch
                    width: Math.min(implicitWidth, 230)
                    look: root.look
                    label: loader.item ? loader.item.meta : ""
                }
                Switch {
                    objectName: "headerSwitch"
                    anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                    visible: loader.item !== null && loader.item.hasSwitch
                    look: root.look
                    on: loader.item ? loader.item.switchOn : false
                    onToggled: on => loader.item.switched(on)
                }
            }
            Divider {
                visible: !root.bare
                look: root.look
                x: 28
                y: 46
                width: card.width - 56
            }
            // Galdr's light, cutting across as the card goes: a soft band at 45
            // degrees, painted on the card's own cut outline
            Shape {
                id: slash
                readonly property real band: 220
                // measured along x + y, where the band's edges are straight
                readonly property real head: root.leaving * (card.width + card.height + slash.band)
                visible: root.look.galdr && root.leaving > 0
                preferredRendererType: Shape.CurveRenderer
                ShapePath {
                    strokeColor: "transparent"
                    strokeWidth: -1
                    fillGradient: LinearGradient {
                        x1: (slash.head - slash.band) / 2; y1: x1
                        x2: slash.head / 2; y2: x2
                        GradientStop { position: 0; color: root.look.alpha(root.look.accent, 0) }
                        GradientStop {
                            position: 0.5
                            color: root.look.alpha(root.look.accent, 0.55 * Math.sin(Math.PI * root.leaving))
                        }
                        GradientStop { position: 1; color: root.look.alpha(root.look.accent, 0) }
                    }
                    startX: 0; startY: 0
                    PathLine { x: card.width - 14; y: 0 }
                    PathLine { x: card.width; y: 14 }
                    PathLine { x: card.width; y: card.height }
                    PathLine { x: 14; y: card.height }
                    PathLine { x: 0; y: card.height - 14 }
                    PathLine { x: 0; y: 0 }
                }
            }
            Loader {
                id: loader
                property string drawn: ""
                x: 22
                // whole pixels at rest, so the text is sharp
                y: (root.bare ? 14 : 56) + Math.round(6 * (1 - root.settled))
                opacity: root.settled
            }
        }
    }

    // Brutalismo's blade: a red edge leading the shutter up
    Rectangle {
        visible: root.look.brutal && root.leaving > 0
        y: curtain.drawn - height
        width: root.width
        height: 4
        color: root.look.accent
    }

    // sees every press without taking it, so using a hover panel pins it
    Item {
        anchors.fill: parent
        z: 10
        PointHandler {
            onActiveChanged: if (active) root.desk.controller.pin()
        }
    }
    HoverHandler {
        onHoveredChanged: {
            if (hovered)
                root.desk.controller.enterPanel();
            else
                root.desk.controller.leavePanel();
        }
    }
}
