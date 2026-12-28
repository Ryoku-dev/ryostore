pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import inir
import inir.services
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.common.functions
import inir.modules.shared.background.edit
import inir.modules.shared.background.widgets

// Everything that arranges the desktop under Material, in one panel at the side of the card: the widgets as a gallery,
// how all of them look, the shell's style, the saved desktops; what applies to every widget and the way out at its foot.
Rectangle {
    id: root

    required property string outputName
    required property Item ghostLayer
    property bool present: false
    property bool inspectorDocked: false
    readonly property alias shelf: shelf
    readonly property bool glassy: Appearance.colors.colLayer1.a < 0.9
    property bool confirmingClear: false
    onPresentChanged: root.confirmingClear = false

    radius: Math.min(28, SettingsMaterialPreset.windowRadius)
    color: root.glassy ? ColorUtils.applyAlpha(SettingsMaterialPreset.windowColor, 0.9) : SettingsMaterialPreset.windowColor
    border.width: Appearance.angelEverywhere || Appearance.inirEverywhere || Appearance.regaliaEverywhere ? 1 : 0
    border.color: Appearance.colors.colOutlineVariant

    // The press lands here, not on the card under it.
    MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons; onPressed: root.forceActiveFocus() }

    function clearDesktop(): void {
        root.confirmingClear = false
        GlobalStates.clearDesktopWidgetSelection()
        for (const entry of shelf.entries)
            if (shelf.enabledOf(entry.key))
                DesktopEditStage.depart(root.outputName, entry.key, DesktopEditStage.tile(root.outputName, entry.key) ?? shelf.screenRect(root))
    }

    component GlyphKey: RippleButton {
        id: key
        property string glyph
        property bool lit: false
        property string name
        implicitWidth: 36
        implicitHeight: 36
        buttonRadius: Appearance.rounding.full
        colBackground: key.lit ? Appearance.colors.colSecondaryContainer : "transparent"
        colBackgroundHover: key.lit ? Appearance.colors.colSecondaryContainerHover : Appearance.colors.colLayer2Hover
        opacity: key.enabled ? 1 : 0.38
        Accessible.name: key.name
        contentItem: MaterialSymbol {
            anchors.centerIn: parent
            text: key.glyph
            iconSize: 19
            fill: key.lit ? 1 : 0
            color: key.lit ? Appearance.colors.colOnSecondaryContainer : Appearance.colors.colOnLayer1
        }
        StyledToolTip { text: key.name; position: "top" }
    }
    component TextKey: RippleButton {
        id: textKey
        property string label
        property bool filled: false
        property bool danger: false
        implicitHeight: 36
        implicitWidth: textLabel.implicitWidth + 32
        buttonRadius: Appearance.rounding.full
        opacity: textKey.enabled ? 1 : 0.38
        colBackground: textKey.danger ? Appearance.colors.colError : textKey.filled ? Appearance.colors.colPrimary : "transparent"
        colBackgroundHover: textKey.danger ? ColorUtils.mix(Appearance.colors.colError, Appearance.colors.colOnError, 0.9)
            : textKey.filled ? Appearance.colors.colPrimaryHover : Appearance.colors.colLayer2Hover
        Accessible.name: textKey.label
        contentItem: StyledText {
            id: textLabel
            anchors.centerIn: parent
            horizontalAlignment: Text.AlignHCenter
            text: textKey.label
            font.pixelSize: Appearance.font.pixelSize.smaller
            font.weight: Font.DemiBold
            color: textKey.danger ? Appearance.colors.colOnError : textKey.filled ? Appearance.colors.colOnPrimary : Appearance.colors.colPrimary
        }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.topMargin: 14
        anchors.bottomMargin: 12
        spacing: 10

        RowLayout {
            visible: !root.inspectorDocked
            Layout.fillWidth: true
            Layout.leftMargin: 20
            Layout.rightMargin: 12
            spacing: 4
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0
                StyledText {
                    Layout.fillWidth: true
                    text: Translation.tr("Edit Desktop")
                    font.pixelSize: Appearance.font.pixelSize.larger
                    font.weight: Font.DemiBold
                    color: Appearance.colors.colOnLayer1
                    elide: Text.ElideRight
                }
                StyledText {
                    Layout.fillWidth: true
                    visible: shelf.page === "widgets" || DesktopEditHistory.exitPending || DesktopEditHistory.notice.length > 0
                    text: DesktopEditHistory.exitPending ? Translation.tr("Unsaved · Done saves")
                        : DesktopEditHistory.notice.length > 0 ? DesktopEditHistory.notice : Translation.tr("Drag to place · click to use")
                    font.pixelSize: Appearance.font.pixelSize.smaller
                    color: DesktopEditHistory.notice.length > 0 ? Appearance.colors.colPrimary : Appearance.colors.colSubtext
                    elide: Text.ElideRight
                }
            }
            GlyphKey {
                glyph: "undo"
                name: Translation.tr("Undo")
                enabled: DesktopEditHistory.canUndo
                onClicked: DesktopEditHistory.undo()
            }
            GlyphKey {
                glyph: "redo"
                name: Translation.tr("Redo")
                enabled: DesktopEditHistory.canRedo
                onClicked: DesktopEditHistory.redo()
            }
        }

        // The pages as a navigation bar: the chosen one's glyph on its pill.
        Row {
            id: tabs
            visible: !root.inspectorDocked
            Layout.fillWidth: true
            Layout.leftMargin: 12
            Layout.rightMargin: 12
            Layout.preferredHeight: 56
            Repeater {
                model: shelf.pages
                delegate: MouseArea {
                    id: tab
                    required property var modelData
                    readonly property bool chosen: shelf.page === tab.modelData.value
                    width: tabs.width / Math.max(1, shelf.pages.length)
                    height: tabs.height
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    activeFocusOnTab: true
                    Accessible.role: Accessible.PageTab
                    Accessible.name: tab.modelData.label
                    Accessible.checked: tab.chosen
                    Keys.onSpacePressed: shelf.goTo(tab.modelData.value)
                    Keys.onReturnPressed: shelf.goTo(tab.modelData.value)
                    onClicked: shelf.goTo(tab.modelData.value)
                    Rectangle {
                        id: pill
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: 2
                        width: tab.chosen ? 60 : 44
                        height: 32
                        radius: Math.min(height / 2, Appearance.rounding.full)
                        color: tab.chosen ? Appearance.colors.colSecondaryContainer
                            : tab.containsMouse || tab.activeFocus ? Appearance.colors.colLayer2Hover : "transparent"
                        Behavior on width { NumberAnimation { duration: shelf.face.duration(260); easing.type: Easing.BezierSpline; easing.bezierCurve: Appearance.animationCurves.expressiveFastSpatial } }
                        Behavior on color { ColorAnimation { duration: shelf.face.duration(120) } }
                        MaterialSymbol {
                            anchors.centerIn: parent
                            text: tab.modelData.glyph
                            iconSize: 20
                            fill: tab.chosen ? 1 : 0
                            color: tab.chosen ? Appearance.colors.colOnSecondaryContainer : Appearance.colors.colOnSurfaceVariant
                        }
                    }
                    StyledText {
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.top: pill.bottom
                        anchors.topMargin: 4
                        width: Math.min(implicitWidth, parent.width - 4)
                        text: tab.modelData.label
                        font.pixelSize: Appearance.font.pixelSize.smaller
                        font.weight: tab.chosen ? Font.DemiBold : Font.Medium
                        color: tab.chosen ? Appearance.colors.colOnLayer1 : Appearance.colors.colOnSurfaceVariant
                        elide: Text.ElideRight
                    }
                }
            }
        }

        WidgetShelf {
            id: shelf
            visible: !root.inspectorDocked
            Layout.fillWidth: true
            Layout.fillHeight: true
            outputName: root.outputName
            ghostLayer: root.ghostLayer
            enabled: root.present && visible
            face: materialFace
            pages: materialFace.pages
            entries: {
                const list = DesktopWidgetRegistry.entriesFor(Plugins.active).map(entry => entry.key).map(key => materialFace.prepare({ key: key, glyph: DesktopWidgetRegistry.glyph(key),
                    name: materialFace.nameOf(key), english: materialFace.nameOf(key), tint: DesktopWidgetRegistry.tint(key),
                    words: [key, DesktopWidgetRegistry.keywordsOf(key), shelf.categoryNames[DesktopWidgetRegistry.categoryOf(key)] ?? "",
                        DesktopWidgetRegistry.categoryOf(key)].join(" "), category: DesktopWidgetRegistry.categoryOf(key) }))
                for (const custom of (CustomWidgets.ready ? CustomWidgets.widgets : []))
                    list.push(materialFace.prepare({ key: "custom." + custom.id, glyph: custom.icon || "widgets", name: custom.name,
                        english: custom.name, tint: DesktopWidgetRegistry.customTint, words: DesktopWidgetRegistry.customWords(custom),
                        category: DesktopWidgetRegistry.customCategory(custom) }))
                return list
            }
        }

        Item { visible: root.inspectorDocked; Layout.fillHeight: true }

        RowLayout {
            id: foot
            Layout.fillWidth: true
            Layout.leftMargin: 12
            Layout.rightMargin: 14
            spacing: 2
            readonly property bool gridOn: Config.options?.background?.widgets?.editGrid?.snap ?? true

            GlyphKey {
                visible: !root.inspectorDocked && !root.confirmingClear
                glyph: "grid_4x4"
                lit: foot.gridOn
                name: lit ? Translation.tr("Snap to grid: on") : Translation.tr("Snap to grid: off")
                onClicked: Config.setNestedValue("background.widgets.editGrid.snap", !foot.gridOn)
            }
            GlyphKey {
                visible: !root.inspectorDocked && !root.confirmingClear && shelf.page === "widgets" && shelf.entries.some(entry => shelf.enabledOf(entry.key))
                glyph: "delete_sweep"
                name: Translation.tr("Clear")
                onClicked: root.confirmingClear = true
            }
            Item { Layout.fillWidth: true }
            // Leaves with the desktop as it was when the mode opened; quiet until something changed.
            TextKey {
                label: Translation.tr("Cancel")
                enabled: root.confirmingClear || DesktopEditHistory.changed
                onClicked: root.confirmingClear ? root.confirmingClear = false : DesktopEditHistory.cancel()
            }
            TextKey {
                visible: root.confirmingClear
                label: Translation.tr("Clear")
                danger: true
                onClicked: root.clearDesktop()
            }
            TextKey {
                visible: !root.confirmingClear
                label: Translation.tr("Done")
                filled: true
                onClicked: DesktopEditHistory.finish()
            }
        }
    }

    MaterialShelfFace { id: materialFace; outputName: root.outputName }
}
