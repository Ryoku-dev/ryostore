import QtQuick
import QtQuick.Layouts
import "../../.."
import "../../../services"
import "../../common"
import "../../common/models"
import "../../common/widgets"
import Quickshell.Io
import Quickshell.Wayland
import "../../../compat/hyprland"

Loader {
    id: root
    property color contentColor: Appearance.colors.colOnLayer0
    property bool contentColorOverridden: false
    property bool vertical: false
    property color color: Appearance.colors.colOnSurfaceVariant

    sourceComponent: Item {
        implicitWidth: root.vertical ? null : rowLayout.implicitWidth + 8
        implicitHeight: root.vertical ? rowLayout.implicitHeight + 6 : null

        RowLayout {
            id: rowLayout
            anchors.centerIn: parent
            spacing: 5

            StyledText {
                id: layoutCodeText
                horizontalAlignment: Text.AlignHCenter
                text: WM.compositor === "niri" ? NiriXkb.currentLayoutCode : HyprlandXkb.currentLayoutCode
                font.pixelSize: Appearance.font.pixelSize.small
                color: root.contentColor
                animateChange: true
            }
        }
    }
}