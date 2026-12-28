pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import inir.modules.common
import inir.modules.waffle.looks

// Dropdown/ComboBox setting row - Windows 11 style
WSettingsRow {
    id: root
    
    property var options: [] // [{value: "x", displayName: "X"}, ...]
    property var currentValue
    
    signal selected(var newValue)

    control: Component {
        LCombo {
            accessibleName: root.label
            current: root.currentValue
            options: root.options.map(option => ({ value: option.value, label: option.displayName, icon: option.icon }))
            placeholder: root.options[0]?.displayName ?? ""
            onPicked: value => root.selected(value)
        }
    }
}
