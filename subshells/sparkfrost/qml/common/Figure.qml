import QtQuick

// A figure that changes every second (5% → 15%, 1.2 MB/s → 12.4 MB/s). It
// keeps the widest width it had lately, so the bar around it does not move
// and lay itself out again at every change, as Ryoku's own bars do ("readings
// hold their widest usual width"). Txt's digits are already tabular, so most
// changes keep the width anyway; the held width lets go every five minutes.
Txt {
    id: root

    property real widest: 0

    width: Math.max(root.implicitWidth, root.widest)
    // Another size is another width.
    readonly property int px: root.font.pixelSize
    onPxChanged: root.widest = 0
    onImplicitWidthChanged: {
        if (root.implicitWidth > root.widest)
            root.widest = root.implicitWidth;
    }

    Timer {
        interval: 300000
        repeat: true
        running: root.visible
        onTriggered: root.widest = root.implicitWidth
    }
}
