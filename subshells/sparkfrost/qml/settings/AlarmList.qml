pragma ComponentBehavior: Bound

import QtQuick
import "../common"
import "../services"

// The timers and alarms that are set: a press on an alarm changes it, its
// switch lets it rest. A new one is made here with its days and its sound, or
// written in the words the launcher knows.
Column {
    id: root

    spacing: 10
    topPadding: 12
    bottomPadding: 12

    // 0 none, -1 a new one, else the id of the one being changed.
    property real open: 0
    property var half: null
    onOpenChanged: root.half = null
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
            id: go
            ends: false
            primary: root.draft === null && root.open !== -1
            text: I18n.t(root.draft ? "alAdd" : "alNew")
            icon: root.draft ? "alarm" : "plus"
            onClicked: {
                if (root.draft)
                    root.put();
                else
                    root.open = root.open === -1 ? 0 : -1;
            }
        }
    }
    Txt {
        width: root.width
        visible: text !== ""
        text: root.draft ? Alarms.titleOf(root.draft) + "  ·  " + Alarms.detailOf(Object.assign({}, root.draft, {
            at: root.draft.at ?? Date.now() + root.draft.span * 1000
        })) : field.text.trim().length > 3 ? I18n.t("alBad") : Alarms.count === 0 && root.open === 0 ? I18n.t("alNone") : ""
        font.pixelSize: 13
        color: root.draft ? Theme.gold : Theme.text3
        wrapMode: Text.Wrap
    }
    Loader {
        active: root.open === -1
        visible: active
        width: root.width
        sourceComponent: AlarmEdit {
            onDone: root.open = 0
        }
    }

    Repeater {
        model: Alarms.list

        delegate: Column {
            id: line
            required property var modelData
            readonly property bool alarm: line.modelData.kind === "alarm"
            readonly property bool opened: root.open === line.modelData.id
            readonly property bool off: line.modelData.off ?? false
            width: root.width

            Rectangle {
                visible: !line.opened
                width: parent.width
                height: 60
                radius: Theme.rBtn
                color: Theme.alpha(Theme.raised, hover.containsMouse ? 0.9 : 0.55)
                border.width: 1
                border.color: hover.containsMouse ? Theme.gold : Theme.hairline

                MouseArea {
                    id: hover
                    anchors.fill: parent
                    hoverEnabled: true
                    enabled: line.alarm
                    cursorShape: Qt.PointingHandCursor
                    Accessible.role: Accessible.Button
                    Accessible.name: I18n.t("alChange") + " " + Alarms.titleOf(line.modelData)
                    onClicked: root.open = line.modelData.id
                }
                Txt {
                    id: when
                    x: 16
                    width: 84
                    anchors.verticalCenter: parent.verticalCenter
                    text: Alarms.timeOf(line.modelData)
                    font.pixelSize: 24
                    weight: Font.DemiBold
                    fontSizeMode: Text.HorizontalFit
                    minimumPixelSize: 15
                    color: line.off ? Theme.text3 : Theme.text1
                }
                Column {
                    x: 112
                    width: parent.width - 112 - tail.width - 20
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 2
                    Txt {
                        width: parent.width
                        text: Alarms.titleOf(line.modelData)
                        weight: Font.Medium
                        color: line.off ? Theme.text3 : Theme.text1
                    }
                    Txt {
                        width: parent.width
                        text: [line.off ? I18n.t("alResting") : line.alarm ? Alarms.often(line.modelData) || I18n.t("alOnce") : Alarms.detailOf(line.modelData), line.alarm ? Sounds.nameOf(Alarms.manner(line.modelData).sound) : ""].filter(s => s !== "").join("   ")
                        font.pixelSize: 12
                        color: Theme.text3
                    }
                }
                Row {
                    id: tail
                    anchors.right: parent.right
                    anchors.rightMargin: 12
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 8
                    OnOff {
                        visible: line.alarm
                        anchors.verticalCenter: parent.verticalCenter
                        current: !line.off
                        onPicked: v => Alarms.turn(line.modelData.id, v)
                    }
                    IconBtn {
                        anchors.verticalCenter: parent.verticalCenter
                        implicitWidth: 30
                        implicitHeight: 30
                        icon: "trash"
                        iconSize: 16
                        label: I18n.t("alDrop")
                        onClicked: Alarms.drop(line.modelData.id)
                    }
                }
            }
            Loader {
                active: line.opened
                visible: active
                width: parent.width
                sourceComponent: AlarmEdit {
                    alarm: line.modelData
                    half: root.half
                    onChanged: half => root.half = half
                    onDone: root.open = 0
                }
            }
        }
    }
}
