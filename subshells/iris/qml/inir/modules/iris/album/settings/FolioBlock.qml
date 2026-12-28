import QtQuick
import inir.modules.iris.style
import inir.modules.iris.prism.core
import inir.modules.iris.prism.controls

// One thing of a page set as its groups are (FolioGroup): a rule across, its name in the margin and what it holds beside
// it; a narrow page sets the name over it. For what is not a list of settings: a level, the charge, a person's day.
Item {
    id: root
    property string title: ""
    // A quiet line under the name.
    property string line: ""
    property bool first: false
    default property alias contents: body.data
    readonly property real margin: root.width >= PrismTheme.dp(680) ? PrismTheme.groupMargin : 0
    readonly property real lead: root.first ? 0 : PrismTheme.dp(37)
    implicitHeight: Math.max(words.y + words.implicitHeight, body.y + body.implicitHeight)

    Rectangle {
        visible: !root.first
        y: PrismTheme.dp(18)
        width: root.width
        height: 1
        color: IrisTone.line
    }
    Column {
        id: words
        y: root.lead
        width: root.margin > 0 ? root.margin - PrismTheme.dp(24) : root.width
        spacing: PrismTheme.dp(2)
        PrismText {
            width: parent.width
            text: root.title
            font.pixelSize: PrismTheme.headline
            font.weight: Font.Bold
            font.letterSpacing: -PrismTheme.headline * 0.012
            wrapMode: Text.WordWrap
        }
        PrismText {
            visible: text.length > 0
            width: parent.width
            text: root.line
            color: PrismTheme.ink2
            font.pixelSize: PrismTheme.small
            wrapMode: Text.WordWrap
            maximumLineCount: 3
        }
    }
    Column {
        id: body
        x: root.margin
        y: root.margin > 0 ? root.lead : words.y + words.implicitHeight + PrismTheme.dp(8)
        width: root.width - x
        spacing: PrismTheme.dp(10)
    }
}
