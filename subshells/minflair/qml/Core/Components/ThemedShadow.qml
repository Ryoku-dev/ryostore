import QtQuick
import QtQuick.Effects
import ".."
import "../Services"

RectangularShadow {
    id: root

    property bool active: true

    visible: active && HyprlandService.hyprShadow && !DisplayProfileService.gameModeActive && (SystemInfoService.powerProfile !== "power-saver")
    blur: HyprlandService.hyprShadowRange
    spread: HyprlandService.hyprShadowRenderPower
    color: Theme.shadow
}
