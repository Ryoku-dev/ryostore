pragma ComponentBehavior: Bound

import QtQuick
import "../common"
import "../services"

// The timers and alarms that are set, each with its ×, and a line to write a
// new one in the words the launcher knows.
Column {
    id: root

    spacing: 10
    topPadding: 12
    bottomPadding: 12

    readonly property var draft: Alarms.read(field.text)
    function put() {
        if (!root.draft)
            return;
        Alarms.add(root.draft);
        field.clear();
    }

    Row {
        spacing: 10

        Field {
            id: field
            width: root.width - go.width - 10
            placeholderText: I18n.t("alHint")
            onAccepted: root.put()
        }
        Btn {
            ends: false
            id: go
            text: I18n.t("alAdd")
            icon: "alarm"
            enabledState: root.draft !== null
            onClicked: root.put()
        }
    }
    Txt {
        width: root.width
        visible: text !== ""
        text: root.draft ? Alarms.titleOf(root.draft) + "  ·  " + Alarms.detailOf(Object.assign({}, root.draft, {
            at: root.draft.at ?? Date.now() + root.draft.span * 1000
        })) : field.text.trim().length > 3 ? I18n.t("alBad") : Alarms.count === 0 ? I18n.t("alNone") : ""
        font.pixelSize: 12
        color: root.draft ? Theme.gold : Theme.text3
        wrapMode: Text.Wrap
    }

    Repeater {
        model: Alarms.list

        delegate: Rectangle {
            id: line
            required property var modelData
            width: root.width
            height: 46
            radius: Theme.rBtn
            color: Theme.alpha(Theme.raised, hover.hovered ? 0.9 : 0.55)
            border.width: 1
            border.color: hover.hovered ? Theme.gold : Theme.hairline

            HoverHandler {
                id: hover
            }
            Icon {
                x: 14
                anchors.verticalCenter: parent.verticalCenter
                name: "alarm"
                size: 18
                color: Theme.gold
            }
            Column {
                x: 44
                width: parent.width - 44 - 46
                anchors.verticalCenter: parent.verticalCenter

                Txt {
                    width: parent.width
                    text: Alarms.titleOf(line.modelData)
                    font.pixelSize: 13
                    weight: Font.Medium
                    elide: Text.ElideRight
                }
                Txt {
                    width: parent.width
                    text: Alarms.detailOf(line.modelData)
                    font.pixelSize: 11
                    color: Theme.text3
                    elide: Text.ElideRight
                }
            }
            IconBtn {
                anchors.right: parent.right
                anchors.rightMargin: 8
                anchors.verticalCenter: parent.verticalCenter
                implicitWidth: 28
                implicitHeight: 28
                icon: "x"
                iconSize: 14
                label: I18n.t("alDrop")
                onClicked: Alarms.drop(line.modelData.id)
            }
        }
    }
}
