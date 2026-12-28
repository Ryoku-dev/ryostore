pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.modules.nihil.style

// A choice of a few, in pills that wrap: the words stay whole in every language. Options are [value, label, glyph].
Flow {
    id: chips
    property var options: []
    property var current
    signal picked(var value)
    spacing: NihilStyle.s(6)
    Repeater {
        model: chips.options
        delegate: Rectangle {
            id: chip
            required property var modelData
            readonly property bool chosen: chips.current === chip.modelData[0]
            readonly property string glyph: chip.modelData[2] ?? ""
            width: row.implicitWidth + NihilStyle.s(24)
            height: NihilStyle.s(30)
            radius: height / 2
            color: chip.chosen ? NihilStyle.accent : chipArea.containsMouse ? NihilStyle.fillHover : NihilStyle.fill
            Behavior on color { ColorAnimation { duration: NihilStyle.durationShort } }
            Row {
                id: row
                anchors.centerIn: parent
                spacing: NihilStyle.s(6)
                NIcon {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: chip.glyph.length > 0
                    text: chip.glyph
                    size: NihilStyle.s(16)
                    color: word.color
                }
                NText {
                    id: word
                    anchors.verticalCenter: parent.verticalCenter
                    text: Translation.tr(chip.modelData[1])
                    font.pixelSize: NihilStyle.textSmall
                    font.weight: Font.Medium
                    color: chip.chosen ? NihilStyle.accentText : NihilStyle.text
                }
            }
            MouseArea {
                id: chipArea
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                Accessible.role: Accessible.RadioButton
                Accessible.name: word.text
                Accessible.checked: chip.chosen
                onClicked: chips.picked(chip.modelData[0])
            }
        }
    }
}
