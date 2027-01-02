import QtQuick

// The details of a style that has none of its own: every style but "ryoku", which
// takes them from RyokuLook.qml.
QtObject {
    readonly property bool ruled: false          // ticks under the header, lines beside the names of groups
    readonly property bool etched: true           // a trace there instead
    readonly property bool tiled: false          // each row of a list is a tile
    readonly property bool sheets: false         // what is not a list lies on a card
    readonly property color divider: "transparent"   // between the rows of a list
    readonly property color head: "transparent"
    readonly property string figures: ""         // the font of numbers; "" is the usual one
    readonly property real figureScale: 1
    readonly property string badge: ""           // before a drawer's title: section | disc | plain
    readonly property color badgeFill: "transparent"
    readonly property color badgeInk: "transparent"
    readonly property var ticks: ["radio_button_unchecked", "check_circle"]   // a task to do, and done
    readonly property color grid: "transparent"  // behind a graph
}
