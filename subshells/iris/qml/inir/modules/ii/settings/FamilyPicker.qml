pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
import inir.services
import inir.modules.common
import inir.modules.common.functions
import inir.modules.common.widgets

// Every family installed, each as it looks: press one to wear it. The number on its corner is its turn on the switch
// shortcut; pressed, the family leaves that round or joins it at the end. The arrows walk them, Enter wears, Space numbers.
ColumnLayout {
    id: root

    readonly property var families: Plugins.families
    readonly property int gap: 8
    readonly property int fit: Math.max(1, Math.floor((root.width + root.gap) / (120 + root.gap)))
    readonly property int across: Math.max(1, Math.ceil(root.families.length / Math.ceil(root.families.length / root.fit)))
    property int at: Math.max(0, root.families.indexOf(Plugins.active))
    function wear(id: string): void { if (id !== Plugins.active) ShellExec.ipc("panelFamily", "set", [id]) }
    function walk(by: int): bool {
        const next = root.at + by
        if (next < 0 || next >= root.families.length) return false
        root.at = next
        return true
    }

    Layout.fillWidth: true
    spacing: 8

    GridLayout {
        id: grid
        Layout.fillWidth: true
        columns: root.across
        columnSpacing: root.gap
        rowSpacing: root.gap
        uniformCellWidths: true
        activeFocusOnTab: true
        Accessible.role: Accessible.Grouping
        Accessible.name: Translation.tr("Families")
        Keys.onLeftPressed: root.walk(-1)
        Keys.onRightPressed: root.walk(1)
        Keys.onUpPressed: event => event.accepted = root.walk(-root.across)
        Keys.onDownPressed: event => event.accepted = root.walk(root.across)
        Keys.onReturnPressed: root.wear(root.families[root.at])
        Keys.onEnterPressed: root.wear(root.families[root.at])
        Keys.onSpacePressed: Plugins.toggleInCycle(root.families[root.at])

        Repeater {
            model: root.families
            delegate: RippleButton {
                id: card
                required property string modelData
                required property int index
                readonly property int turn: Plugins.cycle.indexOf(card.modelData) + 1
                toggled: Plugins.active === card.modelData
                Layout.fillWidth: true
                Layout.preferredWidth: 1
                implicitHeight: Math.round((width - 12) * 0.625) + 42
                pressScaleEnabled: false
                focusPolicy: Qt.NoFocus
                focusRingShown: grid.activeFocus && root.at === card.index
                buttonRadius: Appearance.rounding.normal
                colBackground: SettingsMaterialPreset.tileColor
                colBackgroundHover: SettingsMaterialPreset.tileHoverColor
                colBackgroundToggled: Appearance.colors.colPrimaryContainer
                colBackgroundToggledHover: Appearance.colors.colPrimaryContainerHover
                Accessible.role: Accessible.RadioButton
                Accessible.name: Plugins.nameOf(card.modelData)
                Accessible.description: card.turn > 0 ? String(card.turn) : ""
                Accessible.checked: card.toggled
                onClicked: root.wear(card.modelData)
                onHoveredChanged: if (hovered) root.at = card.index // Ryoku: the line below describes it

                contentItem: Item {
                    ClippingRectangle {
                        id: picture
                        x: 6
                        y: 6
                        width: card.width - 12
                        height: Math.round(width * 0.625)
                        radius: Math.max(0, card.buttonRadius - 6)
                        color: SettingsMaterialPreset.controlColor
                        Image {
                            anchors.fill: parent
                            source: Plugins.picture(card.modelData)
                            sourceSize.width: 480
                            fillMode: Image.PreserveAspectCrop
                            asynchronous: true
                            mipmap: true
                        }
                    }
                    StyledText {
                        x: 14
                        y: picture.y + picture.height
                        width: card.width - 28
                        height: 36
                        verticalAlignment: Text.AlignVCenter
                        text: Plugins.nameOf(card.modelData)
                        font.pixelSize: Math.round(14 * Appearance.fontSizeScale)
                        font.weight: Font.Medium
                        color: card.toggled ? Appearance.colors.colOnPrimaryContainer : SettingsMaterialPreset.labelColor
                        elide: Text.ElideRight
                    }
                    // Its turn; a plus while the shortcut passes it by.
                    RippleButton {
                        anchors.right: picture.right
                        anchors.top: picture.top
                        anchors.margins: 6
                        implicitWidth: 26
                        implicitHeight: 26
                        buttonRadius: 13
                        focusPolicy: Qt.NoFocus
                        toggled: card.turn > 0
                        colBackground: Appearance.colors.colSurfaceContainerHighest
                        colBackgroundHover: Appearance.colors.colSurfaceContainerHighestHover
                        colBackgroundToggled: Appearance.colors.colPrimary
                        colBackgroundToggledHover: Appearance.colors.colPrimaryHover
                        Accessible.ignored: true
                        onClicked: Plugins.toggleInCycle(card.modelData)
                        contentItem: Item {
                            StyledText {
                                anchors.centerIn: parent
                                visible: card.turn > 0
                                text: String(card.turn)
                                font.pixelSize: Math.round(13 * Appearance.fontSizeScale)
                                font.weight: Font.DemiBold
                                color: Appearance.colors.colOnPrimary
                            }
                            MaterialSymbol {
                                anchors.centerIn: parent
                                visible: card.turn === 0
                                text: "add"
                                iconSize: 16
                                color: Appearance.colors.colOnSurface
                            }
                        }
                    }
                }
            }
        }
    }
    StyledText {
        Layout.fillWidth: true
        Layout.leftMargin: SettingsMaterialPreset.tilePaddingX
        text: Translation.tr(Plugins.taglineOf(root.families[root.at])) + "\n" + Translation.tr("Press a family to wear it. The number is its turn on the switch shortcut: press it to take the family out or put it back.")
        font.pixelSize: SettingsMaterialPreset.supportingSize
        color: SettingsMaterialPreset.supportingColor
        wrapMode: Text.WordWrap
    }
}
