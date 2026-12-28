pragma ComponentBehavior: Bound

import QtQuick

// A few words side by side; the chosen one is written in reverse.
Item {
    id: root
    property var options: []
    property var current
    property string accessibleName: ""
    property bool focusable: true
    property bool raw: false        // words that keep their case; those with a figure always do (60 Hz)
    property bool lit: root.activeFocus
    property bool wraps: false      // words that do not fit go on in a row below, instead of being cut
    signal picked(var value)
    readonly property int at: root.options.findIndex(option => option.value === root.current)

    implicitWidth: words.natural
    implicitHeight: root.wraps ? words.height : Tui.ch
    activeFocusOnTab: activeFocus || root.focusable
    Accessible.role: Accessible.List
    Accessible.name: root.accessibleName
    function step(by: int): void {
        const next = root.options[Math.max(0, Math.min(root.options.length - 1, root.at + by))]
        if (next && next.value !== root.current) root.picked(next.value)
    }
    TWheel { anchors.fill: words; onTurned: by => root.step(-by) }
    Keys.onLeftPressed: root.step(-1)
    Keys.onRightPressed: root.step(1)
    Flow {
        id: words
        width: root.wraps ? root.width : undefined
        readonly property int natural: root.options.reduce((sum, option) => sum + String(option.label ?? option.value).length + 2, 0) * Tui.cw
        anchors.verticalCenter: parent.verticalCenter
        Repeater {
            model: root.options
            TButton {
                required property var modelData
                required property int index
                plain: true
                focusable: false
                width: root.wraps || words.natural <= root.width ? implicitWidth : Math.min(implicitWidth, Math.floor(root.width / Math.max(1, root.options.length) / Tui.cw) * Tui.cw || implicitWidth)
                label: String(modelData.label ?? modelData.value)
                raw: root.raw || /\d/.test(label)
                on: index === root.at
                underline: root.lit && index === root.at
                Accessible.role: Accessible.RadioButton
                Accessible.checked: on
                onClicked: root.picked(modelData.value)
            }
        }
    }
}
