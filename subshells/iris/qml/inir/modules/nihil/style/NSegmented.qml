pragma ComponentBehavior: Bound

import QtQuick
import inir.services

// One choice of a few. Also the shell's segmented control (part control.segmented): `options` is
// [{ value, label, glyph }], `picked` asks for the change.
Rectangle {
    id: root

    property var options: []
    property var current
    property string accessibleName: ""
    signal picked(var value)

    readonly property int at: root.options.findIndex(option => option.value === root.current)
    readonly property real preferredInset: NihilStyle.s(3)
    readonly property real inset: Math.min(preferredInset, width / 4, height / 4)
    readonly property real slot: Math.max(0, (root.width - root.inset * 2) / Math.max(1, root.options.length))

    // Each slot as wide as the longest word needs, so no choice is cut short.
    readonly property bool glyphs: root.options.some(option => String(option?.glyph ?? "").length > 0)
    readonly property real widest: measure.implicitWidth + (root.glyphs ? NihilStyle.s(20) : 0)
    implicitWidth: Math.max(NihilStyle.s(72), root.widest + NihilStyle.s(28)) * root.options.length + root.preferredInset * 2
    implicitHeight: NihilStyle.s(34)
    radius: Math.min(width, height) / 2
    opacity: root.enabled ? 1 : 0.46
    color: NihilStyle.fillHover

    activeFocusOnTab: true
    Accessible.role: Accessible.List
    Accessible.name: root.accessibleName
    function step(by: int): void {
        if (!root.options.length) return
        const next = NihilStyle.clamp(root.at + by, 0, root.options.length - 1)
        if (next !== root.at) root.picked(root.options[next].value)
    }
    Keys.onLeftPressed: root.step(-1)
    Keys.onRightPressed: root.step(1)

    Column {
        id: measure
        opacity: 0
        enabled: false
        Repeater {
            model: root.options
            NText {
                required property var modelData
                text: Translation.tr(String(modelData?.label ?? ""))
                font.pixelSize: NihilStyle.textSmall
                font.weight: Font.DemiBold
            }
        }
    }

    Rectangle {
        visible: root.at >= 0
        property real position: root.inset + root.slot * Math.max(0, root.at)
        x: Math.max(root.inset, Math.min(root.width - width - root.inset, position))
        y: root.inset
        width: root.slot
        height: root.height - root.inset * 2
        radius: Math.max(0, Math.min(root.radius - root.inset, width / 2, height / 2))
        color: NihilStyle.accent
        Behavior on position { NumberAnimation { duration: NihilStyle.durationMedium; easing.type: Easing.OutCubic } }
    }

    Row {
        x: root.inset
        y: root.inset
        Repeater {
            model: root.options
            MouseArea {
                id: segment
                required property var modelData
                required property int index
                readonly property bool chosen: root.at === segment.index
                readonly property string glyph: String(segment.modelData?.glyph ?? "")
                width: root.slot
                height: root.height - root.inset * 2
                hoverEnabled: root.enabled
                cursorShape: Qt.PointingHandCursor
                Accessible.role: Accessible.RadioButton
                Accessible.name: word.text
                Accessible.checked: segment.chosen
                onClicked: root.picked(segment.modelData.value)
                Row {
                    anchors.centerIn: parent
                    spacing: NihilStyle.s(5)
                    NIcon {
                        anchors.verticalCenter: parent.verticalCenter
                        visible: segment.glyph.length > 0
                        text: segment.glyph
                        size: NihilStyle.s(15)
                        color: word.color
                    }
                    NText {
                        id: word
                        anchors.verticalCenter: parent.verticalCenter
                        width: Math.max(0, Math.min(implicitWidth, segment.width - NihilStyle.s(segment.glyph.length > 0 ? 28 : 8)))
                        text: Translation.tr(String(segment.modelData?.label ?? ""))
                        font.pixelSize: NihilStyle.textSmall
                        color: segment.chosen ? NihilStyle.accentText : segment.containsMouse ? NihilStyle.text : NihilStyle.textSecondary
                        font.weight: segment.chosen ? Font.DemiBold : Font.Medium
                    }
                }
            }
        }
    }
    NFocusRing {}
}
