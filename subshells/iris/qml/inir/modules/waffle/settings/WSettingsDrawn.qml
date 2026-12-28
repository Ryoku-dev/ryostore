pragma ComponentBehavior: Bound
import QtQuick
import inir.modules.waffle.looks

// A setting whose options are looks: it takes what WSettingsDropdown takes and draws them (`WDrawnChoices`) across the
// row, under its name.
WSettingsRow {
    id: root

    property string art: ""
    property var options: [] // [{value: "x", displayName: "X"}, ...]
    property var currentValue

    signal selected(var newValue)

    control: Component {
        WDrawnChoices {
            // Wider than any row: it stacks and takes the whole of it.
            implicitWidth: Lattice.s(4000)
            art: root.art
            options: root.options
            current: root.currentValue
            accessibleName: root.label
            onPicked: value => root.selected(value)
        }
    }
}
