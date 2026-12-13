import "../.."
import "../../shared/services"
import "../../shared/common"
import "../../shared/common/widgets"
import "../../shared/common/functions"
import QtQuick
import Quickshell
import Quickshell.Wayland

FullscreenPolkitWindow {
    id: root
    contentComponent: Component {
        PolkitContent {}
    }
}
