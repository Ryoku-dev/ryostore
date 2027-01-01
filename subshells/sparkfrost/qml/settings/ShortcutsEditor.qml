pragma ComponentBehavior: Bound

import QtQuick
import "../common"

// The Terminal's shortcuts, eight slots: an icon, a label and what it runs
// (a SparkFrost action like settings, media, calendar, lock, or a command).
// An empty slot is left out of the grid.
Column {
    id: root

    readonly property var items: Settings.o.shortcuts ?? []
    readonly property var icons: ["terminal", "folder", "music", "cloudSun", "gear", "lock", "camera", "monitor", "sliders", "wave", "gamepad", "bolt", "star", "user"]

    // A slot with an icon or a name and no command yet, kept here meanwhile.
    property var drafts: ({})

    function write(index, key, value) {
        const at = root.drafts[index];
        const next = [];
        for (let i = 0; i < 8; i++) {
            const s = (i === index ? at : null) ?? root.items[i] ?? {
                icon: "star",
                label: "",
                run: ""
            };
            next.push({
                icon: s.icon ?? "star",
                label: s.label ?? "",
                run: s.run ?? ""
            });
        }
        if (next[index][key] === value)
            return;
        next[index][key] = value;
        const kept = Object.assign({}, root.drafts);
        delete kept[index];
        if (next[index].run === "" && !root.items[index]) {
            kept[index] = next[index];
            root.drafts = kept;
            return;
        }
        root.drafts = kept;
        Settings.o.shortcuts = next.filter(s => s.run !== "");
    }

    spacing: 8

    Repeater {
        model: 8

        delegate: Row {
            id: line
            required property int index
            readonly property var item: root.drafts[line.index] ?? root.items[line.index] ?? null
            spacing: 8

            Stepper {
                anchors.verticalCenter: parent.verticalCenter
                label: I18n.t("icon")
                options: root.icons.map(n => ({
                            label: n,
                            value: n
                        }))
                current: line.item?.icon ?? "star"
                onPicked: v => root.write(line.index, "icon", v)
            }
            Field {
                width: 120
                text: line.item?.label ?? ""
                placeholderText: I18n.t("rowLabel")
                onEditingFinished: root.write(line.index, "label", text)
            }
            Field {
                width: 170
                text: line.item?.run ?? ""
                placeholderText: "terminal · media · lock"
                onEditingFinished: root.write(line.index, "run", text)
            }
        }
    }
}
