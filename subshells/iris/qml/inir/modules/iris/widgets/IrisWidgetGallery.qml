pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import inir
import inir.services
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.shared.background.edit
import inir.modules.shared.background.widgets
import inir.modules.iris.style
import inir.modules.iris.components

ColumnLayout {
    id: root

    readonly property real d: IrisStyle.density
    readonly property string here: GlobalStates.focusedScreen?.name ?? ""
    // With widgets on two or more screens the set is picked for one of them (the one the gallery opened on, until another
    // is picked above the set) or for every screen at once ("*"); with one, it is that screen's.
    readonly property var screens: IrisFaceData.widgetScreens
    readonly property bool picking: root.screens.length > 1
    property string chosen: ""
    readonly property bool everyScreen: root.picking && root.chosen === "*"
    readonly property string outputName: !root.picking ? root.here
        : root.screens.includes(root.chosen) ? root.chosen
        : root.screens.includes(root.here) ? root.here : root.screens[0]
    // Widgets without an iRiS face that are on the desktop anyway, listed after the set so they count and can be taken away.
    readonly property var entries: {
        Config.revision
        return IrisFaceData.galleryEntries.concat(IrisFaceData.otherEntries.filter(entry => root.anywhere(entry.key)))
    }
    readonly property int placed: {
        Config.revision
        return root.entries.filter(entry => root.isOn(entry.key)).length
    }

    function onAt(output: string, key: string): bool {
        return DesktopWidgetLayout.enabled(output, key, Config.getNestedValue("background.widgets." + key + ".enable", false))
    }
    // On for what is picked: this screen, or every screen when every screen is picked.
    function isOn(key: string): bool {
        Config.revision
        return root.everyScreen ? root.screens.every(output => root.onAt(output, key)) : root.onAt(root.outputName, key)
    }
    function anywhere(key: string): bool {
        Config.revision
        return root.everyScreen ? root.screens.some(output => root.onAt(output, key)) : root.onAt(root.outputName, key)
    }
    function toggle(key: string, on: bool): void {
        if (root.everyScreen) DesktopWidgetLayout.setGloballyEnabled(key, on)
        else IrisFaceData.setWidgetOn(root.outputName, key, on)
    }

    spacing: Math.round(12 * root.d)

    IrisSegmented {
        Layout.fillWidth: true
        visible: root.picking
        options: [{ label: "Every screen", value: "*" }].concat(root.screens.map(output => ({ label: output, value: output })))
        current: root.everyScreen ? "*" : root.outputName
        accessibleName: Translation.tr("Widgets on")
        onPicked: value => root.chosen = String(value)
    }

    Grid {
        id: grid
        Layout.fillWidth: true
        spacing: Math.round(10 * root.d)
        // Measured from the column, never from the grid: with no room left (its panel closing) the grid is as wide as its
        // cells, and the two answered each other for ever, the whole shell frozen.
        readonly property real room: Math.max(0, root.width)
        readonly property real cell: Math.max(0, Math.floor((grid.room - grid.spacing * (grid.columns - 1)) / grid.columns))
        columns: Math.max(2, Math.floor((grid.room + spacing) / (Math.round(200 * root.d) + spacing)))

        Repeater {
            model: root.entries

            IrisWidgetPoster {
                id: entry
                required property var modelData
                width: grid.cell
                height: Math.round(width * 0.74)
                title: entry.modelData.label
                glyph: entry.modelData.glyph
                tint: entry.modelData.tint
                picture: portraits.url(entry.modelData.key)
                chosen: { Config.revision; return root.isOn(entry.modelData.key) }
                Accessible.role: Accessible.CheckBox
                Accessible.checked: entry.chosen
                Accessible.onPressAction: root.toggle(entry.modelData.key, !entry.chosen)
                onClicked: root.toggle(entry.modelData.key, !entry.chosen)
            }
        }
        WidgetPortraits {
            id: portraits
            running: root.visible
            keys: root.entries.map(entry => entry.key)
            screenWidth: root.Screen.width
            screenHeight: root.Screen.height
        }
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: Math.round(10 * root.d)

        IrisText {
            Layout.fillWidth: true
            text: root.everyScreen ? (root.placed === 1 ? Translation.tr("1 widget on every screen") : Translation.tr("%1 widgets on every screen").arg(root.placed))
                : !root.picking || root.outputName === root.here ? (root.placed === 1 ? Translation.tr("1 widget on this screen") : Translation.tr("%1 widgets on this screen").arg(root.placed))
                : root.placed === 1 ? Translation.tr("1 widget on %1").arg(root.outputName) : Translation.tr("%1 widgets on %2").arg(root.placed).arg(root.outputName)
            color: IrisStyle.muted
            font.pixelSize: IrisStyle.typeMeta
        }
        IrisButton {
            implicitHeight: Math.round(30 * root.d)
            implicitWidth: arrangeRow.implicitWidth + Math.round(24 * root.d)
            onClicked: {
                GlobalStates.settingsOverlayOpen = false
                GlobalStates.setWidgetEditMode(true)
            }
            Accessible.name: Translation.tr("Arrange on the desktop")
            RowLayout {
                id: arrangeRow
                anchors.centerIn: parent
                spacing: Math.round(6 * root.d)
                MaterialSymbol { text: "open_with"; iconSize: Math.round(15 * root.d); color: IrisStyle.text }
                IrisText { text: Translation.tr("Arrange on the desktop"); font.pixelSize: IrisStyle.typeLabel; font.weight: IrisStyle.weight(Font.DemiBold) }
            }
        }
    }
}
