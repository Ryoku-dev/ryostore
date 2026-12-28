import QtQuick

// [x] and its word, in one: on or off.
TButton {
    id: root
    property bool held: false
    property string words: ""
    plain: true
    focusable: false
    name: root.words
    label: (root.held ? "[x] " : "[ ] ") + root.words
    Accessible.role: Accessible.CheckBox
    Accessible.checked: root.held
}
