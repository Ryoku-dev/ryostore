import QtQuick
import inir.services
import inir.modules.iris.prism.core

// A folded choice laid out in place under its row: every option a key with its name printed on it, the chosen one
// solid (`.claude/ref/language`: the keycaps collage).
Flow {
    id: root
    property var choices: []
    property var current
    property bool multiple: false
    signal picked(var value)
    spacing: PrismTheme.dp(6)

    function step(from: int, by: int): void {
        const to = from + by
        if (to < 0 || to >= root.choices.length) return
        chips.itemAt(to)?.forceActiveFocus(Qt.TabFocusReason)
    }

    Repeater {
        id: chips
        model: root.choices
        delegate: Item {
            id: chip
            required property var modelData
            required property int index
            readonly property bool chosen: root.multiple
                ? Array.from(root.current ?? []).some(value => JSON.stringify(value) === JSON.stringify(modelData.value))
                : JSON.stringify(modelData.value) === JSON.stringify(root.current)
            implicitWidth: Math.min(root.width > 0 ? root.width : Number.POSITIVE_INFINITY,
                label.implicitWidth + PrismTheme.dp(28))
            implicitHeight: Math.max(PrismTheme.dp(32), label.implicitHeight + PrismTheme.dp(12))
            activeFocusOnTab: true
            Accessible.role: root.multiple ? Accessible.CheckBox : Accessible.RadioButton
            Accessible.name: label.text
            Accessible.checked: chip.chosen
            Keys.onSpacePressed: root.picked(chip.modelData.value)
            Keys.onReturnPressed: root.picked(chip.modelData.value)
            Keys.onLeftPressed: root.step(chip.index, -1)
            Keys.onRightPressed: root.step(chip.index, 1)
            PrismKey {
                anchors.fill: parent
                face: chip.chosen ? PrismTheme.solid : PrismTheme.keyQuiet
                hovered: area.containsMouse
                down: area.pressed
                PrismText {
                    id: label
                    anchors.centerIn: parent
                    width: Math.min(implicitWidth, Math.max(1, chip.width - PrismTheme.dp(28)))
                    wrapMode: Text.Wrap
                    maximumLineCount: undefined
                    elide: Text.ElideNone
                    horizontalAlignment: Text.AlignHCenter
                    text: Translation.tr(chip.modelData.label)
                    font.pixelSize: PrismTheme.small
                    font.weight: Font.DemiBold
                    color: chip.chosen ? PrismTheme.inkSolid : PrismTheme.ink
                }
            }
            Rectangle {
                visible: chip.activeFocus
                anchors.fill: parent
                radius: height / 2
                color: "transparent"
                border.width: PrismTheme.dp(2)
                border.color: PrismTheme.accent
            }
            MouseArea {
                id: area
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.picked(chip.modelData.value)
            }
        }
    }
}
