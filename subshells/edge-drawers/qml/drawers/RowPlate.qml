import QtQuick
import "kit"

// What lies behind a row: nothing, until it is hovered or selected. A row that is
// `listed` is one of a list, which Ryoku's own style rules or makes into tiles.
Plate {
    id: plate
    required property var cfg
    property bool selected: false
    property bool listed: false
    property bool last: false
    property bool editing: false     // its name is being typed

    anchors.fill: parent
    anchors.topMargin: 2
    anchors.bottomMargin: 2
    style: plate.cfg.stripStyle
    part: plate.editing && plate.style !== "ryoku" ? "field" : plate.listed && Theme.trim.tiled ? "tile" : "row"
    chosen: plate.selected
    Rectangle {
        visible: plate.listed && !plate.last && Theme.trim.divider.a > 0
        y: parent.height + 1
        width: parent.width
        height: 1
        color: Theme.trim.divider
    }
}
