import QtQuick
import inir.services

Text {
    id: root

    property string kind: "body"
    property bool strong: root.kind === "subtitle" || root.kind === "title" || root.kind === "titleLarge" || root.kind === "display" || root.kind === "bodyStrong"
    property bool tabular: false

    color: Lattice.text
    linkColor: Lattice.accentText
    renderType: Text.NativeRendering
    verticalAlignment: Text.AlignVCenter
    elide: Text.ElideRight
    textFormat: Text.PlainText
    font.family: Lattice.font
    font.pixelSize: root.kind === "caption" ? Lattice.caption
        : root.kind === "bodyLarge" ? Lattice.bodyLarge
        : root.kind === "subtitle" ? Lattice.subtitle
        : root.kind === "title" ? Lattice.title
        : root.kind === "titleLarge" ? Lattice.titleLarge
        : root.kind === "display" ? Lattice.display
        : Lattice.body
    font.weight: root.strong ? Font.DemiBold : Font.Normal
    font.features: root.tabular ? ({ "tnum": 1 }) : ({})
}
