import QtQuick
import Quickshell
import "../common"
import "../services"

// What stands on the banner, on both sides of the portrait: who you are, and
// a way straight to each page with what waits there. It leaves while the
// drawer is out: there the same pages have their tabs.
Item {
    id: root

    property bool up: false
    property bool away: false
    // How much of the middle is the portrait's.
    property real middle: 0
    signal asked(string page)
    SystemClock {
        id: today
        precision: SystemClock.Hours
    }

    readonly property real side: (root.width - root.middle) / 2 - 18
    readonly property real line: root.up ? 14 : root.height - 46

    // Its own dark ground, whatever the picture.
    Rectangle {
        width: parent.width
        height: 96
        y: root.up ? 0 : parent.height - height
        gradient: Gradient {
            GradientStop {
                position: root.up ? 1 : 0
                color: "transparent"
            }
            GradientStop {
                position: root.up ? 0 : 1
                color: Theme.alpha(Theme.deepest, 0.82)
            }
        }
    }
    Column {
        x: 18
        y: root.line - 6
        width: root.side
        spacing: 0
        Txt {
            width: parent.width
            text: Profile.name
            font.family: Theme.sans
            font.pixelSize: 19
            weight: Font.DemiBold
            color: Theme.text1
        }
        Txt {
            width: parent.width
            // What waits, most pressing first; on a quiet day, the day.
            readonly property int asks: GitHub.yours.filter(i => i.why !== "given").length
            text: !Privacy.on && asks > 0 ? I18n.many("meAsks", asks) : News.fresh > 0 ? I18n.many("meFresh", News.fresh) : I18n.shortDate(today.date)
            font.pixelSize: 13
            color: !Privacy.on && asks > 0 ? Theme.gold : Theme.text2
        }
    }
    Row {
        x: root.width - width - 14
        y: root.line - 2
        spacing: 2
        opacity: root.away ? 0 : 1
        visible: opacity > 0
        Behavior on opacity {
            NumberAnimation {
                duration: Theme.t200
            }
        }
        Repeater {
            model: [["notes", "note", I18n.t("me_notes"), 0], ["news", "news", I18n.t("me_news"), News.fresh], ["git", "pull", "GitHub", Privacy.on ? 0 : GitHub.yours.length], ["sites", "globe", I18n.t("me_sites"), 0]]
            delegate: Item {
                id: door
                required property var modelData
                width: 38
                height: 38
                activeFocusOnTab: visible
                Accessible.role: Accessible.Button
                Accessible.name: door.modelData[2] + (door.modelData[3] > 0 ? " " + door.modelData[3] : "")
                Keys.onReturnPressed: root.asked(door.modelData[0])
                Keys.onSpacePressed: root.asked(door.modelData[0])
                Rectangle {
                    anchors.fill: parent
                    radius: Theme.rBtn
                    color: Theme.alpha(Theme.accent, touch.containsMouse ? 0.22 : 0)
                    border.width: door.activeFocus ? 2 : 0
                    border.color: Theme.accent
                }
                Icon {
                    anchors.centerIn: parent
                    name: door.modelData[1]
                    size: 19
                    color: touch.containsMouse ? Theme.select : Theme.text1
                }
                Rectangle {
                    visible: door.modelData[3] > 0
                    x: 21
                    y: 1
                    width: Math.max(16, n.implicitWidth + 8)
                    height: 16
                    radius: 8
                    color: Theme.accent
                    Txt {
                        id: n
                        anchors.centerIn: parent
                        text: door.modelData[3] > 99 ? "99+" : door.modelData[3]
                        font.pixelSize: 11
                        weight: Font.Bold
                        color: Theme.deepest
                    }
                }
                MouseArea {
                    id: touch
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.asked(door.modelData[0])
                }
            }
        }
    }
}
