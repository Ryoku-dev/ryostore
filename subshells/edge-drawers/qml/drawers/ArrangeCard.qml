pragma ComponentBehavior: Bound
import QtQuick
import "kit"
import "layout.js" as Layout
import "drag.js" as Drag
import "look.js" as Look

// The card in the middle of the Arrange view: what can be done, the drawers that are
// off (ArrangeBlock.qml draws them over it), and the rest under More.
Rectangle {
    id: card
    objectName: "card"
    required property var view
    required property bool waiting       // for the second press that turns one off
    // More opens downward, so what is above it stays under the pointer
    readonly property real least: 202
    // room for every drawer to be off
    width: Math.max(520, 40 + card.view.svc.drawers.length * (Drag.CHIP.w + 12) - 12)
    height: card.least + (card.view.more ? extra.implicitHeight + 20 : 0)
    color: "transparent"
    Plate { anchors.fill: parent; style: card.view.style; part: "panel" }
    readonly property bool wanted: card.view.drag !== null && card.view.drag.target === ""
    Rectangle {
        visible: card.wanted
        anchors.fill: parent
        radius: Look.of(card.view.style).radius
        color: "transparent"
        border.width: 2
        border.color: Theme.accent
    }
    Label { x: 20; y: 20; text: "Arrange drawers"; font.pixelSize: 16; font.weight: Font.Bold }
    Row {
        anchors { top: parent.top; right: parent.right; margins: 16 }
        spacing: 8
        Choice { objectName: "more"; width: 64; height: 30; text: card.view.more ? "Less" : "More"; onClicked: card.view.more = !card.view.more }
        Choice { objectName: "done"; width: 84; height: 30; part: "button"; text: "Done"; onClicked: card.view.svc.endArrange() }
    }
    component Hint: Row {
        id: hint
        required property var modelData     // [what you do, what it does]
        Label { width: 110; text: hint.modelData[0] }
        Label { width: 150; color: Theme.dim; text: hint.modelData[1] }
    }
    Column {
        x: 20; y: 56
        spacing: 6
        Repeater {
            model: [["Drag a drawer", "move it, on its edge or to another"], ["Drag its ends", "make it longer or shorter"],
                ["Drop it here", "turn it off" + (card.view.offIds.length > 0 ? "; drag it back out to turn it on" : "")]]
            delegate: Hint {}
        }
    }
    Label {
        objectName: "sure"
        x: 20; y: 124
        width: card.width - 40
        elide: Text.ElideRight
        color: card.waiting ? Theme.danger : Theme.dim
        text: card.waiting ? "Press d again to turn off " + card.view.svc.drawer(card.view.selected.id).label
            : [card.view.selected.edge === "" ? "Shift + arrow puts " + card.view.svc.drawer(card.view.selected.id).label + " on that edge" : "",
                card.view.canUndo ? "u to undo" : "", "? for the keys"].filter(t => t).join("  \u00b7  ")
    }
    Label { x: 20; y: card.least - 42; visible: card.view.offIds.length === 0; color: Theme.dim; text: "No drawers are off." }

    Column {
        id: extra
        visible: card.view.more
        x: 20; y: card.least
        width: card.width - 40
        spacing: 10
        Rectangle { width: parent.width; height: 1; color: Theme.hair }
        // the anchor of the selected edge
        Row {
            spacing: 6
            height: 26
            Label {
                anchors.verticalCenter: parent.verticalCenter
                rightPadding: 6
                text: card.view.selected.edge === "" ? "Anchor: click a drawer on an edge to choose which way it grows."
                    : "Anchor: drawers on the " + card.view.selected.edge + " edge grow"
            }
            Repeater {
                model: Layout.ANCHORS
                delegate: Choice {
                    required property string modelData
                    objectName: "anchor-" + modelData
                    visible: card.view.selected.edge !== ""
                    text: card.growsTo(card.view.selected.edge, modelData)
                    chosen: visible && card.view.layout[card.view.selected.edge].anchor === modelData
                    onClicked: card.view.anchor(card.view.selected.edge, modelData)
                }
            }
        }
        Label { color: Theme.dim; text: "For example, when the tray gets a new icon." }
        Rectangle { width: parent.width; height: 1; color: Theme.hair }
        Grid {
            columns: 2
            columnSpacing: 24
            rowSpacing: 6
            Repeater {
                model: [["h j k l, arrows", "select that way"], ["Shift + those", "carry: to an edge, or off"], ["Ctrl + those", "nudge along the edge"],
                    ["+  \u2212", "longer, shorter"], ["d d, x", "turn it off"], ["u", "undo"], ["m, Enter", "the drawer's menu"], ["M", "the edge's menu"],
                    ["a", "change the anchor"], [",", "all settings"], ["?", "these keys"], ["Esc, q", "save and leave"]]
                delegate: Hint {}
            }
        }
    }

    component Label: Text {
        color: Theme.bright
        font.family: Theme.font
        font.pixelSize: 12
    }
    // a word to click, on the card
    component Choice: Item {
        id: choice
        property alias text: word.text
        property alias part: face.part
        property alias chosen: face.chosen
        signal clicked()
        width: word.implicitWidth + 24
        height: 26
        Plate { id: face; anchors.fill: parent; style: card.view.style; part: "chip"; hovered: area.containsMouse }
        PlainLabel { id: word; anchors.centerIn: parent; fs: 12; color: face.ink }
        MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: choice.clicked() }
    }
    // which way drawers grow with that anchor: away from it
    function growsTo(edge, anchor) {
        const i = Layout.ANCHORS.indexOf(anchor);
        return (Layout.vertical(edge) ? ["Down", "Both ways", "Up"] : ["Right", "Both ways", "Left"])[i];
    }
}
