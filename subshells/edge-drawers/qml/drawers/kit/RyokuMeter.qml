import QtQuick
import Lithic

// How full something is, as Ryoku draws it: a blade in Lithic, with a scale of
// quarters under it, and the bar of the other styles in theirs.
Item {
    id: gauge
    required property real part
    required property bool high
    readonly property bool ruled: Theme.ryoku.ruled

    Blade {
        id: blade
        width: parent.width
        height: 5
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: gauge.ruled ? -2 : 0
        fraction: gauge.part
        fill: gauge.high ? Lithic.amber : Lithic.sel
        track: Lithic.paint("progressRest")
    }
    Repeater {
        model: gauge.ruled ? 5 : 0
        Rectangle {
            required property int index
            x: Math.round(index * (gauge.width - 1) / 4)
            anchors.top: blade.bottom
            anchors.topMargin: 2
            width: 1
            height: index % 2 ? 2 : 4
            color: Lithic.fg3
        }
    }
}
