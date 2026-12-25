import QtQuick
import Quickshell
import Quickshell.Wayland
import "../../config"
import "../../services"

// qmllint disable uncreatable-type
PanelWindow {
    // qmllint enable uncreatable-type

    enum AnimType {
        NoAnim,
        Fade
    }

    required property string name
    property int animType: StyledWindow.Fade

    WlrLayershell.namespace: `caelestia-${name}`
    color: "transparent"
}
