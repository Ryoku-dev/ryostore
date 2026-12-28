pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import inir.modules.nihil.style

// A section's rows on the sheet, a hairline between one and the next. Each row is kept by what it sets, so one that comes
// or goes with another's choice leaves the rest standing, with the keys where they were.
Column {
    id: root
    required property var host
    property var rows: []
    x: NihilStyle.s(4)
    width: (parent?.width ?? 0) - NihilStyle.s(8)

    property var known: ({})
    property var order: []
    function gather(): void {
        const found = {}
        const order = root.rows.map(row => {
            const name = [row.type, row.comp ?? row.spec?.comp ?? "", row.keys?.join(" ") ?? row.key ?? row.spec?.key ?? row.widgetSpec?.path ?? "", row.label ?? row.spec?.label ?? row.widgetSpec?.label ?? ""].join("|")
            let id = name
            for (let copy = 2; found[id]; copy++) id = name + copy
            found[id] = row
            return id
        })
        root.known = Object.assign({}, root.known, found)
        if (JSON.stringify(order) !== JSON.stringify(root.order)) root.order = order
    }
    onRowsChanged: root.gather()
    Component.onCompleted: root.gather()

    Repeater {
        model: ScriptModel { values: root.order }
        delegate: Column {
            id: line
            required property string modelData
            width: root.width
            SettingRow {
                width: parent.width
                option: root.known[line.modelData]
                host: root.host
            }
            NRule { width: parent.width; visible: line.modelData !== root.order[root.order.length - 1] }
        }
    }
}
