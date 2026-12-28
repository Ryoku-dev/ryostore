import QtQuick
import inir.services
import inir.modules.iris.style
import inir.modules.iris.widgets

// The week as seven letters, today's on a disc.
Item {
    id: root
    required property var leaf
    property var today: new Date()
    readonly property int first: IrisStyle.weekStart
    readonly property real disc: leaf.face.dp(26)
    implicitHeight: root.disc
    Repeater {
        model: 7
        Item {
            id: day
            required property int index
            readonly property int weekday: (root.first + day.index) % 7
            readonly property bool now: day.weekday === root.today.getDay()
            width: root.disc
            height: root.disc
            x: Math.round(day.index * (root.width - root.disc) / 6)
            Rectangle { anchors.fill: parent; radius: width / 2; visible: day.now; color: root.leaf.ink }
            FaceText {
                anchors.centerIn: parent
                face: root.leaf.face
                text: Translation.locale.dayName(day.weekday, Locale.NarrowFormat)
                size: 12
                weight: Font.DemiBold
                color: day.now ? root.leaf.knock : root.leaf.ink2
            }
        }
    }
}
