import QtQuick

// Material Symbols Rounded ligature, as the shell's own icon draws it, for the
// notification card preview. Shipped by ttf-material-symbols-variable.
Text {
    property real fill: 0

    font.family: "Material Symbols Rounded"
    font.weight: 500
    font.variableAxes: ({ "FILL": fill, "opsz": 20 })
    color: "#80808080"
    verticalAlignment: Text.AlignVCenter
    horizontalAlignment: Text.AlignHCenter
}
