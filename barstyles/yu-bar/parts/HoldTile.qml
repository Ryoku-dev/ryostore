import QtQuick
import "../lib/draw.js" as Draw

// One session action. With `holdMs` 0 a click runs it. Otherwise it has to be
// held: `progress` fills while pressed, drains when released early, and the
// action runs a moment after it is full, once the style's closing mark is shown.
//   brutal  red blocks climb, the kanji appears, a seal stamps the tile
//   galdr   eight runes light around a growing crystal, which then splits
//   ink     a brush circle is drawn, then ink floods the centre
Item {
    id: root

    property var look
    property string actionId: ""
    property string label: ""
    property string farewell: ""
    property string icon: ""
    property string kanji: ""
    property string runes: "ᚠᚢᚦᚨᚱᚲᚷᚹ"
    property string watermark: ""
    property int holdMs: 0
    property bool big: false
    property bool chosen: false
    property bool hot: false
    // how long the closing mark shows before the action runs
    property int settleMs: 650

    property real progress: 0
    property bool done: false
    readonly property bool holding: !root.done && root.progress > 0 && filling.running
    // under reduced motion only a bar fills
    readonly property bool calm: root.look.enterMs === 0
    readonly property bool showy: root.big && !root.calm
    readonly property color ink: root.done ? root.look.controlInk
        : root.chosen && !root.big ? root.look.selectedText : root.look.text

    signal activated()
    signal pressed()
    signal entered()

    function press() {
        root.pressed();
        if (root.done)
            return;
        if (root.holdMs <= 0) {
            root.activated();
            return;
        }
        drain.stop();
        filling.duration = Math.max(1, root.holdMs * (1 - root.progress));
        filling.restart();
    }
    function release() {
        if (root.done || root.holdMs <= 0 || root.progress === 0)
            return;
        filling.stop();
        drain.restart();
    }
    // stops where it is: the picture stays, the action can no longer run
    function halt() {
        filling.stop();
        settle.stop();
    }
    // gives up, also after the bar is full and before the action ran
    function cancel() {
        if (root.progress === 0)
            return false;
        filling.stop();
        settle.stop();
        root.done = false;
        drain.restart();
        return true;
    }

    NumberAnimation {
        id: filling
        target: root; property: "progress"; to: 1
        onFinished: {
            root.done = true;
            settle.restart();
        }
    }
    // letting go early drains it in the style's tempo: Brutalismo drops at
    // once, Shizuka's ink recedes slowly; a short hold drains sooner
    NumberAnimation {
        id: drain
        target: root; property: "progress"; to: 0
        duration: root.calm ? 0 : (root.look.brutal ? 150 : root.look.galdr ? 260 : 340) * Math.max(0.4, root.progress)
        easing.type: root.look.ease
    }
    Timer { id: settle; interval: root.settleMs; onTriggered: root.activated() }

    scale: root.holding && !root.look.ink ? 0.98 : 1
    Behavior on scale { NumberAnimation { duration: root.look.hoverMs } }

    // the pointer on a tile at rest: its watermark stirs
    property real near: area.containsMouse && root.progress === 0 && !root.done ? 1 : 0
    Behavior on near {
        enabled: !root.look.brutal && !root.calm
        NumberAnimation { duration: root.look.moveMs; easing.type: root.look.ease }
    }
    // a small tile makes room for its bar while held
    property real room: !root.big && root.progress > 0 && !root.done ? 1 : 0
    Behavior on room {
        enabled: !root.calm
        NumberAnimation { duration: root.look.moveMs; easing.type: root.look.ease }
    }

    // the stamp's short shake
    property real shake: 0
    SequentialAnimation {
        running: root.done && root.look.brutal && !root.calm
        NumberAnimation { target: root; property: "shake"; to: 5; duration: 40 }
        NumberAnimation { target: root; property: "shake"; to: -4; duration: 50 }
        NumberAnimation { target: root; property: "shake"; to: 2; duration: 50 }
        NumberAnimation { target: root; property: "shake"; to: 0; duration: 50 }
    }

    Item {
        id: face
        x: root.shake
        width: parent.width
        height: parent.height
        clip: true

        Plate {
            anchors.fill: parent
            radius: root.look.ink ? 14 : root.look.radius
            chamfer: root.look.chamfer
            fill: root.done && !root.look.ink ? root.look.accent
                : root.chosen && !root.big ? root.look.selectedFill
                : area.containsMouse || root.chosen ? root.look.hoverFill : root.look.alpha(root.look.raised, 0.7)
            stroke: root.look.ink ? root.look.text : root.look.accent
            line: root.chosen && !root.done && (root.big || !root.look.brutal) ? 1.4 : 0
        }

        // ── big tiles ───────────────────────────────────────────────────
        // what stands behind the icon at rest
        Item {
            anchors.fill: parent
            visible: root.big && root.progress === 0
            Text {
                visible: !root.look.ink
                // Galdr's rune rises and brightens, Brutalismo's kanji darkens
                anchors { right: parent.right; rightMargin: 14; top: parent.top; topMargin: Math.round(6 - 5 * root.near) }
                text: root.look.galdr ? root.watermark : root.kanji
                textFormat: Text.PlainText
                color: root.look.galdr ? root.look.accent : root.look.text
                opacity: root.look.galdr ? 0.13 + 0.12 * root.near : 0.07 + 0.06 * root.near
                font.family: root.look.galdr ? root.look.runes : root.look.serif
                font.pixelSize: root.look.galdr ? 60 : 72
                font.weight: Font.Bold
            }
            Rectangle {
                visible: root.look.brutal
                x: 14; y: 14; width: 8 + 10 * root.near; height: 8
                color: root.look.accent
            }
            Mark {
                x: parent.width / 2 - width / 2; y: 36; width: 120; height: 120
                visible: root.look.galdr
                d: "M60 2L118 60L60 118L2 60Z"
                // mix() drops alpha, so the hairline is faded here instead
                stroke: root.look.alpha(root.look.mix(root.look.text, root.look.accent, root.near),
                    0.12 + 0.48 * root.near)
                line: 1
            }
            // Shizuka's circle turns a little under the pointer, and darkens
            Mark {
                x: parent.width / 2 - width / 2; y: 36; width: 120; height: 120
                visible: root.look.ink
                rotation: 24 * root.near
                d: root.look.ink ? Draw.enso(60, 60, 50, -100, 320, 5) : ""
                fill: root.look.alpha(root.look.text, 0.14 + 0.08 * root.near)
            }
        }

        // brutal: blocks climbing from above the label
        Item {
            id: blocks
            visible: root.showy && root.look.brutal && root.progress > 0 && !root.done
            anchors.fill: parent
            readonly property int rows: 11
            readonly property int cols: 9
            readonly property int lit: Math.ceil(root.progress * blocks.rows)
            readonly property real cellW: (width - 12) / blocks.cols
            readonly property real cellH: (height - 52) / blocks.rows
            Repeater {
                model: root.look.brutal && root.showy ? blocks.rows * blocks.cols : 0
                delegate: Rectangle {
                    required property int index
                    readonly property int row: Math.floor(index / blocks.cols)
                    x: 8 + (index % blocks.cols) * blocks.cellW
                    y: blocks.height - 44 - (row + 1) * blocks.cellH
                    width: blocks.cellW - 4
                    height: blocks.cellH - 4
                    visible: row < blocks.lit
                    color: root.look.accent
                    opacity: row === blocks.lit - 1 ? 0.95 : 0.55
                }
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                y: 18 + (1 - root.progress) * 30
                text: root.kanji
                textFormat: Text.PlainText
                color: root.look.text
                opacity: 0.08 + 0.34 * root.progress
                font.family: root.look.serif
                font.pixelSize: 110
                font.weight: Font.Bold
            }
            Rectangle {
                visible: root.progress >= 0.7
                anchors { right: parent.right; rightMargin: 12; top: parent.top; topMargin: 12 }
                width: 52; height: 52
                color: "transparent"
                border.width: 3
                border.color: root.look.text
                Text {
                    anchors.centerIn: parent
                    text: "判"
                    color: root.look.text
                    font.family: root.look.serif
                    font.pixelSize: 30
                    font.weight: Font.Bold
                }
            }
        }

        // galdr: the ring of runes and the crystal
        Item {
            id: ring
            visible: root.showy && root.look.galdr && root.progress > 0
            x: parent.width / 2 - 80
            y: 14
            width: 160
            height: 160
            readonly property int lit: Math.floor(root.progress * 8 + 0.001)
            readonly property real reach: 64
            function px(i) { return 80 + ring.reach * Math.cos((i * 45 - 90) * Math.PI / 180); }
            function py(i) { return 80 + ring.reach * Math.sin((i * 45 - 90) * Math.PI / 180); }
            function path(count) {
                let out = "";
                for (let i = 0; i <= count; i++)
                    out += (i ? "L" : "M") + ring.px(i % 8).toFixed(1) + " " + ring.py(i % 8).toFixed(1);
                return out;
            }
            Mark {
                d: ring.path(8)
                stroke: root.look.alpha(root.done ? root.look.controlInk : root.look.text, 0.2)
                line: 1
            }
            Mark {
                visible: !root.done && ring.lit > 0
                d: ring.path(ring.lit)
                stroke: root.look.accent
                line: 2.6
            }
            Repeater {
                model: root.look.galdr && root.showy ? 8 : 0
                delegate: Item {
                    id: rune
                    required property int index
                    readonly property bool lit: rune.index < ring.lit || root.done
                    // each rune flares as it lights
                    onLitChanged: if (rune.lit && !root.done && !root.calm) flare.restart()
                    NumberAnimation {
                        id: flare
                        target: rune; property: "scale"; from: 1.5; to: 1
                        duration: 260; easing.type: Easing.OutBack
                    }
                    x: ring.px(rune.index) - 13
                    y: ring.py(rune.index) - 13
                    width: 26
                    height: 26
                    Plate {
                        anchors.fill: parent
                        chamfer: 7
                        fill: root.done ? root.look.surface : rune.lit ? root.look.accent : root.look.raised
                    }
                    Text {
                        anchors.centerIn: parent
                        text: root.runes.charAt(rune.index)
                        color: root.done ? root.look.accent : rune.lit ? root.look.surface : root.look.muted
                        font.family: root.look.runes
                        font.pixelSize: 15
                    }
                }
            }
            Mark {
                readonly property real d2: 16 + 24 * root.progress
                visible: !root.done
                d: "M80 " + (80 - d2) + "L" + (80 + d2 * 0.78) + " 80L80 " + (80 + d2) + "L" + (80 - d2 * 0.78) + " 80Z"
                fill: root.look.alpha(root.look.accent, 0.08 + 0.3 * root.progress)
                stroke: root.look.accent
                line: 1.5
            }
            // split in two, drifting apart
            property real split: root.calm ? 1 : 0
            NumberAnimation on split { running: root.done && root.look.galdr && !root.calm; from: 0; to: 1; duration: 420; easing.type: Easing.OutBack }
            Mark {
                visible: root.done
                x: -9 * ring.split
                d: "M76 40L42 80L76 120L69 86Z"
                fill: root.look.surface
            }
            Mark {
                visible: root.done
                x: 9 * ring.split
                d: "M84 40L118 80L84 120L77 86Z"
                fill: root.look.surface
            }
        }
        // the light that crosses the finished tile
        Mark {
            id: light
            property real t: 0
            visible: root.done && root.look.galdr && !root.calm
            x: -120 + (face.width + 120) * light.t
            d: "M70 0H140L70 " + face.height + "H0Z"
            fill: root.look.alpha(root.look.text, 0.35)
            NumberAnimation on t { running: root.done && root.look.galdr && !root.calm; from: 0; to: 1; duration: 550; easing.type: Easing.InOutCubic }
        }

        // ink: the circle being brushed
        Item {
            id: brush
            visible: root.showy && root.look.ink && root.progress > 0 && !root.done
            x: parent.width / 2 - 80
            y: 14
            width: 160
            height: 160
            Mark {
                d: root.look.ink && brush.visible ? Draw.blob(80, 80, 10 + 40 * root.progress, 5, 0.3) : ""
                fill: root.look.alpha(root.look.text, 0.05 + 0.1 * root.progress)
            }
            Mark {
                d: root.look.ink ? Draw.enso(80, 80, 62, 0, 359, 1.6) : ""
                fill: root.look.alpha(root.look.text, 0.1)
            }
            Mark {
                d: root.look.ink && brush.visible ? Draw.enso(80, 80, 62, -100, 345 * root.progress, 15) : ""
                fill: root.look.text
            }
        }

        // icon and label
        Icon {
            id: symbol
            anchors.horizontalCenter: parent.horizontalCenter
            y: root.big ? 74 : Math.round(24 - 9 * root.room)
            visible: !root.done
            name: root.icon
            size: root.big ? 40 : 26
            weight: root.big ? 1.5 : 1.7
            tone: root.hot && root.look.brutal && root.progress === 0 ? root.look.accentText : root.ink
        }
        T {
            visible: !root.done || root.big
            anchors {
                horizontalCenter: parent.horizontalCenter; bottom: parent.bottom
                bottomMargin: root.big ? 32 : Math.round(16 + 12 * root.room)
            }
            width: Math.min(implicitWidth, root.width - 12)
            look: root.look
            text: root.done ? root.farewell : root.big && (root.look.galdr || root.look.ink)
                ? root.look.caps(root.label) : root.label
            color: root.ink === root.look.controlInk && root.look.ink ? root.look.text : root.ink
            font.family: root.big && root.look.galdr ? root.look.display : root.look.family
            font.weight: root.big ? root.look.galdr ? Font.Bold : root.look.strongWeight : root.look.strongWeight
            font.pixelSize: root.big ? root.look.galdr ? 20 : 15 : 13
            font.letterSpacing: root.big && !root.look.brutal ? 2 : 0
            z: 2
        }
        Meta {
            // under reduced motion the bar below says how far it is
            visible: root.big && !root.done && (root.showy || root.progress === 0)
            anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 12 }
            look: root.look
            label: root.progress > 0 ? Math.round(root.progress * 100) + "%" : root.look.tr("Hold")
            font.pixelSize: 9
        }

        // small held tiles, and every tile under reduced motion
        Progress {
            visible: root.progress > 0 && !root.done && !root.showy
            anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: 8; bottomMargin: root.big ? 12 : 9 }
            height: 10
            look: root.look
            value: root.progress
        }
        // a small tile's closing mark
        T {
            visible: root.done && !root.big
            anchors.centerIn: parent
            look: root.look
            text: root.farewell
            color: root.look.ink ? root.look.text : root.look.controlInk
            font.weight: Font.Bold
        }

        // brutal: the seal, stamped
        Item {
            visible: root.done && root.big && root.look.brutal
            anchors.horizontalCenter: parent.horizontalCenter
            y: 26
            width: 124
            height: 124
            NumberAnimation on scale { running: root.done && root.look.brutal && !root.calm; from: 1.6; to: 1; duration: 200; easing.type: Easing.InCubic }
            Rectangle { x: 6; y: 6; width: parent.width; height: parent.height; color: root.look.shade }
            Rectangle { anchors.fill: parent; color: root.look.text }
            Rectangle {
                anchors.fill: parent
                anchors.margins: 8
                color: "transparent"
                border.width: 4
                border.color: root.look.accent
            }
            Text {
                anchors.centerIn: parent
                text: root.kanji
                color: root.look.accent
                font.family: root.look.serif
                font.pixelSize: 84
                font.weight: Font.Bold
            }
        }
        // ink: the flood and the character it uncovers
        Item {
            visible: root.done && root.big && root.look.ink
            anchors.horizontalCenter: parent.horizontalCenter
            y: 14
            width: 160
            height: 160
            NumberAnimation on scale { running: root.done && root.look.ink && !root.calm; from: 0.4; to: 1; duration: 450; easing.type: Easing.OutCubic }
            Mark {
                d: root.look.ink && root.done ? Draw.blob(80, 80, 72, 12, 0.2) + Draw.circle(12, 40, 5)
                    + Draw.circle(150, 122, 7) + Draw.circle(140, 18, 3) : ""
                fill: root.look.text
            }
            Text {
                anchors.centerIn: parent
                text: root.kanji
                color: root.look.surface
                font.family: root.look.serif
                font.pixelSize: 74
                font.weight: Font.Bold
            }
        }
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onEntered: root.entered()
        onPressed: root.press()
        onReleased: root.release()
        onCanceled: root.release()
        // sliding off the tile gives up, as letting go does
        onPositionChanged: if (pressed && !containsMouse) root.release()
    }
}
