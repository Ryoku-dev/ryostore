pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.modules.waffle.looks

// Words set as NiHiL sets a surface's lead: Geist large, thin and tight. Poster leads with the caption, Quote centres the
// words under a quotation mark, Label hangs them on the accent's rule. Each text keeps the colour the person gave it.
WaffleWidgetFace {
    id: root

    readonly property string composition: String(root.widget.composition ?? "poster")
    readonly property bool quote: root.composition === "quote"
    readonly property bool label: root.composition === "label"
    readonly property bool accents: Boolean(root.widget.showAccent)
    readonly property string caption: String(root.widget._readConfigKey("caption") ?? "")
    readonly property string title: String(root.widget._readConfigKey("title") ?? "")
    readonly property string footer: String(root.widget._readConfigKey("footer") ?? "")
    readonly property color titleInk: root.widget.textInk("titleColor", root.foreground)
    readonly property color captionInk: root.widget.textInk("captionColor", root.accent)
    readonly property color footerInk: root.widget.textInk("footerColor", root.foregroundSecondary)
    readonly property int align: root.quote ? Text.AlignHCenter : Text.AlignLeft
    readonly property real indent: root.label && root.accents ? root.dp(16) : 0

    Rectangle {
        visible: root.label && root.accents
        width: root.dp(3)
        height: parent.height
        radius: width / 2
        color: root.accent
    }

    FaceText {
        id: mark
        visible: root.quote && root.accents
        anchors.horizontalCenter: parent.horizontalCenter
        y: lead.visible ? lead.height + root.dp(4) : 0
        text: "“"
        height: root.dp(root.small ? 22 : 30)
        verticalAlignment: Text.AlignTop
        font.family: Looks.font.family.ui
        font.pixelSize: root.dp(root.small ? 40 : root.large ? 64 : 48)
        font.weight: Font.Light
        color: root.accent
    }

    FaceText {
        id: lead
        visible: text.length > 0
        x: root.indent
        width: parent.width - x
        text: root.caption
        horizontalAlignment: root.align
        font.pixelSize: root.dp(11)
        font.weight: Font.DemiBold
        font.capitalization: Font.AllUppercase
        font.letterSpacing: root.dp(1.4)
        color: root.captionInk
    }

    FaceDisplay {
        id: words
        x: root.indent
        y: mark.visible ? mark.y + mark.height + root.dp(4) : lead.visible ? lead.height + root.dp(root.small ? 6 : 10) : 0
        width: parent.width - x
        height: Math.max(0, tail.y - y - root.dp(root.small ? 6 : 10))
        size: root.dp(root.small ? 26 : root.label ? 34 : root.large ? 56 : 40)
        text: root.title
        color: root.titleInk
        wrapMode: Text.WordWrap
        fontSizeMode: Text.Fit
        minimumPixelSize: root.dp(12)
        horizontalAlignment: root.align
        verticalAlignment: root.quote ? Text.AlignVCenter : Text.AlignBottom
        lineHeight: 1
    }

    Column {
        id: tail
        x: root.indent
        y: parent.height - height
        width: parent.width - x
        spacing: root.dp(8)

        Rectangle {
            visible: root.accents && !root.label
            x: root.quote ? Math.round((parent.width - width) / 2) : 0
            width: Math.min(root.dp(40), parent.width)
            height: Math.max(1, root.dp(2))
            radius: height / 2
            color: root.accent
        }
        FaceText {
            width: parent.width
            visible: text.length > 0
            text: root.quote && root.footer.length > 0 ? "— " + root.footer : root.footer
            horizontalAlignment: root.align
            font.pixelSize: root.dp(11)
            font.weight: Font.Medium
            font.capitalization: root.quote ? Font.MixedCase : Font.AllUppercase
            font.letterSpacing: root.quote ? 0 : root.dp(1.2)
            color: root.footerInk
        }
    }
}
