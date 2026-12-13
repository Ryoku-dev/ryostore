import QtQuick
import Lithic
import shell.services as Ryoku
import shell.barkit as Style

Style.StyleRect {
    id: root
    property string query: ""
    property var entries: []
    signal queryEdited(string value)
    signal launchRequested(var entry)
    color: Ryoku.Theme.surface
    radius: Ryoku.Theme.designRadius(24, Ryoku.Theme.cuts.mid)
    clipContent: true

    Column {
        anchors { fill: parent; margins: LithicTokens.space.s4 }
        spacing: LithicTokens.space.s2
        Search {
            id: search
            width: parent.width
            placeholderText: "Search applications"
            accessibleName: "Search applications"
            text: root.query
            onTextChanged: if (text !== root.query) root.queryEdited(text)
            Keys.onReturnPressed: if (root.entries.length) root.launchRequested(root.entries[0])
        }
        Repeater {
            model: root.entries.slice(0, 5)
            Plaque {
                required property var modelData
                width: parent.width
                text: modelData.name
                onClicked: root.launchRequested(modelData)
            }
        }
        Label {
            visible: root.entries.length === 0
            text: "No applications match this search."
            inkRole: "fg2"
        }
    }
    function focusSearch() { search.forceActiveFocus(); }
}
