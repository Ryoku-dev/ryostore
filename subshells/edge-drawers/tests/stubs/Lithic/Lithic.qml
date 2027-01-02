pragma Singleton
import QtQuick
// Ryoku's drawing library, as far as service/kit asks. A part it does not have is an
// error here, where the real one would draw nothing.
QtObject {
    readonly property color gold: "#c08040"
    readonly property color goldInk: "#c08040"
    readonly property color sel: "#d09050"
    property color onSel
    readonly property color jasper: "#c04030"
    Component.onCompleted: onSel = "#101010"
    readonly property color scrim: "#9e000000"
    readonly property color fg: "#eeeeee"
    readonly property color fg2: "#aaaaaa"
    readonly property color fg3: "#777777"
    readonly property color vein: "#333333"
    readonly property var font: ({ sans: "Space Grotesk", mono: "Space Mono" })
    property string design: "lithic"        // the desktop's; a test may change it
    readonly property bool dark: true
    readonly property var cut: ({ mid: 7 })
    readonly property color stone1: "#1a120b"
    readonly property color stone4: "#2a221b"
    readonly property color field: "#3e352d"
    readonly property color container: "#59391b"
    readonly property color containerInk: "#fdd7ba"
    readonly property color amber: "#d8ad52"
    readonly property var rows: ({ lithic: "ruled", material: "segmented", adwaita: "boxed", fluent: "cards" })
    readonly property var style: ({ look: { icons: "Material Symbols Sharp", engraved: design === "lithic", rows: rows[design] }, alpha: { hoverPlane: 0.06 }, size: { textFieldStrokeFocus: 2, textFieldLineFocus: 2 } })
    readonly property var paints: ["pane", "paneStroke", "card", "cardStroke", "menu", "menuStroke", "field", "fieldFocus", "fieldStroke", "fieldLine",
        "chip", "chipOn", "chipStroke", "chipInk", "chipOnInk", "rowOn", "switchOn", "focus", "progressRest"]
    readonly property var corners: ["drawer", "card", "row", "menu", "field", "chip", "chipOn", "rowHover", "iconButton", "button"]
    function paint(name) {
        if (name === "") return Qt.rgba(0, 0, 0, 0);
        if (paints.indexOf(name) < 0) throw new Error("no paint " + name);
        return Qt.color(name === "pane" ? "#231b14" : name === "card" ? "#30271f" : "#445566");
    }
    function alpha(c, a) { const k = Qt.color(c); return Qt.rgba(k.r, k.g, k.b, k.a * a); }
    function stateFill(base, ink, hovered) { return hovered ? alpha(ink, 0.1) : base; }
    function typeStyle() { return { weight: 500 }; }
}
