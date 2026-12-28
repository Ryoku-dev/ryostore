import QtQuick
import QtQuick.Layouts
import inir.services
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.shared.background.widgets

// One setting of the edit panel that needs its own line: the name and what it reads now, the control under them, on the
// tile every Settings row wears.
Item {
    id: root

    property string icon: ""
    property string text: ""
    property string valueText: ""
    property string revertPath: ""
    property bool compact: false
    readonly property int paddingY: root.compact ? Math.round(SettingsMaterialPreset.tilePaddingY * 0.7) : SettingsMaterialPreset.tilePaddingY
    // A name's trailing "(%)" is its unit, read beside the value.
    readonly property string label: root.text.replace(/\s*[(（][^()（）]+[)）]\s*$/, "")
    default property alias controls: column.data

    readonly property string settingsTileRole: "tile"
    property bool tileTop: true
    property bool tileBottom: true

    Layout.fillWidth: true
    implicitHeight: column.implicitHeight + root.paddingY * 2

    Rectangle {
        anchors.fill: parent
        color: SettingsMaterialPreset.rowColor
        topLeftRadius: root.tileTop ? SettingsMaterialPreset.rowOuterRadius : SettingsMaterialPreset.rowInnerRadius
        topRightRadius: topLeftRadius
        bottomLeftRadius: root.tileBottom ? SettingsMaterialPreset.rowOuterRadius : SettingsMaterialPreset.rowInnerRadius
        bottomRightRadius: bottomLeftRadius
    }

    ColumnLayout {
        id: column
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.leftMargin: SettingsMaterialPreset.tilePaddingX
        anchors.rightMargin: SettingsMaterialPreset.tilePaddingX
        anchors.verticalCenter: parent.verticalCenter
        spacing: root.compact ? 4 : 8
        RowLayout {
            Layout.fillWidth: true
            spacing: SettingsMaterialPreset.tilePaddingX
            OptionalMaterialSymbol {
                icon: root.icon
                iconSize: SettingsMaterialPreset.iconSize
                color: SettingsMaterialPreset.supportingColor
            }
            StyledText {
                Layout.fillWidth: true
                text: root.label
                font.pixelSize: SettingsMaterialPreset.labelSize
                color: SettingsMaterialPreset.labelColor
                wrapMode: Text.Wrap
            }
            StyledText {
                visible: root.valueText.length > 0
                text: root.valueText
                font.pixelSize: SettingsMaterialPreset.supportingSize
                font.family: Appearance.font.family.numbers
                color: SettingsMaterialPreset.supportingColor
            }
            WidgetEditAction {
                visible: root.revertPath.length > 0 && DesktopEditHistory.optionChanged(root.revertPath)
                compact: true
                iconName: "undo"
                label: Translation.tr("Revert") + " · " + root.label
                onClicked: DesktopEditHistory.revertOption(root.revertPath)
            }
        }
    }
}
