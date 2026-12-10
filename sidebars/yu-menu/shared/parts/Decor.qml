import QtQuick
import "../lib/decor.js" as Paths
import "../lib/draw.js" as Draw

// Oriental Brutalismo's decoration, behind a hover panel's content: the
// notification card's marks, dots and seal, composed differently on each panel.
// The pieces that must stay readable sit in a footer of `foot` pixels the card
// keeps free; the large faint ones lie behind the content.
Item {
    id: root
    objectName: "decor"

    property var look
    property string panel: ""
    // 0 just opened, 1 settled
    property real shown: 1
    // a tip or a menu wears only the marks
    property bool bare: false
    property date today: new Date()
    readonly property int foot: 34

    clip: true

    readonly property color grey: root.look.second
    readonly property color dotInk: root.look.alpha(root.grey, 0.55)
    readonly property color lineInk: root.look.alpha(root.grey, 0.32)
    // the pieces are cut in after the card
    readonly property bool landed: root.shown > 0.55
    function has(list) { return !root.bare && list.split(" ").indexOf(root.panel) >= 0; }
    readonly property real floor: root.height - 16

    component Column2: Column {
        id: column
        property string glyphs: ""
        property color ink
        property int size: 11
        property string family
        spacing: 3
        Repeater {
            model: column.glyphs.length
            delegate: Text {
                required property int index
                textFormat: Text.PlainText
                text: column.glyphs.charAt(index)
                color: column.ink
                font.family: column.family
                font.weight: Font.Bold
                font.pixelSize: column.size
            }
        }
    }
    // a hollow character
    component Outline: Text {
        property var look
        property color ink
        textFormat: Text.PlainText
        color: look.surface
        style: Text.Outline
        styleColor: ink
        font.family: look.serif
        font.weight: Font.Black
    }

    // ── large and faint, behind the content ─────────────────────────────
    // the red sun
    Rectangle {
        visible: root.has("sound phone")
        width: root.panel === "phone" ? 76 : 128
        height: width
        radius: width / 2
        x: root.width - width * (root.panel === "phone" ? 1.2 : 0.62)
        y: root.panel === "phone" ? 62 : 52
        color: root.look.alpha(root.look.accent, 0.3)
        scale: 0.7 + 0.3 * root.shown
    }
    Outline {
        visible: root.has("clock power workspace")
        look: root.look
        ink: root.look.alpha(root.grey, root.panel === "workspace" ? 0.3 : 0.38)
        text: root.panel === "clock" ? "暦" : root.panel === "power" ? "力" : "場"
        font.pixelSize: root.panel === "clock" ? 112 : 86
        x: root.width - width - 24
        // the calendar's room is above the forecast, the others at the top
        y: root.panel === "clock" ? root.height - height - 112 : 50
    }
    // the ghost character
    Text {
        visible: root.has("notifications")
        textFormat: Text.PlainText
        text: "報"
        x: root.width - width - 8
        y: root.height - height - 6
        color: root.look.alpha(root.grey, 0.08)
        font.family: root.look.serif
        font.weight: Font.Black
        font.pixelSize: 150
    }
    // record grooves leaving the side
    Item {
        visible: root.has("media bluetooth")
        x: root.width
        y: root.panel === "media" ? root.height * 0.52 : root.height - root.foot
        scale: 0.8 + 0.2 * root.shown
        Mark {
            d: root.panel === "media" ? Paths.rings(0, 0, [40, 58, 76, 94, 112, 130])
                : root.panel === "bluetooth" ? Paths.rings(0, 0, [28, 48, 68, 88]) : ""
            stroke: root.lineInk
            line: 1.3
        }
        Mark {
            d: Draw.circle(0, 0, root.panel === "media" ? 24 : 12)
            fill: root.look.alpha(root.look.accent, 0.75)
        }
    }
    // the inner frame
    Rectangle {
        visible: root.has("phone")
        x: 11; y: 50
        width: root.width - 22
        height: root.height - 50 - root.foot
        color: "transparent"
        border.width: 1
        border.color: root.lineInk
    }

    // ── the footer ──────────────────────────────────────────────────────
    Mark {
        visible: root.landed && d !== ""
        d: root.has("menu notifications window tray media") ? Paths.dots(30, root.floor - 5, root.width > 300 ? 16 : 9, 2, 9)
            : root.has("sound") ? Paths.dots(30, root.floor - 9, 22, 3, 9)
            : root.has("clock") ? Paths.dots(30, root.floor - 5, 12, 2, 9)
            : root.has("phone bluetooth") ? Paths.dots(30, root.floor - 5, 14, 2, 9)
            : ""
        fill: root.dotInk
    }
    Mark {
        visible: root.landed && d !== ""
        d: root.has("system workspace") ? Paths.ruler(28, root.height - 12, root.panel === "system" ? 28 : 20)
            : root.has("system launcher") ? "" : ""
        fill: root.look.alpha(root.grey, 0.7)
    }
    Mark {
        visible: root.landed && d !== ""
        d: root.has("system") ? Paths.barcode(root.width - 104, root.height - 30, 18)
            : root.has("launcher") ? Paths.barcode(30, root.height - 30, 18) : ""
        fill: root.look.alpha(root.grey, 0.7)
    }
    // waves along the foot of the network panel
    Repeater {
        model: root.has("network") ? 3 : 0
        delegate: Mark {
            required property int index
            y: root.height - 15 + index * 9
            d: Paths.waves(root.width, 0, 18, index % 2 === 0 ? 18 : 0)
            fill: root.look.surface
            stroke: root.lineInk
            line: 1.2
        }
    }
    // the warning band of the power panel
    Mark {
        visible: root.has("power") && root.landed
        y: root.height - 31
        x: 24
        d: root.has("power") ? Paths.stripes(root.width - 48, 16) : ""
        fill: root.look.alpha(root.look.accent, 0.75)
    }

    // ── seals and words ─────────────────────────────────────────────────
    Hanko {
        visible: root.has("menu launcher window tray") && root.landed
        look: root.look
        glyphs: root.panel === "menu" ? "間禅" : root.panel === "launcher" ? "起" : root.panel === "window" ? "窓" : "器"
        width: root.panel === "menu" ? 40 : 28
        x: root.width - width - 24
        y: root.height - height - 10
        rotation: -3
        scale: root.landed ? 1 : 1.3
    }
    Hanko {
        visible: root.has("media") && root.landed
        look: root.look
        glyphs: "楽"
        width: 30
        x: root.width - width - 22
        y: root.height - height - 10
        rotation: 5
    }
    // the month, on a red block
    Rectangle {
        visible: root.has("clock") && root.landed
        x: root.width - width - 24
        y: root.height - height - 8
        width: month.width + 18
        height: 22
        color: root.look.accent
        Text {
            id: month
            anchors.centerIn: parent
            textFormat: Text.PlainText
            text: root.has("clock") ? ["一", "二", "三", "四", "五", "六", "七", "八", "九", "十", "十一", "十二"][root.today.getMonth()] + "月" : ""
            color: root.look.accentInk
            font.family: root.look.serif
            font.weight: Font.Bold
            font.pixelSize: 13
        }
    }
    Row {
        visible: root.has("notifications") && root.landed
        x: root.width - width - 24
        y: root.height - height - 9
        spacing: 4
        Hanko { look: root.look; glyphs: "新"; width: 24; solid: true }
        Hanko { look: root.look; glyphs: "着"; width: 24 }
    }
    // the vertical word in the right margin
    Column2 {
        visible: root.has("sound phone bluetooth network")
        glyphs: root.panel === "sound" ? "音響装置" : root.panel === "phone" ? "携帯"
            : root.panel === "bluetooth" ? "無線" : root.panel === "network" ? "網" : ""
        ink: root.panel === "network" ? root.look.accentText : root.look.alpha(root.grey, 0.65)
        size: root.panel === "network" ? 14 : 10
        family: root.look.serif
        x: root.width - 16
        y: root.height - height - root.foot - 6
    }

    // ── the marks every card wears ──────────────────────────────────────
    // the notification card's registration marks: hairlines on whole pixels, so
    // they read as printer's marks and never as a cross
    Repeater {
        model: 4
        delegate: Item {
            required property int index
            readonly property int inset: root.bare ? 3 : 6
            readonly property int slide: Math.round(8 * (1 - root.shown))
            width: 7
            height: 7
            x: index % 2 === 0 ? inset - slide : root.width - width - inset + slide
            y: index < 2 ? inset - slide : root.height - height - inset + slide
            Rectangle { y: 3; width: 7; height: 1; color: root.look.alpha(root.grey, 0.45) }
            Rectangle { x: 3; width: 1; height: 7; color: root.look.alpha(root.grey, 0.45) }
        }
    }
}
