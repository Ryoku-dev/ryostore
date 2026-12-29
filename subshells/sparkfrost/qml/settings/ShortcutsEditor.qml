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

    function write(index, key, value) {
        const next = [];
        for (let i = 0; i < 8; i++) {
            const s = root.items[i] ?? {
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
        next[index][key] = value;
        Settings.o.shortcuts = next.filter(s => s.run !== "");
    }

    spacing: 8

    Repeater {
        model: 8

        delegate: Row {
            id: line
            required property int index
            readonly property var item: root.items[line.index] ?? null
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
