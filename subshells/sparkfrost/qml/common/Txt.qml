import QtQuick

// Interface text. Plain text only, so notification bodies can't inject markup.
Text {
    property bool mono: false
    property int weight: Font.Normal

    color: Theme.text1
    font.family: mono ? Theme.mono : Theme.sans
    font.pixelSize: mono ? Theme.fsSmall : Theme.fsBody
    font.weight: weight
    font.features: ({
            "tnum": 1
        })
    textFormat: Text.PlainText
    verticalAlignment: Text.AlignVCenter
    elide: Text.ElideRight
    maximumLineCount: wrapMode === Text.NoWrap ? 1 : 64
}
