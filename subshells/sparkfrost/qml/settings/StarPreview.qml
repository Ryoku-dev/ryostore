import QtQuick
import "../bar"
import "../common"

// The Terminal star and the workspaces up close and live: every change in
// the sections below shows here at once. Hover the star or click it to see
// its effects (here a click does not open the Terminal menu); the workspaces
// are your real ones, only shown.
Item {
    id: root

    width: parent ? parent.width : 600
    implicitHeight: 136

    Rectangle {
        anchors.fill: parent
        anchors.leftMargin: 18
        anchors.rightMargin: 18
        anchors.topMargin: 6
        anchors.bottomMargin: 10
        radius: Theme.rBtn
        color: Theme.alpha(Theme.deepest, 0.72)
        border.width: 1
        border.color: Theme.hairline
        clip: true

        Item {
            id: stage
            anchors.centerIn: parent
            width: row.width
            height: 54
            scale: Math.min(2, (parent.width - 24) / Math.max(1, row.width))

            Item {
                id: row
                width: star.width + 8 + ws.width
                height: 54

                StarButton {
                    id: star
                    preview: true
                    y: 24 - height / 2
                }
                Workspaces {
                    id: ws
                    // The page scrolls over it, and a click must not take you away.
                    enabled: false
                    x: star.width + 8
                    y: ws.tabs ? 24 - height / 2 : 24 - ws.lineY
                    look: Settings.o.barStyle === "band" ? "tabs" : "stars"
                    markerY: 50 - y
                }
            }
        }
    }
}
