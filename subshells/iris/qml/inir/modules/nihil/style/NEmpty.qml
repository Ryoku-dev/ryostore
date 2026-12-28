pragma ComponentBehavior: Bound
import QtQuick
import inir.modules.common

Column {
    id: root

    property string icon: ""
    property string title: ""
    property string note: ""
    property bool compact: false
    readonly property bool illustrated: Config.options?.nihil?.look?.illustratedEmptyStates ?? false

    width: NihilStyle.s(340)
    spacing: NihilStyle.s(6)

    Loader {
        anchors.horizontalCenter: parent.horizontalCenter
        active: root.visible && root.icon.length > 0
        visible: active
        width: Math.min(root.width, height * 1.5)
        height: NihilStyle.s(root.illustrated ? (root.compact ? 42 : 84) : (root.compact ? 24 : 32))
        sourceComponent: root.illustrated ? artwork : plain
    }
    Component {
        id: plain
        Item {
            NIcon {
                anchors.centerIn: parent
                text: root.icon
                size: Math.min(parent.width, parent.height)
                color: NihilStyle.textSecondary
            }
        }
    }
    Component {
        id: artwork
        NLight {
            centre: Qt.point(0.5, 0.5)
            reach: 0.8
            paper: !NihilStyle.dark
            icon: root.icon
        }
    }
    NText {
        width: parent.width
        horizontalAlignment: Text.AlignHCenter
        text: root.title
        wrapMode: Text.Wrap
        font.pixelSize: NihilStyle.textLarge
        font.weight: Font.Medium
    }
    NText {
        width: parent.width
        visible: root.note.length > 0
        horizontalAlignment: Text.AlignHCenter
        text: root.note
        font.pixelSize: NihilStyle.textSmall
        color: NihilStyle.textSecondary
        wrapMode: Text.Wrap
        maximumLineCount: 2
    }
}
