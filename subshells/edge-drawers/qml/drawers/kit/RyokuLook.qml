import QtQuick
import Lithic

// What Theme.qml takes from Ryoku's own library. Every value follows the desktop's
// style, colours, light or dark, and contrast at once: the shell reloads the library.
// The shades are those of Ryoku's quick settings: a dark panel with its cards on it.
QtObject {
    id: look
    readonly property bool material: Lithic.design === "material"
    readonly property color accent: Lithic.goldInk      // as ink; a filled shape is `sel`
    readonly property color accentInk: Lithic.onSel
    readonly property color danger: Lithic.jasper
    readonly property color bright: Lithic.fg
    readonly property color dim: Lithic.fg2
    readonly property color faint: Lithic.fg3
    readonly property color cardTop: look.material ? Lithic.stone1 : Lithic.paint("pane")
    readonly property color hair: Lithic.vein
    readonly property color sheen: Lithic.alpha(Lithic.fg, Lithic.style.alpha.hoverPlane)
    readonly property color tileBg: Lithic.paint("progressRest")
    readonly property string font: Lithic.font.sans
    readonly property string icons: Lithic.style.look.icons
    readonly property int strong: Lithic.typeStyle("title").weight
    readonly property color chipInk: Lithic.paint("chipInk")
    readonly property color chipOnInk: Lithic.paint("chipOnInk")

    // the line around the panel, and Fluent's second one inside it
    readonly property color edge: Lithic.design === "lithic" ? Lithic.vein
        : Lithic.design === "fluent" ? Lithic.paint("paneStroke")
        : Lithic.design === "adwaita" ? Lithic.alpha(Lithic.fg, Lithic.dark ? 0.12 : 0.16) : "transparent"
    readonly property color edgeInner: Lithic.design === "fluent" ? Lithic.alpha(Lithic.fg, Lithic.dark ? 0.06 : 0.05) : "transparent"
    readonly property color card: look.material ? Lithic.stone4 : Lithic.paint("card")
    readonly property color cardLine: Lithic.design === "lithic" ? Lithic.vein : Lithic.paint("cardStroke")

    // the same names as Trim.qml
    readonly property bool ruled: Lithic.style.look.engraved
    readonly property bool etched: false
    readonly property bool tiled: ["segmented", "cards"].indexOf(Lithic.style.look.rows) >= 0
    readonly property bool plated: true
    readonly property bool solidMenu: true
    readonly property bool sheets: true
    readonly property color divider: look.ruled ? Lithic.vein
        : Lithic.style.look.rows === "boxed" ? Lithic.alpha(Lithic.fg, Lithic.dark ? 0.08 : 0.1) : "transparent"
    readonly property color head: look.material ? Lithic.goldInk : Lithic.fg2
    readonly property string figures: look.ruled ? Lithic.font.mono : Lithic.font.sans
    readonly property real figureScale: look.ruled ? 0.88 : 1
    readonly property string badge: look.ruled ? "section" : look.material ? "disc" : "plain"
    readonly property color badgeFill: Lithic.container
    readonly property color badgeInk: look.material ? Lithic.containerInk : Lithic.goldInk
    readonly property var ticks: ["check_box_outline_blank", "check_box"]
    readonly property color grid: Lithic.vein
}
