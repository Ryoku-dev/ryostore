pragma ComponentBehavior: Bound

import QtQuick
import Ryoku.PluginKit.Singletons

// LeetCode Summary — the desktopWidget host's compact stats tile. The bar host
// mounts Glyph.qml instead; both share the same service and settings. All
// colour, type and geometry come from the plugin kit; the only data colour is
// the accent ramp on the difficulty bar and the activity dots.
Item {
    id: root

    property var pluginApi
    property var screen
    property bool active: false
    property string density: "compact"
    property real s: 1
    property real widthBudget: 0
    property bool open: false
    property real reveal: 0
    property bool tabActive: false
    signal requestClose()

    readonly property var service: pluginApi ? pluginApi.mainInstance : null
    readonly property var stats: service && service.stats ? service.stats : ({})
    readonly property var dots: root.stats.dots ? root.stats.dots : []

    function num(value) { return value ? Number(value) : 0; }
    function rankText(value) {
        var n = num(value);
        if (n >= 1000000) return (n / 1000000).toFixed(2) + "M";
        if (n >= 1000) return (n / 1000).toFixed(1) + "k";
        return String(n);
    }

    readonly property int solved: num(root.stats.solved)
    readonly property int easy: num(root.stats.easy)
    readonly property int medium: num(root.stats.medium)
    readonly property int hard: num(root.stats.hard)
    readonly property int streak: num(root.stats.streak)
    readonly property int acceptance: num(root.stats.acceptance)
    readonly property int activeDays: num(root.stats.activeDays)
    readonly property string username: root.stats.username ? root.stats.username : ""

    implicitWidth: 320 * root.s
    implicitHeight: 226 * root.s

    Rectangle {
        anchors.fill: parent
        color: Theme.cardTop
        border.color: Theme.hair
        border.width: 1
        radius: Theme.radius
    }

    // Inverted header band — the one high-contrast surface on the tile.
    Rectangle {
        id: header
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: 34 * root.s
        color: Theme.accent
        radius: Theme.radius
    }

    Text {
        anchors.left: parent.left
        anchors.leftMargin: 14 * root.s
        anchors.verticalCenter: header.verticalCenter
        text: "LEETCODE  /  @" + (root.username || "SET USERNAME")
        color: Theme.cardBot
        font.family: Theme.mono
        font.pixelSize: 11 * root.s
        font.letterSpacing: 1.2 * root.s
    }

    Text {
        anchors.right: parent.right
        anchors.rightMargin: 14 * root.s
        anchors.verticalCenter: header.verticalCenter
        text: service && service.loading ? "SYNCING" : (service && service.errorText ? "SAVED" : "LIVE")
        color: Theme.cardBot
        font.family: Theme.mono
        font.pixelSize: 9 * root.s
        font.letterSpacing: 1 * root.s
        opacity: 0.8
    }

    // Headline metric.
    Text {
        id: solvedNumber
        anchors.top: header.bottom
        anchors.topMargin: 14 * root.s
        anchors.left: parent.left
        anchors.leftMargin: 14 * root.s
        text: String(root.solved)
        color: Theme.bright
        font.family: Theme.display
        font.pixelSize: 54 * root.s
        font.bold: true
        lineHeight: 0.85
    }

    Text {
        anchors.left: solvedNumber.right
        anchors.leftMargin: 10 * root.s
        anchors.bottom: solvedNumber.bottom
        anchors.bottomMargin: 7 * root.s
        text: "PROBLEMS\nSOLVED"
        color: Theme.dim
        font.family: Theme.mono
        font.pixelSize: 9 * root.s
        lineHeight: 1.35
    }

    Text {
        anchors.top: solvedNumber.bottom
        anchors.topMargin: 3 * root.s
        anchors.left: parent.left
        anchors.leftMargin: 14 * root.s
        text: "GLOBAL RANK " + root.rankText(root.stats.rank)
        color: Theme.dim
        font.family: Theme.mono
        font.pixelSize: 9 * root.s
    }

    // Difficulty split — a single hairline bar with three accent tints.
    Row {
        id: splitBar
        anchors.top: solvedNumber.bottom
        anchors.topMargin: 15 * root.s
        anchors.left: parent.left
        anchors.leftMargin: 14 * root.s
        width: 190 * root.s
        height: 7 * root.s
        spacing: 1 * root.s

        Rectangle {
            width: root.solved > 0 ? (parent.width * root.easy / root.solved) : 0
            height: parent.height
            color: Qt.lighter(Theme.accent, 1.55)
        }
        Rectangle {
            width: root.solved > 0 ? (parent.width * root.medium / root.solved) : 0
            height: parent.height
            color: Qt.lighter(Theme.accent, 1.22)
        }
        Rectangle {
            width: root.solved > 0 ? (parent.width * root.hard / root.solved) : 0
            height: parent.height
            color: Theme.accent
        }
    }

    Row {
        anchors.top: splitBar.bottom
        anchors.topMargin: 7 * root.s
        anchors.left: parent.left
        anchors.leftMargin: 14 * root.s
        spacing: 12 * root.s

        Text {
            text: "E " + root.easy + "   M " + root.medium + "   H " + root.hard
            color: Theme.dim
            font.family: Theme.mono
            font.pixelSize: 9 * root.s
        }
    }

    // Two secondary metrics, separated by a hairline rule.
    Rectangle {
        id: rule
        anchors.top: splitBar.bottom
        anchors.topMargin: 26 * root.s
        anchors.left: parent.left
        anchors.leftMargin: 14 * root.s
        width: 190 * root.s
        height: 1
        color: Theme.hair
    }

    Text {
        anchors.top: rule.bottom
        anchors.topMargin: 9 * root.s
        anchors.left: parent.left
        anchors.leftMargin: 14 * root.s
        text: root.streak + " DAY STREAK"
        color: Theme.bright
        font.family: Theme.font
        font.pixelSize: 12 * root.s
        font.bold: true
    }

    Text {
        anchors.top: rule.bottom
        anchors.topMargin: 10 * root.s
        anchors.left: parent.left
        anchors.leftMargin: 118 * root.s
        text: root.acceptance + "% ACCEPT"
        color: Theme.dim
        font.family: Theme.mono
        font.pixelSize: 9 * root.s
    }

    // Twelve weeks of activity, seven days per column.
    Text {
        id: dotsLabel
        anchors.top: header.bottom
        anchors.topMargin: 16 * root.s
        anchors.right: parent.right
        anchors.rightMargin: 14 * root.s
        text: "12W ACTIVITY"
        color: Theme.dim
        font.family: Theme.mono
        font.pixelSize: 8 * root.s
        font.letterSpacing: 1 * root.s
    }

    Grid {
        id: dotGrid
        anchors.top: dotsLabel.bottom
        anchors.topMargin: 8 * root.s
        anchors.right: parent.right
        anchors.rightMargin: 14 * root.s
        columns: 7
        spacing: 3 * root.s

        Repeater {
            model: root.dots
            delegate: Rectangle {
                required property var modelData
                property int level: modelData ? Number(modelData) : 0
                width: 4 * root.s
                height: 4 * root.s
                radius: Theme.radius
                color: level === 0
                    ? Theme.hair
                    : Qt.rgba(Theme.accent.r, Theme.accent.g, Theme.accent.b, 0.18 + 0.82 * level / 5)
            }
        }
    }

    // Footer: language mix and the live/saved source line.
    Rectangle {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: 1
        color: Theme.hair
    }

    Text {
        anchors.left: parent.left
        anchors.leftMargin: 14 * root.s
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 10 * root.s
        text: {
            var langs = root.stats.languages ? root.stats.languages : [];
            if (!langs.length) return "Fetching languages…";
            return langs.map(function (item) { return item.name + " " + item.count; }).join("  ·  ");
        }
        color: Theme.dim
        font.family: Theme.mono
        font.pixelSize: 9 * root.s
        elide: Text.ElideRight
        width: 230 * root.s
    }

    Text {
        anchors.right: parent.right
        anchors.rightMargin: 14 * root.s
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 10 * root.s
        text: service && service.errorText ? service.errorText : (root.activeDays + " ACTIVE DAYS")
        color: Theme.faint
        font.family: Theme.mono
        font.pixelSize: 8 * root.s
    }

    MouseArea {
        anchors.fill: parent
        onClicked: {
            if (root.username)
                Qt.openUrlExternally("https://leetcode.com/u/" + root.username + "/");
        }
    }
}
