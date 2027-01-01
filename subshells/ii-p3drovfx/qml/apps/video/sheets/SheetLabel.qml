import QtQuick
import QtQuick.Layouts
import "../../../modules/common/video"
import "../../../modules/common/widgets"

/** Quiet heading of a group of controls. The inset keeps it clear of the body's rounded corners. */
StyledText {
    Layout.leftMargin: 8
    Layout.topMargin: 6
    font.family: VideoStyle.family
    font.pixelSize: 12
    font.variableAxes: VideoStyle.axesStrong
    color: VideoStyle.colSubtext
}
