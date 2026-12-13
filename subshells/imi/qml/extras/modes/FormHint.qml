import "../../shared/common"
import "../../shared/common/widgets"
import "../../shared/clock"
import QtQuick
import QtQuick.Layouts

/** Explanatory line under a control in a condition or action form. */
StyledText {
    Layout.fillWidth: true
    wrapMode: Text.Wrap
    font.pixelSize: ClockStyle.textSmall
    color: ClockStyle.colSubtext
}
