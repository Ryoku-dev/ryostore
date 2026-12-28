pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import inir.services
import inir.modules.common
import inir.modules.common.functions
import inir.modules.common.widgets
import inir.modules.ii.kit

Item {
    id: root

    property string currentValue: "material"
    signal selected(string value)
    /// The looks and their names alone, for a page that has more to show (Home).
    property bool compact: false

    readonly property var styles: StyleChoices.styles
    readonly property real gap: 10
    readonly property int columns: root.width >= 5 * (root.compact ? 118 : 148) + 4 * root.gap ? 5 : Math.max(2, Math.min(4, Math.floor((root.width + root.gap) / (150 + root.gap))))
    readonly property real cardWidth: Math.floor((root.width - root.gap * (root.columns - 1)) / root.columns)

    Layout.fillWidth: true
    implicitHeight: grid.implicitHeight

    property int settingsSearchOptionId: -1
    function focusFromSettingsSearch() { root.forceActiveFocus() }

    // One Tab stop, on the chosen one; the arrows walk the looks.
    readonly property int at: root.styles.findIndex(style => style.value === root.currentValue)
    function step(by: int): void {
        const next = root.styles[root.at + by]
        if (next) root.selected(next.value)
    }
    activeFocusOnTab: true
    Accessible.role: Accessible.Grouping
    Accessible.name: Translation.tr("Global Style")
    Keys.onLeftPressed: root.step(-1)
    Keys.onRightPressed: root.step(1)
    Keys.onUpPressed: event => { if (root.at >= root.columns) root.step(-root.columns); else event.accepted = false }
    Keys.onDownPressed: event => { if (root.at + root.columns < root.styles.length) root.step(root.columns); else event.accepted = false }
    Component.onCompleted: {
        if (root.compact || typeof SettingsSearchRegistry === "undefined" || !SettingsSearchRegistry.dynamicRegistrationEnabled)
            return
        let page = null
        for (let p = root.parent; p && !page; p = p.parent)
            if (p.hasOwnProperty("settingsPageIndex")) page = p
        const names = root.styles.map(style => String(style.name).toLowerCase())
        root.settingsSearchOptionId = SettingsSearchRegistry.registerOption({
            control: root,
            pageIndex: page?.settingsPageIndex ?? -1,
            pageName: page?.settingsPageName ?? "",
            section: Translation.tr("Global Style"),
            label: Translation.tr("Global Style"),
            description: names.join(", "),
            keywords: names
        })
    }
    Component.onDestruction: if (typeof SettingsSearchRegistry !== "undefined") SettingsSearchRegistry.unregisterControl(root)

    GridLayout {
        id: grid
        width: root.width
        columns: root.columns
        columnSpacing: root.gap
        rowSpacing: root.gap

        Repeater {
            model: root.styles
            delegate: RippleButton {
                id: card
                required property var modelData
                required property int index
                readonly property bool chosen: root.currentValue === card.modelData.value
                readonly property bool broad: (root.columns === 3 || root.columns === 4) && (card.index === 0 || card.index === root.styles.length - 1)
                readonly property color ink: "#f6f6f8"
                Layout.columnSpan: card.broad ? 2 : 1
                Layout.preferredWidth: card.broad ? 2 * root.cardWidth + root.gap : root.cardWidth
                Layout.preferredHeight: root.compact ? 122 : 180
                focusPolicy: Qt.NoFocus
                focusRingShown: root.activeFocus && card.chosen
                buttonRadius: Appearance.rounding.normal
                colBackground: "#050507"
                colBackgroundHover: "#101014"
                colRipple: ColorUtils.applyAlpha(card.ink, 0.12)
                Accessible.role: Accessible.RadioButton
                Accessible.name: card.modelData.name
                Accessible.checked: card.chosen
                Accessible.description: card.modelData.line
                onClicked: root.selected(card.modelData.value)

                contentItem: Item {
                    anchors.fill: parent
                    StyleArt {
                        style: card.modelData.value
                        radius: card.buttonRadius
                        inset: 14
                        head: root.compact ? 46 : 82
                    }
                    ColumnLayout {
                        anchors { left: parent.left; right: parent.right; top: parent.top; margins: 14 }
                        spacing: 2
                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 6
                            StyledText {
                                Layout.fillWidth: true
                                text: card.modelData.name
                                elide: Text.ElideRight
                                font.pixelSize: root.compact ? Appearance.font.pixelSize.normal : Appearance.font.pixelSize.large
                                font.weight: Font.DemiBold
                                color: card.ink
                            }
                            Rectangle {
                                visible: card.chosen
                                implicitWidth: 24
                                implicitHeight: 24
                                radius: 12
                                color: Appearance.colors.colPrimary
                                MaterialSymbol {
                                    anchors.centerIn: parent
                                    text: "check"
                                    iconSize: 16
                                    color: Appearance.colors.colOnPrimary
                                }
                            }
                        }
                        StyledText {
                            visible: !root.compact
                            Layout.fillWidth: true
                            text: card.modelData.line
                            wrapMode: Text.WordWrap
                            maximumLineCount: 2
                            elide: Text.ElideRight
                            font.pixelSize: Appearance.font.pixelSize.smaller
                            color: "#a3a3ad"
                        }
                    }
                }
            }
        }
    }
}
