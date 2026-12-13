import QtQuick

QtObject {
    property bool night: false
    readonly property color paper: night ? "#201e1b" : "#e4d6b6"
    readonly property color pale: night ? "#2c2822" : "#f2e6cb"
    readonly property color shadow: night ? "#373027" : "#c5ad84"
    readonly property color ink: night ? "#eee0c4" : "#382c25"
    readonly property color muted: night ? "#beac8e" : "#766247"
    readonly property color rule: night ? "#89734f" : "#a88b60"
    readonly property color red: night ? "#bf8985" : "#763f43"
    readonly property color onAccent: night ? "#211a19" : "#fff0d5"
    readonly property color green: night ? "#a5b69a" : "#53654e"
    readonly property string serif: "Noto Serif"
}
