pragma ComponentBehavior: Bound
import QtQuick
import Ryoku.PluginKit.Singletons

// Bar panel: a compact per-user LeetCode summary. The username field writes
// through pluginApi.saveSetting so each installer sees their own profile.
Item {
    id: root

    property var pluginApi
    property string density: "full"
    property real s: 1
    property real widthBudget: 320
    property bool active: false

    readonly property var service: pluginApi ? pluginApi.mainInstance : null
    readonly property var stats: service && service.stats ? service.stats : ({})
    readonly property string username: stats.username || (service ? service.username : "")
    readonly property bool live: stats.live === true

    implicitWidth: root.widthBudget
    implicitHeight: col.implicitHeight + 24 * root.s

    function dotColor(level) {
        if (level >= 3) return Theme.accent;
        if (level === 2) return Qt.rgba(Theme.accent.r, Theme.accent.g, Theme.accent.b, 0.65);
        if (level === 1) return Qt.rgba(Theme.accent.r, Theme.accent.g, Theme.accent.b, 0.35);
        return Theme.hair;
    }

    Column {
        id: col
        x: 14 * root.s
        y: 14 * root.s
        width: root.width - 28 * root.s
        spacing: 9 * root.s

        Row {
            width: parent.width
            spacing: 8 * root.s

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: "LEETCODE"
                color: Theme.bright
                font.family: "JetBrainsMono Nerd Font Mono"
                font.pixelSize: 12 * root.s
                font.bold: true
                font.letterSpacing: 1.5
            }

            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: 6 * root.s
                height: 6 * root.s
                radius: 3 * root.s
                color: root.live ? Theme.accent : Theme.dim
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: root.live ? "LIVE." : "SAVED."
                color: Theme.dim
                font.family: "JetBrainsMono Nerd Font Mono"
                font.pixelSize: 10 * root.s
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                anchors.right: parent.right
                text: service && service.errorText ? "OFFLINE" : ""
                color: Theme.dim
                font.family: "JetBrainsMono Nerd Font Mono"
                font.pixelSize: 10 * root.s
            }
        }

        Rectangle {
            width: parent.width
            height: 28 * root.s
            radius: Theme.radius
            color: Theme.cardTop
            border.color: Theme.hair
            border.width: 1

            TextInput {
                id: userField
                anchors.fill: parent
                anchors.margins: 8 * root.s
                text: root.username
                color: Theme.bright
                font.family: "JetBrainsMono Nerd Font Mono"
                font.pixelSize: 12 * root.s
                selectByMouse: true
                onAccepted: {
                    var name = text.trim();
                    if (!name || !root.pluginApi || !root.pluginApi.saveSetting) return;
                    root.pluginApi.saveSetting("username", name);
                    if (root.service) root.service.refresh();
                    focus = false;
                }
                Keys.onEscapePressed: {
                    text = root.username;
                    focus = false;
                }
            }
        }

        Text {
            text: root.username.length > 0
                ? "@" + root.username + "  ·  press Enter to change"
                : "Set your LeetCode username, then press Enter"
            color: Theme.dim
            font.family: Theme.font
            font.pixelSize: 10 * root.s
        }

        Column {
            width: parent.width
            spacing: 0

            Text {
                text: String(root.stats.solved || 0)
                color: Theme.bright
                font.family: Theme.display
                font.pixelSize: 42 * root.s
                font.bold: true
                lineHeight: 0.95
            }

            Text {
                text: "PROBLEMS SOLVED"
                color: Theme.dim
                font.family: "JetBrainsMono Nerd Font Mono"
                font.pixelSize: 10 * root.s
                font.letterSpacing: 1.2
            }

            Text {
                text: (root.stats.accepted || 0) + " accepted / " + (root.stats.submissions || 0) + " submissions"
                color: Theme.faint
                font.family: Theme.font
                font.pixelSize: 9 * root.s
            }
        }

        Row {
            width: parent.width
            spacing: 6 * root.s

            Rectangle {
                width: (parent.width - 12 * root.s) / 3
                height: 46 * root.s
                radius: Theme.radius
                color: Theme.cardTop
                border.color: Theme.hair
                border.width: 1
                Column {
                    anchors.centerIn: parent
                    spacing: 2 * root.s
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: root.stats.rankText || "-"
                        color: Theme.bright
                        font.family: "JetBrainsMono Nerd Font Mono"
                        font.pixelSize: 13 * root.s
                        font.bold: true
                    }
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: "GLOBAL RANK"
                        color: Theme.dim
                        font.family: "JetBrainsMono Nerd Font Mono"
                        font.pixelSize: 8 * root.s
                    }
                }
            }

            Rectangle {
                width: (parent.width - 12 * root.s) / 3
                height: 46 * root.s
                radius: Theme.radius
                color: Theme.cardTop
                border.color: Theme.hair
                border.width: 1
                Column {
                    anchors.centerIn: parent
                    spacing: 2 * root.s
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: (root.stats.streak || 0) + " DAYS"
                        color: Theme.bright
                        font.family: "JetBrainsMono Nerd Font Mono"
                        font.pixelSize: 13 * root.s
                        font.bold: true
                    }
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: "STREAK"
                        color: Theme.dim
                        font.family: "JetBrainsMono Nerd Font Mono"
                        font.pixelSize: 8 * root.s
                    }
                }
            }

            Rectangle {
                width: (parent.width - 12 * root.s) / 3
                height: 46 * root.s
                radius: Theme.radius
                color: Theme.cardTop
                border.color: Theme.hair
                border.width: 1
                Column {
                    anchors.centerIn: parent
                    spacing: 2 * root.s
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: (root.stats.acceptance || 0) + "%"
                        color: Theme.bright
                        font.family: "JetBrainsMono Nerd Font Mono"
                        font.pixelSize: 13 * root.s
                        font.bold: true
                    }
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: "ACCEPT RATE"
                        color: Theme.dim
                        font.family: "JetBrainsMono Nerd Font Mono"
                        font.pixelSize: 8 * root.s
                    }
                }
            }
        }

        Column {
            width: parent.width
            spacing: 5 * root.s

            Row {
                width: parent.width
                spacing: 6 * root.s
                Text { width: 14 * root.s; text: "E"; color: Theme.dim; font.family: "JetBrainsMono Nerd Font Mono"; font.pixelSize: 10 * root.s }
                Rectangle {
                    width: parent.width - 42 * root.s
                    height: 4 * root.s
                    radius: 2 * root.s
                    color: Theme.hair
                    Rectangle {
                        height: parent.height
                        radius: parent.radius
                        color: Theme.accent
                        width: parent.width * Math.min(1, (root.stats.easy || 0) / Math.max(1, root.stats.solved || 1))
                    }
                }
                Text { text: root.stats.easy || 0; color: Theme.bright; font.family: "JetBrainsMono Nerd Font Mono"; font.pixelSize: 10 * root.s }
            }

            Row {
                width: parent.width
                spacing: 6 * root.s
                Text { width: 14 * root.s; text: "M"; color: Theme.dim; font.family: "JetBrainsMono Nerd Font Mono"; font.pixelSize: 10 * root.s }
                Rectangle {
                    width: parent.width - 42 * root.s
                    height: 4 * root.s
                    radius: 2 * root.s
                    color: Theme.hair
                    Rectangle {
                        height: parent.height
                        radius: parent.radius
                        color: Theme.accent
                        width: parent.width * Math.min(1, (root.stats.medium || 0) / Math.max(1, root.stats.solved || 1))
                    }
                }
                Text { text: root.stats.medium || 0; color: Theme.bright; font.family: "JetBrainsMono Nerd Font Mono"; font.pixelSize: 10 * root.s }
            }

            Row {
                width: parent.width
                spacing: 6 * root.s
                Text { width: 14 * root.s; text: "H"; color: Theme.dim; font.family: "JetBrainsMono Nerd Font Mono"; font.pixelSize: 10 * root.s }
                Rectangle {
                    width: parent.width - 42 * root.s
                    height: 4 * root.s
                    radius: 2 * root.s
                    color: Theme.hair
                    Rectangle {
                        height: parent.height
                        radius: parent.radius
                        color: Theme.accent
                        width: parent.width * Math.min(1, (root.stats.hard || 0) / Math.max(1, root.stats.solved || 1))
                    }
                }
                Text { text: root.stats.hard || 0; color: Theme.bright; font.family: "JetBrainsMono Nerd Font Mono"; font.pixelSize: 10 * root.s }
            }
        }

        Column {
            width: parent.width
            spacing: 5 * root.s

            Text {
                text: "LAST 12 WEEKS  ·  " + (root.stats.activeDays || 0) + " ACTIVE DAYS"
                color: Theme.dim
                font.family: "JetBrainsMono Nerd Font Mono"
                font.pixelSize: 9 * root.s
            }

            Grid {
                width: parent.width
                columns: 12
                rows: 7
                flow: Grid.TopToBottom
                spacing: 3 * root.s

                Repeater {
                    model: root.stats.dots || []
                    Rectangle {
                        required property var modelData
                        width: (col.width - 33 * root.s) / 12
                        height: width
                        radius: 1.5 * root.s
                        color: root.dotColor(modelData)
                    }
                }
            }
        }

        Row {
            width: parent.width
            spacing: 8 * root.s

            Rectangle {
                width: 64 * root.s
                height: 24 * root.s
                radius: Theme.radius
                color: refreshArea.pressed ? Theme.vermDeep : Theme.cardTop
                border.color: Theme.hair
                border.width: 1
                Text {
                    anchors.centerIn: parent
                    text: "REFRESH"
                    color: Theme.bright
                    font.family: "JetBrainsMono Nerd Font Mono"
                    font.pixelSize: 9 * root.s
                }
                MouseArea {
                    id: refreshArea
                    anchors.fill: parent
                    onClicked: if (root.service) root.service.refresh()
                }
            }

            Rectangle {
                width: profileLabel.implicitWidth + 18 * root.s
                height: 24 * root.s
                radius: Theme.radius
                color: profileArea.pressed ? Theme.vermDeep : Theme.accent
                Text {
                    id: profileLabel
                    anchors.centerIn: parent
                    text: "OPEN PROFILE"
                    color: Theme.cardBot
                    font.family: "JetBrainsMono Nerd Font Mono"
                    font.pixelSize: 9 * root.s
                }
                MouseArea {
                    id: profileArea
                    anchors.fill: parent
                    onClicked: Qt.openUrlExternally("https://leetcode.com/u/" + encodeURIComponent(root.username) + "/")
                }
            }
        }
    }
}
