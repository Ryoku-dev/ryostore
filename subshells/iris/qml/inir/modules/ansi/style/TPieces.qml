pragma ComponentBehavior: Bound

import QtQuick
import inir.services

// A few things out of a long list (cities, say): the ones chosen, and a line to find another.
Column {
    id: root
    property var options: []
    property var selected: []
    property int limit: 4
    signal changedSelection(var value)
    readonly property bool full: root.selected.length >= root.limit
    readonly property var matches: {
        const asked = search.text.trim().toLowerCase()
        if (asked.length === 0 || root.full) return []
        return root.options.filter(option => !root.selected.includes(option.value) && (option.label + " " + option.value).toLowerCase().includes(asked)).slice(0, 6)
    }
    function add(value: var): void {
        if (root.full || root.selected.includes(value)) return
        root.changedSelection(root.selected.concat([value]))
        search.clear()
    }

    Repeater {
        model: root.selected
        Item {
            id: row
            required property var modelData
            readonly property string words: root.options.find(option => option.value === row.modelData)?.label ?? String(row.modelData)
            width: root.width
            height: Tui.ch
            TText { width: row.width - away.width; say: row.words }
            TButton {
                id: away
                x: row.width - width
                label: "x"
                name: Translation.tr("Remove") + " " + row.words
                onClicked: root.changedSelection(root.selected.filter(value => value !== row.modelData))
            }
        }
    }
    TField {
        id: search
        width: root.width
        visible: !root.full
        prompt: "+ "
        placeholder: Translation.tr("Search")
        onEntered: if (root.matches.length > 0) root.add(root.matches[0].value)
    }
    Repeater {
        model: root.matches
        TButton {
            required property var modelData
            required property int index
            width: root.width
            plain: true
            raw: true
            underline: index === 0
            label: modelData.label
            onClicked: root.add(modelData.value)
        }
    }
}
