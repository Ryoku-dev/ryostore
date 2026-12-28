pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.modules.common.functions
import inir.modules.ansi.style

// The families installed, in one line: the one worn in reverse, and before each its turn on the switch shortcut, or an
// empty box while the shortcut passes it by. A name wears, a box counts. With the keys: arrows, Enter and Space.
Flow {
    id: root

    readonly property var families: Plugins.families
    property int at: Math.max(0, root.families.indexOf(Plugins.active))
    readonly property string help: Translation.tr(Plugins.taglineOf(root.families[root.at])) + "\n" + Translation.tr("Press a family to wear it, its number to take it off the switch shortcut.")
    function wear(id: string): void { if (id !== Plugins.active) ShellExec.ipc("panelFamily", "set", [id]) }

    activeFocusOnTab: true
    Accessible.role: Accessible.List
    Accessible.name: Translation.tr("Families")
    Keys.onLeftPressed: root.at = Math.max(0, root.at - 1)
    Keys.onRightPressed: root.at = Math.min(root.families.length - 1, root.at + 1)
    Keys.onReturnPressed: root.wear(root.families[root.at])
    Keys.onEnterPressed: root.wear(root.families[root.at])
    Keys.onSpacePressed: Plugins.toggleInCycle(root.families[root.at])

    TText { width: implicitWidth + Tui.cw * 2; label: true; say: Translation.tr("Families"); color: Tui.accent; font.bold: true }
    Repeater {
        model: root.families
        Row {
            id: entry
            required property string modelData
            required property int index
            readonly property int turn: Plugins.cycle.indexOf(entry.modelData) + 1
            rightPadding: Tui.cw
            TButton {
                focusable: false
                plain: true
                raw: true
                label: "[" + (entry.turn > 0 ? entry.turn : " ") + "]"
                name: Plugins.nameOf(entry.modelData) + ", " + (entry.turn > 0 ? entry.turn : Translation.tr("Off"))
                onClicked: Plugins.toggleInCycle(entry.modelData)
            }
            TButton {
                focusable: false
                plain: true
                label: Plugins.nameOf(entry.modelData)
                on: Plugins.active === entry.modelData
                underline: root.activeFocus && root.at === entry.index
                onClicked: root.wear(entry.modelData)
            }
        }
    }
}
