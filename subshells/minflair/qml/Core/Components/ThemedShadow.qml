import QtQuick
import QtQuick.Effects
import ".."
import "../Services"

RectangularShadow {
    id: root

    property bool active: true

    visible: active && CompositorService.shellShadow && !DisplayProfileService.gameModeActive && (SystemInfoService.powerProfile !== "power-saver")
    blur: CompositorService.shellShadowRange
    spread: CompositorService.shellShadowSpread
    color: Theme.shadow
}
