import QtQuick
import inir.modules.nihil.style

// What names a part of a panel: the title, what it counts beside it, and its keys at the end.
Item {
    id: root

    property string title: ""
    property string note: ""
    property real size: NihilStyle.s(20)
    default property alias keys: holder.data

    implicitWidth: NihilStyle.s(280)
    implicitHeight: NihilStyle.s(32)

    NDisplay {
        id: title
        anchors.verticalCenter: parent.verticalCenter
        width: Math.min(implicitWidth, root.width - holder.width - NihilStyle.s(8))
        size: root.size
        font.weight: Font.Normal
        text: root.title
    }
    NText {
        anchors.left: title.right
        anchors.leftMargin: NihilStyle.s(8)
        anchors.right: holder.left
        anchors.rightMargin: NihilStyle.s(8)
        anchors.baseline: title.baseline
        text: root.note
        font.pixelSize: NihilStyle.textSmall
        color: NihilStyle.textSecondary
    }
    Row {
        id: holder
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        spacing: NihilStyle.s(2)
    }
}
