import QtQuick
import inir.services
import inir.modules.iris.style
import inir.modules.iris.widgets

// The month in small: its days in their weeks, today on a disc, the days gone by a step quieter.
Item {
    id: root
    required property var leaf
    property var today: new Date()
    readonly property int first: IrisStyle.weekStart
    readonly property int lead: (new Date(root.today.getFullYear(), root.today.getMonth(), 1).getDay() - root.first + 7) % 7
    readonly property int days: new Date(root.today.getFullYear(), root.today.getMonth() + 1, 0).getDate()
    readonly property int rows: Math.ceil((root.lead + root.days) / 7) + 1
    readonly property real rowH: root.height / root.rows
    readonly property real colW: root.width / 7
    property real size: 11
    Repeater {
        model: root.rows * 7
        Item {
            id: cell
            required property int index
            readonly property bool head: cell.index < 7
            readonly property int day: cell.index - 7 - root.lead + 1
            readonly property bool now: !cell.head && cell.day === root.today.getDate()
            x: Math.round(cell.index % 7 * root.colW)
            y: Math.round(Math.floor(cell.index / 7) * root.rowH)
            width: Math.round(root.colW)
            height: Math.round(root.rowH)
            visible: cell.head || cell.day >= 1 && cell.day <= root.days
            Rectangle { anchors.centerIn: parent; width: Math.min(root.leaf.face.dp(30), Math.round(Math.max(root.rowH, root.colW * 0.86))); height: width; radius: width / 2; visible: cell.now; color: root.leaf.ink }
            FaceText {
                anchors.centerIn: parent
                face: root.leaf.face
                text: cell.head ? Translation.locale.dayName((root.first + cell.index) % 7, Locale.NarrowFormat) : cell.day
                size: root.size
                weight: cell.now ? Font.Bold : Font.DemiBold
                font.features: ({ "tnum": 1 })
                color: cell.now ? root.leaf.knock : cell.head ? root.leaf.ink3 : cell.day < root.today.getDate() ? root.leaf.ink2 : root.leaf.ink
            }
        }
    }
}
