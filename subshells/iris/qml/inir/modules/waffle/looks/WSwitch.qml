import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import inir.modules.common
import inir.modules.waffle.looks

// Preserve the Qt Switch API and drag behavior for existing settings.
Switch {
    id: root
    WFocusVisual { shown: root.visualFocus; radius: root.height / 2 }

    implicitWidth: Lattice.space9
    implicitHeight: Lattice.space6
    property color checkedColor: Lattice.accent
    property color uncheckedColor: Lattice.switchOff
    property color borderColor: Lattice.strong
    property color knobOffColor: Lattice.textSecondary

    background: Rectangle {
        radius: height / 2
        color: root.checked ? (root.hovered || root.down ? Qt.tint(root.checkedColor, Lattice.subtleHover) : root.checkedColor)
            : root.down ? Lattice.fillPressed : root.hovered ? Lattice.fillHover : root.uncheckedColor
        border.width: root.checked ? 0 : 1
        border.color: root.borderColor
        Behavior on color { ColorAnimation { duration: Lattice.quick } }
        LDepth {
            fill: root.checkedColor
            visible: opacity > 0
            opacity: root.checked && root.enabled ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: Lattice.quick } }
        }
    }

    indicator: Rectangle {
        readonly property int inset: Lattice.space2
        implicitWidth: root.down ? Lattice.s(17) : implicitHeight
        implicitHeight: root.down || root.hovered ? Lattice.s(14) : Lattice.space4
        radius: height / 2
        color: root.checked ? Lattice.on(root.checkedColor) : root.knobOffColor
        anchors.verticalCenter: parent.verticalCenter
        x: inset + root.visualPosition * (root.width - width - 2 * inset)
            - (!root.checked && !(Config.options?.waffles?.tweaks?.switchHandlePositionFix ?? true) ? 1 : 0)
        Behavior on x { enabled: !root.down; NumberAnimation { duration: Lattice.quick; easing.type: Easing.OutCubic } }
        Behavior on implicitWidth { NumberAnimation { duration: Lattice.quick } }
        Behavior on implicitHeight { NumberAnimation { duration: Lattice.quick } }
    }
}
