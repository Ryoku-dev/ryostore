import QtQuick
import "../../monitor"
import "../../monitor/components"

/// A small heading over a group.
MText {
    size: 12
    leading: 16
    leftPadding: 4
    axes: MonitorStyle.axesStrong
    color: MonitorStyle.sub
    font.capitalization: Font.AllUppercase
    font.letterSpacing: 0.2
}
