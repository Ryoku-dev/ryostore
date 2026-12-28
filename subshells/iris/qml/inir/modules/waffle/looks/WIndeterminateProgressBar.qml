import QtQuick
import Qt5Compat.GraphicalEffects
import inir
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.waffle.looks

StyledIndeterminateProgressBar {
    id: progressBar
    implicitHeight: 3
    background: null
    layer.enabled: true
    layer.effect: OpacityMask {
        maskSource: Rectangle {
            width: progressBar.width
            height: progressBar.height
            radius: progressBar.height / 2
        }
    }
}
