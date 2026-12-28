pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import inir
import inir.services
import inir.modules.waffle.looks
import inir.modules.shared.background.widgets
import inir.modules.shared.background.edit

LSurface {
    id: root
    required property var canvas
    required property string outputName
    signal closeRequested
    level: "sheet"
    elevation: 16
    blurred: false
    radius: Lattice.radiusPanel
    required property Item ghostLayer
    readonly property bool searching: shelf.searching
    function focusSearch(): void { shelf.openSearch() }
    function escapeSearch(): void { shelf.escapeSearch() }
    WaffleShelfFace { id: face }

    readonly property var legacy: DesktopWidgetRegistry.entriesFor("waffle").filter(entry => {
        const key = root.canvas.legacyKey(entry.key)
        return key && DesktopWidgetLayout.enabled(root.outputName, key)
    })
    readonly property var catalog: DesktopWidgetRegistry.entriesFor("waffle")
        .filter(entry => !root.legacy.some(old => old.key === entry.key))
        .map(entry => face.prepare({
            key: entry.key,
            name: Translation.tr(entry.name),
            english: entry.name,
            glyph: DesktopWidgetRegistry.glyph(entry.key),
            tint: DesktopWidgetRegistry.tint(entry.key),
            category: DesktopWidgetRegistry.categoryOf(entry.key),
            words: entry.key + " " + DesktopWidgetRegistry.keywordsOf(entry.key)
        })).concat(CustomWidgets.ready ? CustomWidgets.widgets.map(entry => face.prepare({
            key: "custom." + entry.id, name: entry.name, english: entry.name,
            glyph: entry.glyph ?? "widgets", tint: Lattice.accent,
            category: DesktopWidgetRegistry.customCategory(entry),
            words: DesktopWidgetRegistry.customWords(entry)
        })) : [])
    readonly property var inspected: DesktopEditStage.inspected?.output === root.outputName ? DesktopEditStage.inspected.widget : null
    onVisibleChanged: {
        if (!visible) {
            GlobalStates.widgetSearchText = ""
            root.inspected?.closeQuickControls()
        }
    }

    MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons }
    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Lattice.space4
        spacing: Lattice.space3
        RowLayout {
            Layout.fillWidth: true
            visible: root.inspected === null
            spacing: Lattice.space3
            LText {
                Layout.fillWidth: true
                elide: Text.ElideRight
                text: Translation.tr("Widgets")
                kind: "subtitle"
                strong: true
            }
            LButton {
                kind: "subtle"
                icon: "dismiss"
                tip: Translation.tr("Close")
                onClicked: root.closeRequested()
            }
        }
        LSegmented {
            Layout.fillWidth: true
            visible: root.inspected === null
            options: [
                { value: "widgets", label: "Widgets" },
                { value: "presets", label: "Presets" }
            ]
            current: shelf.page
            onPicked: page => shelf.goTo(page)
        }

        Repeater {
            model: root.inspected === null && shelf.onWidgets ? root.legacy : []
            delegate: LButton {
                required property var modelData
                Layout.fillWidth: true
                text: Translation.tr(modelData.name)
                icon: "dismiss"
                tip: Translation.tr("Remove")
                onClicked: root.canvas.setShown(modelData.key, false)
            }
        }

        WidgetShelf {
            id: shelf
            Layout.fillWidth: true
            Layout.fillHeight: true
            visible: root.inspected === null
            outputName: root.outputName
            ghostLayer: root.ghostLayer
            face: face
            entries: root.visible ? root.catalog : []
        }
        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true
            visible: root.inspected !== null
            Loader {
                id: inspector
                anchors.fill: parent
                active: parent.visible
                sourceComponent: root.inspected?.sheetPages ?? null
            }
            Binding { target: inspector.item; property: "availableWidth"; value: inspector.width; when: inspector.item !== null }
            Binding { target: inspector.item; property: "availableHeight"; value: inspector.height; when: inspector.item !== null }
            Binding { target: inspector.item; property: "embedded"; value: true; when: inspector.item !== null }
        }
    }
}
