import QtQuick
import QtQuick.Layouts
import inir.modules.common
import inir.modules.common.widgets
import "../../../services/ryoku/HiddenSettings.js" as Hidden

// A titled cluster. Holding tiles (switches, steppers), its title is a sub-label over them; holding anything else
// (a button group, a field), it is one tile with its title inside (SettingsMaterialPreset.layoutTiles decides).
// Its help is written under the title, never hidden behind a hover.
Item {
    id: root
    property string title: ""
    property string tooltip: ""
    property string settingsTaskSection: ""
    default property alias contentData: sectionContent.data

    readonly property string settingsTileRole: "subsection"
    // Ryoku: a group whose rows are all gone goes with them; `setting` names the option a hand-built one stands for.
    property var setting: ""
    readonly property var ryokuForced: Hidden.pageOf(root.setting)
    readonly property var ryokuHeld: Hidden.scan(sectionContent)
    readonly property var ryoku: root.ryokuForced !== null
        ? ({ page: root.ryokuForced, names: [root.title] })
        : root.ryokuHeld.hidden > 0 && root.ryokuHeld.kept === 0
            ? ({ page: root.ryokuHeld.pages[0] ?? "", pages: root.ryokuHeld.pages, names: root.ryokuHeld.names }) : undefined
    Binding { target: root; property: "visible"; value: false; when: root.ryoku !== undefined }
    property bool tileActive: false
    property bool tileTop: true
    property bool tileBottom: true

    // A menu alone in its tile is a setting row: the name on the left, the menu at the right edge. Full-width menus
    // under their names made whole pages a stack of slabs (Compositor had 19).
    readonly property bool _menuRow: {
        if (!root.tileActive || root.title.length === 0)
            return false
        const kids = sectionContent.visibleChildren
        return kids.length === 1 && kids[0].popup !== undefined && kids[0].textRole !== undefined
    }

    // Choices and menus have no label of their own: this title carries the way back to their factory values.
    readonly property bool hostsSettingReset: true
    readonly property var _resettable: root._collect(sectionContent, 0)
    function _collect(item: Item, depth: int): var {
        const found = []
        for (const child of item.visibleChildren) {
            const role = child.settingsTileRole ?? ""
            if (role === "tile" || role === "subsection") continue
            if (child.resetByTitle === true) found.push(child.factoryState)
            else if (depth < 4 && child.factoryState === undefined) found.push(...root._collect(child, depth + 1))
        }
        return found
    }

    readonly property int _padX: root.tileActive ? SettingsMaterialPreset.tilePaddingX : 0
    readonly property int _padY: root.tileActive ? SettingsMaterialPreset.tilePaddingY : 0

    Layout.fillWidth: true
    // side by side in a row, a short column sat centred beside a tall one: titles line up at the top
    Layout.alignment: Qt.AlignTop
    Layout.topMargin: root.tileActive ? 0 : 8
    implicitWidth: column.implicitWidth + root._padX * 2
    implicitHeight: column.implicitHeight + root._padY * 2

    Rectangle {
        anchors.fill: parent
        visible: root.tileActive
        color: SettingsMaterialPreset.rowColor
        topLeftRadius: root.tileTop ? SettingsMaterialPreset.rowOuterRadius : SettingsMaterialPreset.rowInnerRadius
        topRightRadius: topLeftRadius
        bottomLeftRadius: root.tileBottom ? SettingsMaterialPreset.rowOuterRadius : SettingsMaterialPreset.rowInnerRadius
        bottomRightRadius: bottomLeftRadius
    }

    GridLayout {
        id: column
        anchors {
            fill: parent
            leftMargin: root._padX
            rightMargin: root._padX
            topMargin: root._padY
            bottomMargin: root._padY
        }
        columns: root._menuRow ? 2 : 1
        columnSpacing: SettingsMaterialPreset.tilePaddingX
        rowSpacing: root.tileActive ? 12 : SettingsMaterialPreset.rowGap

        ColumnLayout {
            readonly property string settingsTileRole: "caption"
            visible: root.title.length > 0 || titleReset.shown
            Layout.fillWidth: true
            // as a sub-label it lines up with the text inside the tiles below it
            Layout.leftMargin: root.tileActive ? 0 : SettingsMaterialPreset.tilePaddingX
            Layout.rightMargin: root.tileActive ? 0 : SettingsMaterialPreset.tilePaddingX
            Layout.bottomMargin: root.tileActive ? 0 : 6
            spacing: 2

            RowLayout {
                Layout.fillWidth: true
                spacing: SettingsMaterialPreset.tilePaddingX
                ContentSubsectionLabel {
                    Layout.fillWidth: true
                    Layout.leftMargin: 0
                    text: root.title
                    wrapMode: Text.Wrap
                    font.pixelSize: root.tileActive ? SettingsMaterialPreset.labelSize : SettingsMaterialPreset.supportingSize
                    font.weight: root.tileActive ? Font.Normal : Font.Medium
                    color: root.tileActive ? SettingsMaterialPreset.labelColor : SettingsMaterialPreset.supportingColor
                }
                SettingResetMark {
                    id: titleReset
                    // a one-line title keeps its height
                    Layout.topMargin: -4
                    Layout.bottomMargin: -4
                    states: root._resettable
                }
            }
            StyledText {
                visible: root.tooltip.length > 0
                Layout.fillWidth: true
                text: root.tooltip
                wrapMode: Text.Wrap
                font.pixelSize: SettingsMaterialPreset.supportingSize
                color: SettingsMaterialPreset.supportingColor
            }
        }
        ColumnLayout {
            id: sectionContent
            Layout.fillWidth: !root._menuRow
            Layout.preferredWidth: root._menuRow ? Math.round(240 * Appearance.fontSizeScale) : -1
            Layout.alignment: Qt.AlignVCenter
            spacing: SettingsMaterialPreset.rowGap
        }
    }
}
