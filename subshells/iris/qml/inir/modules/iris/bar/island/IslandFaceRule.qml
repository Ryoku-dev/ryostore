import QtQuick
import inir.modules.iris.style

// The hair between the time and what sits beside it; with a share it fills, as Ledger's does up to an event.
Rectangle {
    id: rule
    required property IslandFace face
    property real share: 0
    property bool gauge: false
    readonly property real thick: rule.gauge ? Math.max(2, Math.round(2 * rule.face.d)) : 1
    readonly property real span: Math.round(rule.face.h * 0.42)
    implicitWidth: rule.face.upright ? rule.span : rule.thick
    implicitHeight: rule.face.upright ? rule.thick : rule.span
    radius: rule.thick / 2
    color: rule.gauge ? IrisStyle.textTertiary : IrisStyle.hairlineStrong
    Rectangle {
        visible: rule.gauge && rule.share > 0
        y: rule.face.upright ? 0 : parent.height - height
        width: rule.face.upright ? Math.round(parent.width * rule.share) : parent.width
        height: rule.face.upright ? parent.height : Math.round(parent.height * rule.share)
        radius: parent.radius
        color: rule.face.mark
        Behavior on width { enabled: IrisStyle.motionEnabled; SmoothedAnimation { duration: IrisStyle.duration(420); velocity: -1 } }
        Behavior on height { enabled: IrisStyle.motionEnabled; SmoothedAnimation { duration: IrisStyle.duration(420); velocity: -1 } }
    }
}
