import QtQuick
import inir.modules.iris.style
import inir.modules.iris.components

// Album's words. Four sizes and two weights say everything: a page's title, a row's name, what goes under it, and what
// stands small at the side.
IrisText {
    id: root
    property string voice: "name" // page | shelf | name | detail | small
    property int level: root.voice === "detail" ? 2 : root.voice === "small" ? 3 : 1
    readonly property bool heading: root.voice === "page" || root.voice === "shelf"
    color: root.level === 1 ? IrisStyle.text : root.level === 2 ? IrisStyle.textSecondary : IrisStyle.textTertiary
    font.family: root.heading ? IrisStyle.fontTitle : IrisStyle.fontRead
    font.pixelSize: ({ page: IrisStyle.typeTitleL, shelf: IrisStyle.typeTitle, name: IrisStyle.typeBody, detail: IrisStyle.typeMeta, small: IrisStyle.typeFootnote })[root.voice]
    font.weight: IrisStyle.weight(root.heading ? Font.Bold : root.voice === "name" ? Font.DemiBold : Font.Medium)
    elide: Text.ElideRight
}
