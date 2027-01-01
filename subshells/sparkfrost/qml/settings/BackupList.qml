pragma ComponentBehavior: Bound

import QtQuick
import "../common"
import "../services"

// The copies of your settings, newest first, each with its way back.
Column {
    id: root

    spacing: 8
    topPadding: 12
    bottomPadding: 12

    // The copy asked for once; the second press puts it on.
    property string armed: ""
    property bool all: false
    readonly property int few: 5
    Component.onCompleted: {
        Backups.say("");
        Backups.refresh();
    }
    onArmedChanged: if (root.armed !== "")
        forget.restart()
    Timer {
        id: forget
        interval: 5000
        onTriggered: root.armed = ""
    }

    Txt {
        width: root.width
        visible: Backups.list.length === 0
        text: I18n.t("bkNone")
        font.pixelSize: 12
        color: Theme.text3
        wrapMode: Text.Wrap
    }

    Repeater {
        model: root.all ? Backups.list : Backups.list.slice(0, root.few)

        delegate: Rectangle {
            id: line
            required property var modelData
            readonly property bool sure: root.armed === line.modelData.name
            width: root.width
            height: 46
            radius: Theme.rBtn
            color: Theme.alpha(Theme.raised, hover.hovered ? 0.9 : 0.55)
            border.width: 1
            border.color: line.sure || hover.hovered ? Theme.gold : Theme.hairline

            HoverHandler {
                id: hover
            }
            DiamondMark {
                x: 16
                anchors.verticalCenter: parent.verticalCenter
            }
            Column {
                x: 44
                width: buttons.x - 44 - 12
                anchors.verticalCenter: parent.verticalCenter

                Txt {
                    width: parent.width
                    text: I18n.cap(I18n.shortDate(line.modelData.date)) + "  ·  " + I18n.time(line.modelData.date, false)
                    font.pixelSize: 13
                    weight: Font.Medium
                    elide: Text.ElideRight
                }
                Txt {
                    width: parent.width
                    text: I18n.t("bk_" + line.modelData.kind)
                    font.pixelSize: 11
                    color: Theme.text3
                    elide: Text.ElideRight
                }
            }
            Row {
                id: buttons
                anchors.right: parent.right
                anchors.rightMargin: 8
                anchors.verticalCenter: parent.verticalCenter
                spacing: 8

                Btn {
                    size: 28
                    ends: false
                    primary: line.sure
                    text: I18n.t(line.sure ? "confirm" : "bkBack")
                    onClicked: {
                        if (line.sure) {
                            root.armed = "";
                            Backups.restore(line.modelData.name);
                        } else {
                            root.armed = line.modelData.name;
                        }
                    }
                }
                IconBtn {
                    implicitWidth: 28
                    implicitHeight: 28
                    icon: "x"
                    iconSize: 14
                    label: I18n.t("bkDrop")
                    onClicked: Backups.drop(line.modelData.name)
                }
            }
        }
    }
    Btn {
        visible: Backups.list.length > root.few
        size: 28
        ends: false
        text: root.all ? I18n.t("bkFewer") : I18n.t("bkMore").arg(Backups.list.length - root.few)
        onClicked: root.all = !root.all
    }

    // What the last step came to.
    Txt {
        width: root.width
        visible: Backups.note !== ""
        text: Backups.note === "" ? "" : I18n.t(Backups.note) + (Backups.note === "bkWritten" && Backups.where !== "" ? "  " + Backups.where : "")
        font.pixelSize: 12
        color: Backups.bad ? Theme.critical : Theme.gold
        wrapMode: Text.Wrap
    }
    // Commands that came with an imported file, to read before they are taken.
    Column {
        width: root.width
        visible: Object.keys(Backups.held).length > 0
        spacing: 8

        Txt {
            width: parent.width
            text: I18n.t("bkHeld")
            font.pixelSize: 12
            color: Theme.text2
            wrapMode: Text.Wrap
        }
        Txt {
            width: parent.width
            text: Backups.heldCommands.join("\n")
            textFormat: Text.PlainText
            mono: true
            font.pixelSize: 11
            color: Theme.text1
            wrapMode: Text.WrapAnywhere
            maximumLineCount: 14
        }
        Btn {
            size: 28
            ends: false
            text: I18n.t("bkTakeHeld")
            onClicked: Backups.takeHeld()
        }
    }
}
