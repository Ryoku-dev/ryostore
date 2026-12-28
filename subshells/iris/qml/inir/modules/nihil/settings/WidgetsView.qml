pragma ComponentBehavior: Bound

import QtQuick
import inir
import inir.services
import inir.modules.common
import inir.modules.shared.background.edit
import inir.modules.shared.background.widgets
import inir.modules.nihil.style
import inir.modules.nihil.edit

// The registry is the source of truth for both the editor and Settings.
NScroller {
    id: root
    required property var host
    property string selected: ""
    property int selectedSection: -1
    onSelectedChanged: { root.host.subsection = -1; root.toTop() }
    readonly property var navigationSections: (root.selected.length ? [] : [{ title: "Widgets", rows: [true] }, { title: "Look", rows: [true] }]).concat(root.sections)
    readonly property int lookOffset: root.selected.length ? 0 : 2
    readonly property var widgets: DesktopWidgetRegistry.entriesFor(Plugins.active).map(entry => ({
        key: entry.key, label: Translation.tr(entry.name), glyph: DesktopWidgetRegistry.glyph(entry.key)
    })).concat(CustomWidgets.widgets.map(entry => ({
        key: "custom." + entry.id, label: entry.name, glyph: entry.icon || "widgets"
    })))
    readonly property var activeWidget: root.widgets.find(entry => entry.key === root.selected)
    function enableSpec(key: string): var { return root.host.widgetOptions.find(row => row.widgetSpec.widget === key && row.widgetSpec.widgetEnable)?.widgetSpec ?? null }
    function worn(key: string): bool {
        Config.revision
        const spec = root.enableSpec(key)
        return spec ? Boolean(DesktopWidgetOptions.read(spec)) : false
    }
    function flip(key: string): void {
        const spec = root.enableSpec(key)
        if (spec) DesktopWidgetOptions.write(spec, !root.worn(key))
    }
    readonly property var sections: {
        Config.revision
        const rows = root.host.widgetOptions.filter(row => root.host.shown(row))
        if (!root.selected.length) return ["Arranging", "Power saving"].map(group => ({
            title: group, rows: rows.filter(row => !row.widgetSpec.widget && row.section === group && row.widgetSpec.kind !== "action")
        }))
        const options = rows.filter(row => row.widgetSpec.widget === root.selected)
        return [
            { title: Translation.tr("Widget"), rows: options.filter(row => row.widgetSpec.widgetEnable || row.widgetSpec.page === "widget") },
            { title: Translation.tr("Look"), rows: options.filter(row => row.widgetSpec.page === "look") },
            { title: Translation.tr("Arrange"), rows: options.filter(row => row.widgetSpec.page === "arrange") }
        ].filter(section => section.rows.length)
    }
    spacing: NihilStyle.s(20)
    bottomPad: NihilStyle.s(24)

    Column {
        width: root.innerWidth
        visible: root.selected.length > 0
        spacing: NihilStyle.s(10)
        NButton {
            id: back
            label: Translation.tr("Every widget")
            icon: "chevron_left"
            onClicked: root.selected = ""
        }
        WidgetPoster {
            width: parent.width
            wide: true
            title: root.activeWidget?.label ?? ""
            glyph: root.activeWidget?.glyph ?? "widgets"
            picture: root.activeWidget ? portraits.url(root.activeWidget.key) : ""
        }
    }
    Grid {
        id: gallery
        readonly property int gap: NihilStyle.s(10)
        visible: !root.selected.length && root.selectedSection <= 0
        width: root.innerWidth
        columns: Math.max(2, Math.floor((width + gap) / (NihilStyle.s(164) + gap)))
        spacing: gap
        Repeater {
            model: root.widgets
            WidgetPoster {
                required property var modelData
                width: Math.floor((gallery.width - gallery.gap * (gallery.columns - 1)) / gallery.columns)
                title: modelData.label
                glyph: modelData.glyph
                picture: portraits.url(modelData.key)
                on: root.worn(modelData.key)
                onClicked: mouse => { root.selected = modelData.key; if (!mouse) back.forceActiveFocus() }
                onToggled: root.flip(modelData.key)
            }
        }
        WidgetPortraits {
            id: portraits
            running: true
            keys: root.widgets.map(entry => entry.key)
            screenWidth: root.Screen.width
            screenHeight: root.Screen.height
        }
    }
    Column {
        width: root.innerWidth
        visible: !root.selected.length && (root.selectedSection < 0 || root.selectedSection === 1)
        spacing: NihilStyle.s(10)
        NDisplay {
            x: NihilStyle.s(4)
            text: Translation.tr("Look")
            size: NihilStyle.s(20)
            font.weight: Font.DemiBold
        }
        NihilWidgetStyle {
            x: NihilStyle.s(4)
            width: parent.width - NihilStyle.s(8)
            arrange: false
        }
    }
    Repeater {
        model: root.selectedSection < 0 ? root.sections : root.sections.filter((section, index) => index + root.lookOffset === root.selectedSection)
        delegate: Column {
            id: section
            required property var modelData
            width: root.innerWidth
            spacing: NihilStyle.s(10)
            NDisplay {
                x: NihilStyle.s(4)
                text: Translation.tr(section.modelData.title)
                size: NihilStyle.s(20)
                font.weight: Font.DemiBold
            }
            RowSheet {
                rows: section.modelData.rows
                host: root.host
            }
        }
    }
    NLabel {
        width: root.innerWidth
        visible: root.sections.length === 0
        text: Translation.tr("No options available")
    }
}
