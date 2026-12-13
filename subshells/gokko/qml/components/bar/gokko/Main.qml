import QtQuick
import gokko

// MacShell's menu bar. MacBar draws it on every output, so the entry only
// counts itself in; Runtime switches the bar strip on while it is here.
Item {
    property var modelData

    width: 0
    height: 0
    Component.onCompleted: Runtime.barUsers++
    Component.onDestruction: Qt.callLater(function() {
        Runtime.barUsers--;
    })
}
