import QtQuick
import QtQuick.Controls
import Quickshell
import inir.modules.common
import inir.modules.common.functions
import inir.modules.waffle.looks

Button {
    id: root
    WFocusVisual { shown: root.visualFocus; radius: root.radius }

    implicitHeight: 36

    property color colBackground: ColorUtils.transparentize(Looks.colors.bg1)
    property color colBackgroundHover: Looks.colors.interactiveSurfaceHover
    property color colBackgroundActive: Looks.colors.interactiveSurfaceActive
    property color color
    property color colForeground: Looks.colors.fg
    color: {
        if (!root.enabled) return colBackground;
        if (root.down) {
            return root.colBackgroundActive
        } else if ((root.hovered && !root.down) || root.checked) {
            return root.colBackgroundHover
        } else {
            return root.colBackground
        }
    }
    property alias radius: background.radius
    property alias outline: background.border

    background: Rectangle {
        id: background
        radius: Lattice.radiusControl
        color: root.color
        border.width: 0
        border.color: Looks.colors.tooltipBorder
        
        // Subtle scale on press for tactile feedback
        scale: 1
        
        Behavior on color {
            ColorAnimation {
                duration: Looks.transition.enabled ? Looks.transition.duration.normal : 0
                easing.type: Easing.OutQuad
            }
        }
        Behavior on scale {
            NumberAnimation {
                duration: Looks.transition.enabled ? Looks.transition.duration.fast : 0
                easing.type: Easing.OutQuad
            }
        }
    }
}
