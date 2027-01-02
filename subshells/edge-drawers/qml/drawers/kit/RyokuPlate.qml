import QtQuick
import Lithic

// A Plate in Ryoku's own style. It names the part, and the library gives the
// corner, the colour and the line which that part has in the style in force.
CutRect {
    id: shape

    required property Item plate
    readonly property bool chosen: shape.plate.chosen
    readonly property bool typing: shape.plate.part === "field" && shape.chosen
    // the corner, the fill and the line of each part; "" is none
    readonly property var names: ({
        panel: ["drawer", "", ""],
        menu: ["menu", "menu", "menuStroke"],
        field: ["field", "field", shape.chosen ? "fieldFocus" : "fieldStroke"],
        chip: shape.chosen ? ["chipOn", "chipOn", ""] : ["chip", "chip", "chipStroke"],
        button: ["button", "", ""],
        card: ["card", "", ""],
        tile: ["row", shape.chosen ? "rowOn" : "", ""],
        row: ["rowHover", shape.chosen ? "rowOn" : "", ""],
        tool: ["iconButton", shape.chosen ? "rowOn" : "", ""],
        day: ["iconButton", shape.plate.filled ? "switchOn" : shape.chosen ? "rowOn" : "", shape.plate.filled && shape.chosen ? "focus" : ""]
    })[shape.plate.part]
    readonly property bool onCard: shape.plate.part === "card" || shape.plate.part === "tile"
    readonly property color paint: Lithic.paint(shape.names[1])
    readonly property color base: shape.plate.main ? Lithic.sel
        : shape.plate.panel ? Theme.ryoku.cardTop
        : shape.onCard ? Qt.tint(Theme.ryoku.card, shape.paint) : shape.paint
    // Ryoku marks what is chosen: a cut corner in Lithic, a bar at the side in Fluent
    readonly property bool marked: shape.chosen && ["row", "tile"].indexOf(shape.plate.part) >= 0

    part: shape.names[0]
    fill: shape.plate.panel ? Lithic.alpha(shape.base, shape.plate.cover)
        : Lithic.stateFill(shape.base, shape.plate.ink, shape.plate.hovered, false, false)
    strokeColor: shape.plate.panel ? Theme.ryoku.edge
        : shape.marked && Theme.ryoku.ruled ? Lithic.alpha(Lithic.sel, 0.6)
        : shape.onCard ? Theme.ryoku.cardLine : Lithic.paint(shape.names[2])
    // a line that is not seen would still make the fill smaller
    strokeWidth: shape.strokeColor.a === 0 ? 0 : shape.typing ? Math.max(1, Lithic.style.size.textFieldStrokeFocus) : shape.plate.filled ? 2 : 1

    CutRect {
        visible: shape.plate.panel && Theme.ryoku.edgeInner.a > 0
        anchors.fill: parent
        anchors.margins: 1
        part: "drawer"
        fill: "transparent"
        strokeColor: Theme.ryoku.edgeInner
        strokeWidth: 1
    }
    Notch {
        visible: shape.marked && Theme.ryoku.ruled
        size: 8
        fill: Lithic.sel
        corner: "topLeft"
    }
    Rectangle {
        visible: shape.marked && Lithic.style.look.rows === "cards"
        anchors { left: parent.left; verticalCenter: parent.verticalCenter }
        width: 3; height: Math.min(16, parent.height - 6); radius: 1.5
        color: Lithic.sel
    }

    // Fluent marks the field in use with a line at its foot
    Rectangle {
        visible: shape.typing && height > 0
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: 1 }
        height: Lithic.style.size.textFieldLineFocus
        color: Lithic.paint("fieldLine")
    }
}
