pragma ComponentBehavior: Bound
import QtQuick
import "../../../../.."
import "../../../../../services"
import "../../../../common"
import "../../../../common/widgets"

BatteryRing {
    required property var host
    diameter: host.diameter
    glyphColor: host.colText
    percent: EarbudsControlService.glancePercent
    glyph: "headphones"
}
