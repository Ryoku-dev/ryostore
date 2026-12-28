pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.modules.common.widgets
import inir.modules.iris.style
import inir.modules.iris.components

// One family of shortcuts: what each does on the left, the keys that do it on the right.
Rectangle {
    id: root
    required property var group
    readonly property real d: IrisStyle.density
    // Album sets it on the page itself: a name, a line under it, and the rows.
    readonly property bool bare: IrisDesign.album
    readonly property real pad: root.bare ? 0 : Math.round(20 * root.d)
    readonly property var glyphs: ({
        "System": "settings_power", "Shima Shell": "dashboard", "ii Shell": "dashboard", "Window Switcher": "swap_horiz",
        "Region Tools": "screenshot_region", "Applications": "apps", "Window Management": "select_window",
        "Focus": "filter_center_focus", "Move Windows": "open_with", "Workspaces": "workspaces",
        "Screenshots": "screenshot_monitor", "Media": "music_note", "Brightness": "brightness_medium",
        "Layout": "view_quilt", "Resize": "aspect_ratio", "Monitors": "monitor", "Other": "more_horiz"
    })
    height: rows.height + (root.bare ? 1 : 2) * Math.round(16 * root.d)
    radius: IrisStyle.radiusPlate
    color: root.bare ? "transparent" : IrisStyle.fillQuiet

    Column {
        id: rows
        x: root.pad
        y: root.bare ? 0 : Math.round(16 * root.d)
        width: root.width - 2 * root.pad
        Item {
            width: parent.width
            height: Math.round(36 * root.d)
            MaterialSymbol {
                id: mark
                anchors.verticalCenter: parent.verticalCenter
                text: root.glyphs[root.group.name] ?? "keyboard"
                fill: 1
                iconSize: Math.round(20 * root.d)
                color: root.bare ? IrisStyle.text : IrisStyle.accent
            }
            IrisText {
                anchors.verticalCenter: parent.verticalCenter
                anchors.left: mark.right
                anchors.leftMargin: Math.round(10 * root.d)
                anchors.right: parent.right
                role: IrisText.Name
                text: Translation.tr(root.group.name)
                font.family: IrisStyle.fontTitle
                font.pixelSize: IrisStyle.typeHeadline
                font.weight: IrisStyle.weight(Font.Bold)
                elide: Text.ElideRight
            }
            Rectangle { visible: root.bare; y: parent.height - 1; width: parent.width; height: 1; color: IrisStyle.hairline }
        }
        Repeater {
            model: root.group.keys
            Item {
                id: row
                required property var modelData
                width: rows.width
                height: Math.max(Math.round(38 * root.d), says.height + Math.round(14 * root.d))
                IrisText {
                    id: says
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width - caps.width - Math.round(16 * root.d)
                    text: Translation.trLabel(row.modelData.comment ?? "")
                    color: IrisStyle.textSecondary
                    font.pixelSize: IrisStyle.typeBody
                    wrapMode: Text.Wrap
                    maximumLineCount: 2
                    elide: Text.ElideRight
                }
                Row {
                    id: caps
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: Math.round(4 * root.d)
                    Repeater {
                        model: [...(row.modelData.mods ?? []), row.modelData.key ?? ""].filter(key => key.length > 0 && key !== "Super_L")
                        IrisKeycap { required property string modelData; key: modelData }
                    }
                }
            }
        }
    }
}
