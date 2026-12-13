import QtQuick
import Quickshell
import "../../../services"
import "../../../modules/tansu/launcher"
import "../../../modules/tansu/phone"

// Hub preview of the Tansu Phone launcher: a small, inert phone app drawer.
Item {
    id: root
    implicitWidth: 720
    implicitHeight: 250
    clip: true
    AppSource { id: apps }
    PhoneBody {
        id: phone
        scale: 0.18
        transformOrigin: Item.TopLeft
        renderScale: 0.18
        x: (root.width - implicitWidth * scale) / 2
        y: (root.height - implicitHeight * scale) / 2
        yaw: 16
        pitch: 6
        LauncherFace {
            x: -phone.screenInset
            y: -phone.screenInset
            enabled: false
            source: apps
            visibleReach: phone.faceHeight
            visibleBottom: phone.faceHeight
        }
    }
}
