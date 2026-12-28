pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
import inir.services
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.common.glyph

// What a picture comes apart into under the pointer, each hand shown on the person's own wallpaper: the names alone
// ("Tiles", "Dust") told nothing. Chosen as a theme is, by the tonal card. One Tab stop, the arrows walk it.
Item {
    id: root

    property var setting: ""
    property var currentValue
    signal selected(var value)

    readonly property real gap: 8
    readonly property int columns: root.width >= 6 * 118 ? 6 : root.width >= 3 * 118 ? 3 : 2
    readonly property int at: Math.max(0, Glyph.choices.findIndex(choice => choice.value === root.currentValue))
    function step(by: int): void {
        const next = Glyph.choices[root.at + by]
        if (next) root.selected(next.value)
    }

    // The title over it marks the change and holds the way back (SettingResetMark).
    readonly property bool resetByTitle: true
    readonly property SettingDefault factoryState: SettingDefault {
        setting: root.setting
        describe: value => Glyph.choices.find(choice => choice.value === value)?.name ?? ""
    }

    Layout.fillWidth: true
    implicitHeight: grid.implicitHeight
    activeFocusOnTab: true
    Accessible.role: Accessible.Grouping
    Keys.onLeftPressed: root.step(-1)
    Keys.onRightPressed: root.step(1)
    Keys.onUpPressed: event => { if (root.at >= root.columns) root.step(-root.columns); else event.accepted = false }
    Keys.onDownPressed: event => { if (root.at + root.columns < Glyph.choices.length) root.step(root.columns); else event.accepted = false }

    Image {
        id: whole
        width: grid.cell - 12
        height: Math.round(width * 0.66)
        visible: false
        source: Wallpapers.effectiveWallpaperUrl
        sourceSize.width: 420
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        retainWhileLoading: true
    }

    Grid {
        id: grid
        readonly property real cell: Math.floor((root.width - root.gap * (root.columns - 1)) / root.columns)
        columns: root.columns
        spacing: root.gap
        Repeater {
            model: Glyph.choices
            RippleButton {
                id: card
                required property var modelData
                readonly property bool chosen: root.currentValue === card.modelData.value
                width: grid.cell
                height: whole.height + 44
                focusPolicy: Qt.NoFocus
                focusRingShown: root.activeFocus && card.chosen
                focusRingInward: true
                buttonRadius: Appearance.rounding.normal
                toggled: card.chosen
                colBackground: Appearance.colors.colLayer2
                colBackgroundHover: Appearance.colors.colLayer2Hover
                colBackgroundToggled: Appearance.colors.colSecondaryContainer
                colBackgroundToggledHover: Appearance.colors.colSecondaryContainerHover
                Accessible.role: Accessible.RadioButton
                Accessible.name: card.modelData.name
                Accessible.checked: card.chosen
                onClicked: if (!card.chosen) root.selected(card.modelData.value)

                contentItem: Item {
                    ClippingRectangle {
                        x: 6
                        y: 6
                        width: whole.width
                        height: whole.height
                        radius: Math.max(2, card.buttonRadius - 6)
                        color: Appearance.colors.colLayer3
                        GlyphHand {
                            anchors.fill: parent
                            source: whole
                            value: card.modelData.value
                            tint: Appearance.colors.colPrimary
                        }
                    }
                    StyledText {
                        anchors { left: parent.left; right: parent.right; bottom: parent.bottom; leftMargin: 12; rightMargin: 8 }
                        height: 38
                        verticalAlignment: Text.AlignVCenter
                        text: card.modelData.name
                        elide: Text.ElideRight
                        font.weight: card.chosen ? Font.DemiBold : Font.Normal
                        color: card.chosen ? Appearance.colors.colOnSecondaryContainer : Appearance.colors.colOnLayer2
                    }
                }
                StyledToolTip { text: card.modelData.description }
            }
        }
    }
}
