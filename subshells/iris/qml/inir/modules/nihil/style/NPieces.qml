pragma ComponentBehavior: Bound

import QtQuick
import inir.services

// A small ordered selection with an inline search; never instantiate a button for every time zone.
Column {
    id: root

    property var options: []
    property var selected: []
    property int limit: 4
    property bool adding: false
    property string query: ""
    signal changedSelection(var value)

    readonly property var matches: options.filter(option => !selected.includes(option.value)
        && (String(option.label) + " " + String(option.value)).toLowerCase().includes(query.toLowerCase().trim())).slice(0, 6)
    spacing: NihilStyle.s(6)

    function add(value: var): void {
        if (selected.length >= limit || selected.includes(value)) return
        changedSelection(selected.concat([value]))
        adding = false
        query = ""
    }

    Repeater {
        model: root.selected
        delegate: Row {
            id: selectedRow
            required property var modelData
            width: root.width
            spacing: NihilStyle.s(6)
            NLabel {
                width: Math.max(0, selectedRow.width - remove.width - selectedRow.spacing)
                anchors.verticalCenter: parent.verticalCenter
                text: root.options.find(option => option.value === selectedRow.modelData)?.label ?? String(selectedRow.modelData)
                elide: Text.ElideRight
            }
            NButton {
                id: remove
                width: implicitHeight
                height: implicitHeight
                icon: "close"
                Accessible.name: Translation.tr("Remove") + " " + selectedRow.modelData
                onClicked: root.changedSelection(root.selected.filter(value => value !== selectedRow.modelData))
            }
        }
    }

    NButton {
        width: root.width
        height: implicitHeight
        visible: root.selected.length < root.limit
        icon: root.adding ? "close" : "add"
        label: Translation.tr(root.adding ? "Cancel" : "Add city")
        onClicked: {
            root.adding = !root.adding
            if (root.adding) { root.query = ""; search.clear(); search.take() }
        }
    }
    NField {
        id: search
        width: root.width
        height: implicitHeight
        visible: root.adding
        glyph: "search"
        placeholder: Translation.tr("Search")
        value: root.query
        clearable: true
        onEdited: value => root.query = value
        onEntered: if (root.matches.length) root.add(root.matches[0].value)
    }
    Repeater {
        model: root.adding ? root.matches : []
        delegate: NButton {
            required property var modelData
            width: root.width
            height: implicitHeight
            label: modelData.label
            onClicked: root.add(modelData.value)
        }
    }
}
