import QtQuick
import inir.modules.iris.style
import inir.modules.iris.prism.core

// A group of the page, as a magazine sets one: a rule across, its name in the margin and its rows beside it. A narrow page
// sets the name over them.
Item {
    id: root
    property var entry: ({ title: "", rows: [] })
    property string flashPath: ""
    property bool first: false
    // A group that is only its switch, after another: one more line of the same list.
    readonly property bool alone: root.headed && head.alone
    property bool follows: false
    readonly property string title: String(root.entry?.title ?? "")
    readonly property var titles: Array.from(root.entry?.titles ?? [root.title])
    readonly property bool headed: root.title.length > 0
    readonly property var bodyRows: root.headed ? head.bodyRows : Array.from(root.entry?.rows ?? [])

    property real glow: 0
    function flash(): void { glowing.restart() }
    SequentialAnimation {
        id: glowing
        NumberAnimation { target: root; property: "glow"; to: 1; duration: PrismTheme.ms(260); easing.type: Easing.OutCubic }
        PauseAnimation { duration: 900 }
        NumberAnimation { target: root; property: "glow"; to: 0; duration: PrismTheme.ms(900); easing.type: Easing.InOutQuad }
    }

    readonly property real margin: root.headed && root.width >= PrismTheme.dp(680) ? PrismTheme.groupMargin : 0
    readonly property bool close: root.follows && root.alone
    readonly property real lead: root.first ? 0 : PrismTheme.dp(root.close ? 1 : root.margin > 0 ? 27 : 32)
    readonly property bool lined: root.bodyRows.length > 0
    implicitHeight: Math.max(root.headed ? head.y + head.implicitHeight : 0, root.lined ? rows.y + rows.implicitHeight : 0)

    Rectangle {
        visible: !root.first
        y: root.close ? 0 : PrismTheme.dp(root.margin > 0 ? 18 : 16)
        width: root.width
        height: 1
        color: IrisTone.line
    }
    FolioGroupHead {
        id: head
        visible: root.headed
        y: root.lead
        width: root.width
        margin: root.margin
        glow: root.glow
        entry: root.entry
    }
    FolioSection {
        id: rows
        compact: rows.width < PrismTheme.dp(520)
        x: root.margin
        y: root.headed ? head.y + head.taken + (root.margin > 0 ? 0 : PrismTheme.dp(4)) : root.lead
        width: root.width - x
        title: root.title
        rows: root.bodyRows
        headlessKey: root.headed ? head.headlessKey : ""
        editable: !root.headed || head.on
        flashPath: root.flashPath
    }
}
