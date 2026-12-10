import QtQuick
import QtQuick.Effects
import QtQuick.Shapes
import Ryoku.Ui.Singletons
import "shared"
import "shared/parts"
import "shared/lib/draw.js" as Draw

// Yu OSD: the volume, microphone, brightness and keyboard pill in the active
// yu-panda style. The shell's host creates it, feeds it and places it; it only
// draws what it is given.
//   brutal  cuts up from below; a new level knocks the number
//   galdr   slides in behind a 45-degree light; a rise sends another across
//   ink     comes into focus out of a blur; a rise spatters
Item {
    id: root

    // ── what the host sets ──────────────────────────────────────────────
    required property string kind
    required property var screen
    property real us: 1
    property bool shown: false
    property real value: 0
    property real maxValue: 1
    property bool muted: false
    property string icon: ""
    property url iconSource: ""
    property string label: ""

    // ── what the host reads ─────────────────────────────────────────────
    readonly property bool keyboard: root.kind === "keyboard"
    readonly property bool standing: !root.keyboard && prefs.value.position === "side"
    readonly property string placement: root.standing ? "right" : "bottom"
    property real reveal: 0
    // the pill and the room its shadow and brackets need
    readonly property int room: 14
    readonly property int wide: root.standing ? 68 : root.keyboard ? 300 : 420
    readonly property int high: root.standing ? 300 : 68
    implicitWidth: (root.wide + 2 * root.room) * root.us
    implicitHeight: (root.high + 2 * root.room) * root.us

    Prefs { id: prefs }
    Look { id: look }
    readonly property alias style: look

    readonly property bool lively: look.lively
    function play() {
        way.stop();
        if (!root.lively) {
            root.reveal = root.shown ? 1 : 0;
            return;
        }
        way.from = root.reveal;
        way.to = root.shown ? 1 : 0;
        way.duration = root.shown ? look.enterMs : look.exitMs;
        way.start();
    }
    onShownChanged: root.play()
    Component.onCompleted: root.play()
    NumberAnimation {
        id: way
        target: root
        property: "reveal"
        easing.type: look.brutal ? Easing.OutQuart : look.galdr ? Easing.OutCubic : Easing.InOutSine
    }

    // the level glides while on screen; it appears already where it is
    property real level: root.value
    Behavior on level {
        enabled: root.lively && root.reveal > 0.5
        NumberAnimation { duration: look.moveMs; easing.type: look.ease }
    }
    // a rise gets the style's flourish
    property real before: root.value
    property real flourish: 0
    onValueChanged: {
        if (root.value > root.before && root.shown && root.lively)
            rise.restart();
        root.before = root.value;
    }
    NumberAnimation {
        id: rise
        target: root
        property: "flourish"
        from: 1
        to: 0
        duration: look.brutal ? 160 : look.galdr ? 360 : 520
    }

    readonly property string glyph: root.keyboard ? "keyboard"
        : root.kind === "brightness" ? "sun"
        : root.kind === "mic" ? (root.muted ? "micOff" : "mic")
        : root.muted ? "speakerOff" : "speaker"
    readonly property bool boosted: !root.keyboard && root.value > 1.005
    readonly property string number: root.muted ? look.tr("Muted") : Math.round(root.value * 100) + "%"

    Item {
        id: pill
        width: root.wide
        height: root.high
        x: root.room * root.us
        y: root.room * root.us
        scale: root.us
        transformOrigin: Item.TopLeft
        // never quite gone while arriving, so the first frame is painted
        opacity: look.ink ? root.reveal : Math.min(1, root.reveal * 2.5)
        transform: Translate {
            x: look.galdr ? (root.standing ? 18 : -18) * (1 - root.reveal) * root.us : 0
            y: look.brutal ? 30 * (1 - root.reveal) * root.us : 0
        }
        layer.enabled: look.ink && root.reveal > 0 && root.reveal < 1
        layer.effect: MultiEffect {
            blurEnabled: true
            blurMax: 28
            blur: 1 - root.reveal
        }

        readonly property real corner: look.ink ? 34 : look.radius

        Plate {
            visible: look.brutal
            x: 7; y: 7
            width: parent.width; height: parent.height
            radius: pill.corner
            fill: look.shade
        }
        Plate {
            anchors.fill: parent
            radius: pill.corner
            chamfer: look.galdr ? 14 : 0
            fill: look.surface
            stroke: look.line
            line: 1
        }
        Mark {
            visible: look.galdr
            d: "M-6 16V-6H16M" + (pill.width - 16) + " " + (pill.height + 6) + "H" + (pill.width + 6)
                + "V" + (pill.height - 16)
            stroke: look.accent
            line: 1.8
        }

        // ── the symbol ──────────────────────────────────────────────────
        Item {
            id: badge
            x: 10
            y: root.standing ? pill.height - height - 10 : 10
            width: 48
            height: 48
            Plate {
                anchors.fill: parent
                visible: !look.ink && !root.standing
                radius: look.radius
                chamfer: look.galdr ? 12 : 0
                fill: root.muted ? look.alpha(look.accent, look.brutal ? 0.16 : 0.1) : look.accent
                stroke: look.accent
                line: look.brutal ? 2 : 0
            }
            Mark {
                visible: look.ink && !root.standing
                d: look.ink ? Draw.blob(24, 24, 24, 6, 0.2) : ""
                fill: look.alpha(look.text, 0.09)
            }
            Icon {
                anchors.centerIn: parent
                name: root.glyph
                size: 24
                tone: !look.ink && !root.standing && !root.muted ? (look.brutal ? look.accentInk : look.surface)
                    : look.text
            }
        }

        // ── the keyboard layout: words, no level ────────────────────────
        Title {
            objectName: "osdLayout"
            visible: root.keyboard
            anchors { left: badge.right; leftMargin: 18; right: parent.right; rightMargin: 20; verticalCenter: parent.verticalCenter }
            elide: Text.ElideRight
            renderType: Text.CurveRendering
            look: look
            text: look.galdr || look.ink ? look.caps(root.label) : root.label
            font.pixelSize: look.galdr ? 24 : 18
        }

        // ── the level ───────────────────────────────────────────────────
        Level {
            objectName: "osdLevel"
            visible: !root.keyboard
            look: look
            width: root.standing ? root.high - 128 : pill.width - 184
            x: root.standing ? (pill.width - width) / 2 : 78
            y: root.standing ? 46 + width / 2 - height / 2 : (pill.height - height) / 2
            rotation: root.standing ? -90 : 0
            value: root.level
            full: Math.max(1, root.maxValue)
            muted: root.muted
        }

        // ── the number ──────────────────────────────────────────────────
        Title {
            objectName: "osdNumber"
            visible: !root.keyboard
            x: root.standing ? (pill.width - width) / 2
                : pill.width - width - 20 + (look.brutal ? Math.round(5 * root.flourish) : 0)
            y: root.standing ? 16 : (pill.height - height) / 2
            renderType: Text.CurveRendering
            look: look
            text: root.standing ? (root.muted ? "—" : Math.round(root.value * 100)) : root.number
            color: root.boosted ? (look.brutal ? look.accentText : look.ink ? look.accent : look.hot)
                : root.muted ? look.muted : look.text
            font.pixelSize: root.standing ? 17 : root.muted ? (look.galdr ? 19 : 14) : look.galdr ? 25 : look.ink ? 19 : 20
            font.letterSpacing: look.ink ? 2 : 0
        }

        // ── the flourish of a rise ──────────────────────────────────────
        Shape {
            visible: look.galdr && (root.flourish > 0 || root.reveal > 0 && root.reveal < 1)
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                id: glint
                readonly property real t: root.flourish > 0 ? 1 - root.flourish : root.reveal
                readonly property real head: t * (pill.width + pill.height + 90)
                strokeColor: "transparent"
                strokeWidth: -1
                fillGradient: LinearGradient {
                    x1: (glint.head - 90) / 2; y1: x1
                    x2: glint.head / 2; y2: x2
                    GradientStop { position: 0; color: look.alpha(look.accent, 0) }
                    GradientStop { position: 0.5; color: look.alpha(look.accent, 0.4 * Math.sin(Math.PI * glint.t)) }
                    GradientStop { position: 1; color: look.alpha(look.accent, 0) }
                }
                startX: 0; startY: 0
                PathLine { x: pill.width - 14; y: 0 }
                PathLine { x: pill.width; y: 14 }
                PathLine { x: pill.width; y: pill.height }
                PathLine { x: 14; y: pill.height }
                PathLine { x: 0; y: pill.height - 14 }
                PathLine { x: 0; y: 0 }
            }
        }
        Mark {
            readonly property real tip: root.standing ? 0 : 78 + (pill.width - 184)
                * Math.min(1, root.level / Math.max(1, root.maxValue))
            readonly property real off: 10 + 12 * (1 - root.flourish)
            visible: look.ink && !root.standing && root.flourish > 0
            opacity: root.flourish
            d: look.ink && visible ? Draw.circle(tip + off, 34 - off * 0.8, 2.6) + Draw.circle(tip + off * 1.5, 38, 1.8)
                + Draw.circle(tip + off * 0.6, 34 + off, 1.5) : ""
            fill: look.text
        }
    }
}
