import QtQuick
import "../../../modules/common/widgets"
import ".."

MusicButton {
    id: root
    kind: "dashed"

    DashedBorder {
        anchors.fill: parent
        color: MusicStyle.colOutline
        borderWidth: MusicStyle.dashedBorderWidth
        dashLength: MusicStyle.dashedDashLength
        gapLength: MusicStyle.dashedGapLength
        radius: root.buttonEffectiveRadius
    }
}
