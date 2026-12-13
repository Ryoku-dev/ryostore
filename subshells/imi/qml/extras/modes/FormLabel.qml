import "../../shared/common"
import "../../shared/common/widgets"
import "../../shared/clock"
import QtQuick
import QtQuick.Layouts

/** Label beside a control in a condition or action form. */
StyledText {
    font.pixelSize: ClockStyle.textNormal
    font.weight: Font.Medium
    color: ClockStyle.colOnSurface
}
