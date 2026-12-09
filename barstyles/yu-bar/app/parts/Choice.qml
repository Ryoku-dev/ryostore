import QtQuick

// One of a few: equal buttons, the chosen one filled.
Row {
    id: root

    property var look
    property var options: []      // [{ key, label }]
    property string current
    // objectName of each button is this plus its key
    property string prefix
    property real buttonHeight: 40

    signal chose(string key)

    spacing: 8

    Repeater {
        model: root.options

        PushButton {
            required property var modelData

            objectName: root.prefix + modelData.key
            width: (root.width - root.spacing * (root.options.length - 1)) / root.options.length
            height: root.buttonHeight
            look: root.look
            text: modelData.label
            primary: root.current === modelData.key
            onAct: root.chose(modelData.key)
        }
    }
}
