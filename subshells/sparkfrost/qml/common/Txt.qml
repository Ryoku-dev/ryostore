import QtQuick

// Interface text. Plain text only, so notification bodies can't inject markup.
Text {
    // Figures that must not shift as they change.
    property bool mono: false
    property int weight: Font.Normal

    color: Theme.text1
    font.family: mono && !Theme.evenFigures ? Theme.mono : Theme.sans
    font.pixelSize: mono ? Theme.fsSmall : Theme.fsBody
    font.weight: weight
    font.features: ({
            "tnum": 1
        })
    // Letters smoothed in grey. Qt smooths them in red and blue for the screen's
    // stripes, which on a moving ground shows as coloured edges; styled text it
    // does not, and a clear shade changes nothing else.
    style: Text.Raised
    styleColor: "transparent"
    textFormat: Text.PlainText
    verticalAlignment: Text.AlignVCenter
    elide: Text.ElideRight
    maximumLineCount: wrapMode === Text.NoWrap ? 1 : 64
}
