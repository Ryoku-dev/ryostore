pragma ComponentBehavior: Bound

import QtQuick
import "../common"
import "../services"
import "../services/AlarmWords.js" as Words

// An alarm, new or one that is there: when, on which days, what for and with
// what sound; the rest of how it rings waits behind "More".
Rectangle {
    id: root

    // null is a new one.
    property var alarm: null
    // What was chosen so far, when the list is built anew around it.
    property var half: null
    property bool begun: false
    signal changed(var half)
    signal done

    property int hour: 7
    property int minute: 0
    property var days: []
    property string sound: "auto"
    property int volume: 70
    property bool rise: false
    property int snooze: 5
    property int length: 2
    property bool more: false

    Component.onCompleted: {
        const from = root.half ?? root.alarm, how = Alarms.manner(from), now = new Date();
        root.hour = from?.hour ?? (now.getHours() + 1) % 24;
        root.minute = from?.minute ?? 0;
        root.days = Words.days(from?.every ?? "");
        root.sound = how.sound;
        root.volume = how.volume;
        root.rise = how.rise;
        root.snooze = how.snooze;
        root.length = how.length;
        name.text = from?.label ?? "";
        root.more = from?.more ?? false;
        root.begun = true;
    }
    onMadeChanged: root.tell()
    onMoreChanged: root.tell()
    function tell() {
        if (root.begun)
            root.changed(Object.assign({}, root.made, {
                more: root.more
            }));
    }
    readonly property var made: ({
            kind: "alarm",
            hour: root.hour,
            minute: root.minute,
            every: Words.everyOf(root.days),
            label: name.text.trim().slice(0, 80),
            sound: root.sound,
            volume: root.volume,
            rise: root.rise,
            snooze: root.snooze,
            length: root.length,
            kept: true,
            off: false
        })
    function keep() {
        if (root.alarm)
            Alarms.edit(root.alarm.id, root.made);
        else
            Alarms.add(root.made);
        root.done();
    }

    implicitHeight: all.implicitHeight + 32
    radius: Theme.rBtn
    color: Theme.alpha(Theme.raised, 0.55)
    border.width: 1
    border.color: Theme.gold

    component Line: Item {
        id: line
        property string label: ""
        default property alias control: put.data
        width: all.width
        height: Math.max(40, put.height)
        Txt {
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - put.width - 12
            text: line.label
            wrapMode: Text.WordWrap
            color: Theme.text2
        }
        Item {
            id: put
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            width: childrenRect.width
            height: childrenRect.height
        }
    }

    Column {
        id: all
        x: 18
        y: 16
        width: parent.width - 36
        spacing: 12

        Item {
            width: parent.width
            height: 104
            Row {
                id: clock
                spacing: 6
                TimeWheel {
                    count: 24
                    value: root.hour
                    label: I18n.t("alHour")
                    onTurned: v => root.hour = v
                }
                Txt {
                    height: 104
                    text: ":"
                    font.pixelSize: 30
                    weight: Font.DemiBold
                    color: Theme.gold
                }
                TimeWheel {
                    count: 60
                    value: root.minute
                    label: I18n.t("alMinute")
                    onTurned: v => root.minute = v
                }
            }
            Column {
                anchors.left: clock.right
                anchors.leftMargin: 24
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                spacing: 12
                Field {
                    id: name
                    width: parent.width
                    placeholderText: I18n.t("alName")
                    onAccepted: root.keep()
                }
                WeekDays {
                    room: parent.width
                    days: root.days
                    onPicked: days => root.days = days
                }
            }
        }
        Line {
            label: I18n.t("alarmSound")
            SoundPick {
                label: I18n.t("alarmSound")
                value: root.sound
                volume: root.volume
                rise: root.rise ? 15 : 0
                onPicked: v => root.sound = v
            }
        }
        Line {
            visible: root.more
            label: I18n.t("alarmVolume")
            ValueSlider {
                from: 10
                to: 100
                step: 5
                value: root.volume
                unit: "%"
                label: I18n.t("alarmVolume")
                onMoved: v => root.volume = v
            }
        }
        Line {
            visible: root.more
            label: I18n.t("alarmRiseDesc")
            OnOff {
                current: root.rise
                onPicked: v => root.rise = v
            }
        }
        Line {
            visible: root.more
            label: I18n.t("alarmSnooze")
            Seg {
                label: I18n.t("alarmSnooze")
                options: [3, 5, 10, 15, 30].map(n => ({
                            label: n + " min",
                            value: n
                        }))
                current: root.snooze
                onPicked: v => root.snooze = v
            }
        }
        Line {
            visible: root.more
            label: I18n.t("alarmLength")
            Seg {
                label: I18n.t("alarmLength")
                options: [1, 2, 5, 10, 20].map(n => ({
                            label: n + " min",
                            value: n
                        }))
                current: root.length
                onPicked: v => root.length = v
            }
        }
        Item {
            width: parent.width
            height: 34
            Btn {
                ends: false
                icon: root.more ? "minus" : "plus"
                text: I18n.t(root.more ? "lessRows" : "moreRows")
                onClicked: root.more = !root.more
            }
            Row {
                anchors.right: parent.right
                spacing: 8
                Btn {
                    ends: false
                    text: I18n.t("cancel")
                    onClicked: root.done()
                }
                Btn {
                    ends: false
                    primary: true
                    icon: "alarm"
                    text: I18n.t(root.alarm ? "save" : "alAdd")
                    onClicked: root.keep()
                }
            }
        }
    }
}
