import QtQuick

// Fine dots or a diagonal hatch, drawn so weak that it is felt rather than read.
Image {
    property string kind: "dots"
    property real strength: Look.dark ? 0.06 : 0.09
    source: Qt.resolvedUrl("art/" + kind + (Look.dark ? "-light" : "-dark") + ".png")
    fillMode: Image.Tile
    opacity: strength
    smooth: false
    horizontalAlignment: Image.AlignLeft
    verticalAlignment: Image.AlignTop
}
