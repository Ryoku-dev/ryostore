pragma ComponentBehavior: Bound

import QtQuick
import "../common"

// Up to four profile rows: a label and a value. Values may hold {uptime},
// {kernel}, {os}, {host} or {user}; an empty label names itself from them.
Column {
    id: root

    readonly property var rows: Settings.o.profileRows ?? []

    function write(index, key, value) {
        const next = [];
        for (let i = 0; i < 4; i++) {
            const r = root.rows[i] ?? {
                label: "",
                value: ""
            };
            next.push({
                label: r.label ?? "",
                value: r.value ?? ""
            });
        }
        next[index][key] = value;
        Settings.o.profileRows = next.filter(r => r.label !== "" || r.value !== "");
    }

    spacing: 8

    Repeater {
        model: 4

        delegate: Row {
            id: line
            required property int index
            spacing: 8

            Field {
                width: 150
                text: root.rows[line.index]?.label ?? ""
                placeholderText: I18n.t("rowLabel")
                onEditingFinished: root.write(line.index, "label", text)
            }
            Field {
                width: 230
                text: root.rows[line.index]?.value ?? ""
                placeholderText: "{uptime} · {kernel} · {os}"
                onEditingFinished: root.write(line.index, "value", text)
            }
        }
    }
}
