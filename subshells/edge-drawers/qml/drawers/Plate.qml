pragma ComponentBehavior: Bound
import QtQuick
import "kit"

// The shape behind a part of a drawer, in the style in force. Cyber's panel
// draws up to 6 px outside itself.
Item {
    id: plate

    required property string style
    required property string part    // panel | card | menu | field | chip | button | tool | tile | row | day
    property bool filled: false      // today
    property bool chosen: false      // selected, or has the keyboard
    property bool hovered: false
    property real cover: 1           // how solid a panel is
    // a chosen row whose controls keep their colours: only this much of it is solid,
    // and down to `head`; 0 is all
    property real split: 0
    property real head: 0

    readonly property bool panel: plate.part === "panel"
    readonly property bool well: plate.part === "field" || plate.part === "menu"
    // these have an edge at rest; rows and days show nothing until used
    readonly property bool boxed: plate.panel || plate.well || plate.part === "chip" || plate.main || plate.part === "card" || plate.part === "tile"
    // the one thing to click: as strong as the style can make it
    readonly property bool main: plate.part === "button"
    // in the Original style what is chosen is solid, and what is on it is dark
    readonly property bool lit: plate.chosen && plate.style !== "ryoku" && ["row", "tile", "chip"].indexOf(plate.part) >= 0
    readonly property bool solid: plate.filled || plate.main || plate.lit
    function on(c) { return plate.lit ? Theme.accentInk : c; }
    function softOn(c) { return plate.lit ? plate.tint(Theme.accentInk, 0.85) : c; }
    readonly property color base: plate.panel ? plate.tint(Theme.cardTop, plate.cover)
        : plate.lit && plate.split > 0 ? plate.tint(Theme.accent, 0.1)
        : plate.solid ? (plate.main && plate.hovered ? Qt.lighter(Theme.accent, 1.12) : Theme.accent)
        : plate.part === "chip" && plate.chosen ? plate.tint(Theme.accent, 0.22)
        : plate.well || (plate.part === "chip" && !plate.hovered) ? Theme.tileBg
        : plate.hovered && plate.part === "row" && plate.style !== "ryoku" ? plate.tint(Theme.accent, 0.12)
        : plate.chosen || plate.hovered ? Theme.sheen : "transparent"
    // for what is written on a chip, a button or a day
    readonly property color ink: plate.solid ? Theme.accentInk
        : plate.part !== "chip" ? Theme.bright
        : Theme.follows ? (plate.chosen ? Theme.ryoku.chipOnInk : Theme.ryoku.chipInk)
        : plate.chosen ? Theme.bright : Theme.dim
    // most days and rows have nothing behind them
    readonly property bool drawn: plate.boxed || plate.solid || plate.chosen || plate.hovered
    function tint(c, a) { return Qt.rgba(c.r, c.g, c.b, a); }

    Loader {
        anchors.fill: parent
        active: plate.drawn && plate.style !== "ryoku"
        sourceComponent: cyber
    }
    // by file name: it needs Ryoku's library
    Loader {
        id: own
        anchors.fill: parent
        readonly property bool on: plate.drawn && plate.style === "ryoku"
        function show() { if (own.on) own.setSource("kit/RyokuPlate.qml", { plate: plate }); else own.source = ""; }
        onOnChanged: own.show()
        Component.onCompleted: own.show()
    }

    Component { id: cyber; CyberPlate { plate: plate.me } }
    readonly property Item me: plate     // where a part's own `plate` hides the name
}
