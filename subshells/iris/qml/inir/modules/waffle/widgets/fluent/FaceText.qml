import QtQuick
import inir.modules.waffle.looks
WText {
    property bool figures: false
    elide: Text.ElideRight
    font.features: figures ? { "tnum": 1 } : ({})
}
