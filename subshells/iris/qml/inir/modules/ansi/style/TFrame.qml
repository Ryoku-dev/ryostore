import QtQuick
import QtQuick.Window
import Quickshell
import Quickshell.Wayland
import inir.modules.common.functions

// A pane: its drawn line on the grid, its title in the line, and what it holds inside. `kind` wears a line of its own
// (a sample in Settings); `ground` stands it on the desktop. It dresses as the surface it is on, which its window says.
Item {
    id: root

    property string title: ""
    property string status: ""      // at the other end of the top line
    property string footer: ""      // in the bottom line
    property string footerRight: ""
    property bool pressable: false  // the keys in the bottom line can be pressed
    signal hinted(string words, string sign)
    property bool focused: false
    property bool ground: false
    property string part: Tui.surfaces[String(root.QsWindow.window?.WlrLayershell?.namespace ?? "").replace("quickshell:", "")] ?? ""
    readonly property var wear: Tui.dress(root.part)
    property color groundColor: root.wear.ground
    property color tone: root.focused ? root.wear.accent : root.wear.line
    property color titleTone: root.focused ? root.wear.accent : root.wear.title
    property string kind: root.wear.frame
    property string titleKind: Tui.title
    property string titleSide: Tui.titleAlign
    property bool raw: false        // the title is not the shell's own words
    property real level: -1
    property color levelTone: Tui.accent
    // Cells between the line and what is inside.
    property int padX: 1
    property int padY: 0
    default property alias content: body.data
    readonly property alias body: body
    readonly property bool bare: root.kind === "none"
    readonly property int insetX: (root.bare ? 1 : 1 + root.padX) * Tui.cw
    readonly property int insetY: (1 + root.padY) * Tui.ch
    // A room that is not a whole number of rows shares what is left above and below.
    readonly property int slack: Math.floor((root.height - root.insetY * 2 - body.height) / 2)
    readonly property int cols: Tui.cols(body.width)
    readonly property int rows: Tui.rows(body.height)

    readonly property real dpr: root.Screen.devicePixelRatio > 0 ? root.Screen.devicePixelRatio : 1

    function openingOf(item: Item, shown: bool): vector2d {
        if (!shown || root.bare) return Qt.vector2d(-1, -1)
        const air = root.titleKind === "line" || root.titleKind === "plain" ? Tui.cw * 0.5 : root.titleKind === "tab" ? Tui.cw * 0.5 : 0
        return Qt.vector2d((item.x - air) * root.dpr, (item.x + item.width + air) * root.dpr)
    }
    // A title in reverse is written in the ground's colour, or in its own when that reads better.
    readonly property color titleInk: {
        const under = Qt.alpha(root.groundColor, 1)
        return ColorUtils.contrastRatio(under, root.tone) >= ColorUtils.contrastRatio(root.titleTone, root.tone) ? under : root.titleTone
    }
    readonly property vector2d titleGap: root.openingOf(head, head.visible)
    readonly property vector2d statusGap: root.openingOf(tail, tail.visible)
    readonly property vector2d footGap: root.openingOf(foot, foot.visible)
    readonly property vector2d footRightGap: root.openingOf(footEnd, footEnd.visible)

    TBox {
        anchors.fill: parent
        visible: !root.bare || root.ground
        frame: root.kind
        tone: root.tone
        paint: root.ground ? root.groundColor : "transparent"
        openTop: Qt.vector4d(root.titleGap.x, root.titleGap.y, root.statusGap.x, root.statusGap.y)
        openBottom: Qt.vector4d(root.footGap.x, root.footGap.y, root.footRightGap.x, root.footRightGap.y)
        fill: root.level
        fillTone: root.levelTone
        uprights: root.titleKind === "tab"
    }

    component Tag: Item {
        id: tag
        property string words: ""
        property color ink: root.titleTone
        property bool strong: false
        property real most: 0
        readonly property bool filled: root.titleKind === "inverse" && tag.strong
        readonly property string dressed: root.titleKind === "bracket" ? "[ " + tag.words + " ]" : tag.filled || root.titleKind === "inverse" ? " " + tag.words + " " : tag.words
        // Rather nothing than a few letters of it.
        visible: tag.words.length > 0 && tag.most > Tui.cw * 2 && (tag.strong || tag.most >= Math.min(20, tag.words.length) * Tui.cw)
        width: Math.min(tag.most, Math.ceil(Tui.cols(face.implicitWidth + Tui.cw * 0.6) * Tui.cw))
        height: Tui.ch
        Rectangle {
            anchors.fill: parent
            visible: tag.filled
            color: root.tone
        }
        TText {
            id: face
            width: parent.width
            say: tag.dressed
            color: tag.filled ? root.titleInk : tag.ink
            font.bold: tag.strong
        }
        property bool keys: false
        THints {
            anchors.fill: parent
            visible: tag.keys && tag.visible
            words: tag.words
            lead: root.titleKind === "bracket" ? 2 : root.titleKind === "inverse" ? 1 : 0
            onHinted: (words, sign) => root.hinted(words, sign)
        }
    }
    // Hints that do not fit leave out whole keys, never half of one.
    function whole(words: string, most: real): string {
        const room = most - (root.titleKind === "bracket" ? 4 : root.titleKind === "inverse" ? 2 : 0) * Tui.cw
        let said = words
        while (said.length * Tui.cw > room && said.lastIndexOf("  ") > 0) said = said.slice(0, said.lastIndexOf("  ")).replace(/\s+$/, "")
        return said
    }
    // "plain" starts at the line itself; the others stand a little way in.
    readonly property int edge: root.titleKind !== "plain" ? Tui.cw * 2 : root.bare ? Tui.cw : Math.floor(Tui.cw / 2)
    Tag {
        id: tail
        words: root.status
        ink: Tui.dim
        most: Math.max(0, root.titleSide === "center" ? (root.width - head.width) / 2 - root.edge - Tui.cw : root.width - root.edge * 2 - (head.words.length + 3) * Tui.cw)
        x: Math.round(root.titleKind.length && root.titleSide === "right" ? root.edge : root.width - root.edge - width)
    }
    Tag {
        id: head
        words: root.raw ? root.title : Tui.say(root.title)
        strong: true
        most: Math.max(0, root.width - root.edge * 2)
        x: {
            const free = root.width - width
            const at = root.titleSide === "center" ? free / 2 : root.titleSide === "right" ? free - root.edge : root.edge
            return root.titleSide === "center" ? Tui.snapW(at) : Math.round(at)
        }
    }
    Tag {
        id: foot
        keys: root.pressable
        words: root.whole(root.footer, foot.most)
        ink: Tui.dim
        most: Math.max(0, root.width - root.edge * 2 - (footEnd.words.length > 0 ? (footEnd.words.length + 3) * Tui.cw : 0))
        x: root.edge
        y: root.height - Tui.ch
    }
    Tag {
        id: footEnd
        keys: root.pressable
        words: root.whole(root.footerRight, footEnd.most)
        ink: Tui.dim
        most: Math.max(0, root.width - root.edge * 2)
        x: Math.round(root.width - root.edge - width)
        y: root.height - Tui.ch
    }

    Item {
        id: body
        x: root.insetX
        y: root.insetY + root.slack
        width: Tui.snapW(root.width - root.insetX * 2)
        height: Tui.snapH(root.height - root.insetY * 2)
    }
}
