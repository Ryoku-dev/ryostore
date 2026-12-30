import QtQuick

// A solid glyph from the symbol font every Ryoku has.
Text {
    property string name: ""
    property real size: 20
    text: name
    color: Look.paper
    font.family: "Material Symbols Rounded"
    font.pixelSize: Look.px(size)
    font.variableAxes: ({ "FILL": 1, "wght": 700, "opsz": 24 })
    renderType: Text.CurveRendering
    horizontalAlignment: Text.AlignHCenter
    verticalAlignment: Text.AlignVCenter
    Accessible.ignored: true
}
