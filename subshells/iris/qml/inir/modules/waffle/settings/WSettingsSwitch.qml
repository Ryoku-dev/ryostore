pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import inir.services
import inir.modules.common
import inir.modules.waffle.looks

// Switch setting row - Windows 11 style. A click asks (`toggled`) and the page writes the setting; `checked` stays
// bound to the setting, so a change made anywhere else still shows (a click that set `checked` cut that binding).
WSettingsRow {
    id: root

    property bool checked: false
    signal toggled(bool checked)

    clickable: true
    onClicked: root.toggled(!root.checked)

    control: Component {
        RowLayout {
            spacing: Lattice.space4
            LText { text: root.checked ? Translation.tr("On") : Translation.tr("Off") }
            LSwitch {
                name: root.label
                on: root.checked
                onToggled: root.toggled(!root.checked)
            }
        }
    }
}
