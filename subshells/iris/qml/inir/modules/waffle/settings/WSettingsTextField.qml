pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import inir.modules.common
import inir.modules.waffle.looks

WSettingsRow {
    id: root

    property string placeholderText: ""
    property string text: ""
    property bool secret: false

    signal textEdited(string newText)
    signal editingFinished(string newText)

    control: Component {
        LField {
            id: field
            implicitWidth: Lattice.s(220)
            value: root.text
            placeholder: root.placeholderText
            secret: root.secret
            Accessible.name: root.label
            onEdited: value => root.textEdited(value)
            Connections {
                target: field.input
                function onEditingFinished() { root.editingFinished(field.input.text) }
            }
        }
    }
}
