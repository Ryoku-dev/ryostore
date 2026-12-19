import QtQuick
import inir.modules.iris.prism.core

// Prism's text: its face, its ink and a size from the ladder.
Text {
    renderType: Text.NativeRendering
    property bool mono: false
    property bool figures: false
    property bool prose: false
    color: prose ? PrismTheme.ink2 : PrismTheme.ink
    font.family: mono ? PrismTheme.fontMono : figures ? PrismTheme.fontNumbers : PrismTheme.fontMain
    font.pixelSize: PrismTheme.body
    font.features: figures ? { "tnum": 1 } : {}
    elide: prose ? Text.ElideNone : Text.ElideRight
    maximumLineCount: prose ? undefined : 1
    wrapMode: prose ? Text.Wrap : Text.NoWrap
    lineHeight: prose ? 1.14 : 1
    verticalAlignment: Text.AlignVCenter
}
