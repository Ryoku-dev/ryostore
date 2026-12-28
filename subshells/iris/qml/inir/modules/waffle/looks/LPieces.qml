pragma ComponentBehavior: Bound

import QtQuick
import inir.services

Column {
    id: root

    property var options: []
    property var selected: []
    property int limit: 4
    property bool adding: false
    property string query: ""
    signal changedSelection(var value)

    readonly property var matches: root.options.filter(option => !root.selected.includes(option.value)
        && (String(option.label) + " " + String(option.value)).toLowerCase().includes(root.query.toLowerCase().trim())).slice(0, 6)
    spacing: Lattice.space2

    function add(value: var): void {
        if (root.selected.length >= root.limit || root.selected.includes(value)) return
        root.changedSelection(root.selected.concat([value]))
        root.adding = false
        root.query = ""
    }

    Repeater {
        model: root.selected
        delegate: Rectangle {
            id: chosen
            required property var modelData
            required property int index
            width: root.width
            height: Lattice.controlHeight + Lattice.space2
            radius: Lattice.radiusControl
            color: Lattice.layer
            border.width: 1
            border.color: Lattice.strokeCard

            LText {
                anchors.left: parent.left
                anchors.leftMargin: Lattice.space4
                anchors.right: remove.left
                anchors.rightMargin: Lattice.space3
                anchors.verticalCenter: parent.verticalCenter
                text: root.options.find(option => option.value === chosen.modelData)?.label ?? String(chosen.modelData)
            }
            LButton {
                id: remove
                kind: "subtle"
                anchors.right: parent.right
                anchors.rightMargin: Lattice.space1
                anchors.verticalCenter: parent.verticalCenter
                icon: "dismiss"
                iconSize: Lattice.s(12)
                tip: Translation.tr("Remove")
                Accessible.name: Translation.tr("Remove") + " " + chosen.modelData
                onClicked: root.changedSelection(root.selected.filter(value => value !== chosen.modelData))
            }
        }
    }

    LButton {
        width: root.width
        visible: root.selected.length < root.limit
        icon: root.adding ? "dismiss" : "add"
        text: Translation.tr(root.adding ? "Cancel" : "Add city")
        alignment: Qt.AlignLeft
        onClicked: {
            root.adding = !root.adding
            if (root.adding) { root.query = ""; search.clear(); search.take() }
        }
    }
    LField {
        id: search
        width: root.width
        visible: root.adding
        glyph: "search"
        placeholder: Translation.tr("Search")
        value: root.query
        clearable: true
        onEdited: value => root.query = value
        onEntered: if (root.matches.length) root.add(root.matches[0].value)
        onEscaped: root.adding = false
    }
    Repeater {
        model: root.adding ? root.matches : []
        delegate: LButton {
            required property var modelData
            kind: "subtle"
            width: root.width
            alignment: Qt.AlignLeft
            text: modelData.label
            onClicked: root.add(modelData.value)
        }
    }
}
