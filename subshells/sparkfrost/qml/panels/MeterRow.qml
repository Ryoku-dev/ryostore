import QtQuick
import "../common"

// One row of a meter list: name and figure on a line, the bar under them,
// and the limit in muted text. A hot reading adds an icon and a word.
Column {
    id: root

    property string label: ""
    property string value: ""
    property string note: ""
    property real ratio: 0
    property int level: 0
    // The word beside a hot reading; off where there is no room for it.
    property bool words: true

    spacing: Theme.s2
    Accessible.role: Accessible.ProgressBar
    Accessible.name: root.label + " " + root.value

    Item {
        width: parent.width
        height: 20

        Txt {
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - figure.width - Theme.s3
            text: root.label
        }
        Row {
            id: figure
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            spacing: Theme.s1

            Icon {
                visible: root.level > 0
                anchors.verticalCenter: parent.verticalCenter
                name: root.level === 2 ? "flame" : "warning"
                size: 14
                color: Theme.severityColor(root.level)
            }
            Txt {
                visible: root.level > 0 && root.words
                anchors.verticalCenter: parent.verticalCenter
                text: I18n.t(root.level === 2 ? "critical" : "warm")
                font.pixelSize: Theme.fsMeta
                color: Theme.severityColor(root.level)
            }
            Item {
                visible: root.level > 0
                width: Theme.s1
                height: 1
            }
            Txt {
                anchors.verticalCenter: parent.verticalCenter
                text: root.value
                mono: true
            }
        }
    }

    Meter {
        width: parent.width
        ratio: root.ratio
        level: root.level
    }

    Txt {
        visible: root.note !== ""
        width: parent.width
        horizontalAlignment: Text.AlignRight
        text: root.note
        mono: true
        color: Theme.text3
    }
}
