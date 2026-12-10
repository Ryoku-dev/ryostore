import QtQuick
import "../lib/decor.js" as Paths

// Galdr's decoration, behind a hover panel's content: the notification card's
// ruler and runes, with ice and stone, composed differently on each panel. The
// frame draws the corner brackets. What must stay readable sits in the footer of
// `foot` pixels; the large faint pieces lie behind the content.
Item {
    id: root
    objectName: "decor"

    property var look
    property string panel: ""
    property real shown: 1
    property bool bare: false

    clip: true

    readonly property color ice: root.look.accent
    readonly property color stoneInk: root.look.second
    readonly property bool landed: root.shown > 0.55
    function has(list) { return !root.bare && list.split(" ").indexOf(root.panel) >= 0; }
    function of(map) { return root.bare ? "" : map[root.panel] || ""; }
    readonly property real floor: root.height - 17
    readonly property real wide: root.width

    // ── large and faint, behind the content ─────────────────────────────
    // the ring of runes
    Item {
        visible: root.has("sound phone bluetooth")
        readonly property real r: root.panel === "phone" ? 62 : root.panel === "sound" ? 108 : 84
        x: root.panel === "phone" ? root.width - 84 : root.width + 4
        y: root.panel === "bluetooth" ? root.height - 64 : root.panel === "phone" ? 112 : 160
        rotation: -40 * (1 - root.shown)
        opacity: 0.4
        Repeater {
            model: parent.visible ? 2 : 0
            delegate: Rectangle {
                required property int index
                readonly property real r: parent.r - index * 24
                x: -r; y: -r
                width: 2 * r; height: 2 * r; radius: r
                color: "transparent"
                border.width: 1
                border.color: root.look.alpha(root.ice, index === 0 ? 0.9 : 0.55)
            }
        }
        Repeater {
            model: parent.visible ? 24 : 0
            delegate: Item {
                required property int index
                rotation: index * 15
                Text {
                    x: -width / 2
                    y: -parent.parent.r + 5
                    textFormat: Text.PlainText
                    text: "ᚠᚢᚦᚨᚱᚲᚷᚹᚺᚾᛁᛃᛇᛈᛉᛊᛏᛒᛖᛗᛚᛜᛞᛟ".charAt(index)
                    color: root.ice
                    font.family: root.look.runes
                    font.pixelSize: 11
                }
            }
        }
    }
    // the faded rune
    Text {
        visible: root.has("clock notifications workspace")
        textFormat: Text.PlainText
        text: root.of({ clock: "ᛃ", notifications: "ᚨ", workspace: "ᛟ" })
        color: root.look.alpha(root.ice, 0.11)
        font.family: root.look.runes
        font.pixelSize: root.panel === "workspace" ? 120 : 170
        x: root.width - width - 20
        y: root.panel === "workspace" ? 46 : root.height - height - (root.panel === "clock" ? 96 : 30)
    }
    // the crystal
    Item {
        visible: root.has("media")
        opacity: 0.75 * root.shown
        Repeater {
            model: root.has("media") ? 6 : 0
            delegate: Mark {
                required property int index
                d: Paths.facet(index, root.width - 30, root.height * 0.46, 112)
                fill: root.look.alpha(root.ice, [0.2, 0.12, 0.05, 0.03, 0.08, 0.15][index])
                stroke: root.look.alpha(root.ice, 0.5)
                line: 1
            }
        }
    }
    // the engraved stone
    Item {
        visible: root.has("power")
        Mark {
            d: root.has("power") ? Paths.stone(root.width - 96, 56, 62, 76) : ""
            fill: root.look.alpha(root.stoneInk, 0.07)
            stroke: root.look.alpha(root.stoneInk, 0.55)
            line: 1.2
        }
        Mark {
            d: root.has("power") ? Paths.cleft(root.width - 96, 56, 62, 76) : ""
            stroke: root.look.alpha(root.stoneInk, 0.35)
            line: 0.8
        }
        Text {
            x: root.width - 96 + 38 - width / 2
            y: 56 + 52 - height / 2
            textFormat: Text.PlainText
            text: "ᚦ"
            color: root.look.alpha(root.ice, 0.75)
            font.family: root.look.runes
            font.pixelSize: 30
        }
    }
    // the bone plate down the right edge
    Rectangle {
        visible: root.has("phone")
        x: root.width - 15; y: 62
        width: 15
        height: Math.max(0, root.height - 62 - 40)
        color: root.look.alpha(root.look.text, 0.92)
        Column {
            anchors.centerIn: parent
            spacing: 14
            Repeater {
                model: 5
                delegate: Text {
                    required property int index
                    textFormat: Text.PlainText
                    text: "ᛖᚺᚹᚨᛉ".charAt(index)
                    color: root.look.surface
                    font.family: root.look.runes
                    font.pixelSize: 11
                }
            }
        }
    }
    // the gauge on the right edge
    Item {
        visible: root.has("system")
        Mark {
            d: root.has("system") ? Paths.gauge(root.width - 15, root.height - 44, 190, 5, 10) : ""
            fill: root.look.alpha(root.stoneInk, 0.4)
        }
        Mark {
            d: root.has("system") ? Paths.gauge(root.width - 15, root.height - 44, 190, 0, 4) : ""
            fill: root.look.alpha(root.ice, 0.85)
        }
    }

    // ── the edges and the footer ────────────────────────────────────────
    Mark {
        visible: root.landed && d !== ""
        d: root.has("menu clock phone") ? Paths.hanging(root.width - (root.panel === "menu" ? 210 : 220), 0, 26) : ""
        fill: root.look.alpha(root.ice, 0.65)
    }
    Mark {
        visible: root.landed && d !== ""
        d: root.has("sound notifications") ? Paths.hanging(28, root.height - 20, 30)
            : root.has("power") ? Paths.hanging(28, root.height - 28, Math.floor((root.width - 56) / 6))
            : root.has("workspace") ? Paths.hanging(28, root.height - 20, 24) : ""
        fill: root.look.alpha(root.ice, 0.6)
    }
    Mark {
        visible: root.landed && d !== ""
        d: root.has("media window tray bluetooth") ? Paths.lattice(36, root.floor - 6, root.width > 300 ? 16 : 10, 2, 11)
            : root.has("clock") ? Paths.lattice(120, root.floor - 6, 11, 2, 11) : ""
        fill: root.look.alpha(root.stoneInk, 0.6)
    }
    // circuit traces with square nodes
    readonly property var runs: root.has("network") ? [
            [[26, root.height - 24], [60, 0], [14, 14], [60, 0], [14, -14], [80, 0]],
            [[64, root.height - 8], [46, 0], [10, -10], [30, 0]],
            [[root.width - 11, 66], [0, 60], [-5, 5], [0, 70], [5, 5], [0, 40]]]
        : root.has("system launcher") ? [
            [[28, root.height - 22], [60, 0], [12, 12], [70, 0]],
            [[root.width - 150, root.height - 12], [44, 0], [10, -10], [60, 0]]] : []
    Mark {
        visible: root.landed && root.runs.length > 0
        d: Paths.traces(root.runs)
        stroke: root.look.alpha(root.ice, 0.6)
        line: 1.1
    }
    Mark {
        visible: root.landed && root.runs.length > 0
        d: Paths.nodes(root.runs)
        fill: root.look.surface
        stroke: root.look.alpha(root.ice, 0.85)
        line: 1
    }
    // the rune tags
    Text {
        visible: root.landed && text !== ""
        textFormat: Text.PlainText
        text: root.of({ menu: "ᚷᚨᛚᛞᚱ", clock: "ᛃᛖᚱᚨ", media: "ᛚᛟᚦ", network: "ᚱ", power: "ᚦᚢᚱᛁᛊᚨᛉ" })
        color: root.look.alpha(root.ice, 0.75)
        font.family: root.look.runes
        font.pixelSize: root.panel === "network" ? 17 : 10
        font.letterSpacing: 3
        x: root.panel === "menu" || root.panel === "clock" ? 32
            : root.panel === "power" ? (root.width - width) / 2 : root.width - width - 32
        y: root.height - height - (root.panel === "power" ? 3 : 9)
    }
    // the seals
    Rhomb {
        visible: root.has("menu launcher window tray") && root.landed
        look: root.look
        rune: root.of({ menu: "ᚷ", launcher: "ᚲ", window: "ᚹ", tray: "ᛏ" })
        width: root.panel === "menu" ? 40 : 28
        x: root.width - width - 24
        y: root.height - height - 8
        scale: root.landed ? 1 : 1.3
    }
    Row {
        visible: root.has("notifications") && root.landed
        x: root.width - width - 24
        y: root.height - height - 6
        spacing: 3
        Repeater {
            model: root.has("notifications") ? 3 : 0
            delegate: Rhomb {
                required property int index
                look: root.look
                rune: "ᚨᚾᛊ".charAt(index)
                solid: index === 0
                width: 26
            }
        }
    }
}
