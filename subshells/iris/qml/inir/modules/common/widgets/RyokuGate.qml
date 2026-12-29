import QtQuick
import "../../../services/ryoku/HiddenSettings.js" as Hidden

// Ryoku: a control over an option it owns, or one with no effect here, is not shown (data/settings-map.json).
QtObject {
    id: root

    property var setting
    property Item row
    readonly property var page: Hidden.pageOf(root.setting)
    readonly property Binding hide: Binding { target: root.row; property: "visible"; value: false; when: root.page !== null && root.row !== null }
}
