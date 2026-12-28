pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.modules.common
import inir.modules.waffle.looks

// Today at the screen: the total as the figure, the day's hours as bars up to now, and the apps that held it, each
// with its share. Off, it says so and turns it on in one press.
WaffleWidgetFace {
    id: root

    property int revision: 0
    readonly property bool on: ScreenTime.enabled
    readonly property var today: { void root.revision; return ScreenTime.getToday() }
    readonly property int total: Number(root.today?.totalSeconds ?? 0)
    readonly property var hourly: Array.from(root.today?.hourly ?? []).concat(new Array(24).fill(0)).slice(0, 24)
    readonly property real peak: Math.max(600, ...root.hourly)
    readonly property int hourNow: { void root.revision; return new Date().getHours() }
    readonly property var apps: { void root.revision; return root.on ? ScreenTime.getAppList(1) : [] }
    readonly property var leaders: root.apps.slice(0, root.large ? 4 : 1)
    readonly property int totalHours: Math.floor(root.total / 3600)
    readonly property int totalMinutes: Math.floor(root.total % 3600 / 60)

    // Counted behind the windows; read again each minute while it shows, and at once when it shows again.
    onMovingChanged: if (root.moving) root.revision++
    Timer {
        interval: 60000
        repeat: true
        running: root.on && root.moving
        onTriggered: root.revision++
    }

    FaceHead {
        id: head
        face: root
        glyph: "eye"
        title: Translation.tr("Screen time")
        trailing: root.on && !root.small && ScreenTime.currentAppName.length > 0 ? ScreenTime.currentAppName : ""
    }

    Column {
        anchors.centerIn: parent
        anchors.verticalCenterOffset: head.height / 2
        width: parent.width
        visible: !root.on
        spacing: root.dp(10)
        FaceBlank {
            anchors.centerIn: undefined
            face: root
            glyph: "eye"
            title: Translation.tr("Screen time is off")
            detail: Translation.tr("It counts which apps you use, on this computer only")
        }
        FaceKey {
            anchors.horizontalCenter: parent.horizontalCenter
            face: root
            lit: true
            label: Translation.tr("Turn on")
            onClicked: Config.setNestedValue("screenTime.enable", true)
        }
    }

    Row {
        id: figure
        anchors.left: parent.left
        anchors.top: head.bottom
        anchors.topMargin: root.dp(root.small ? 2 : 6)
        visible: root.on
        spacing: root.dp(3)
        FaceDisplay {
            id: hoursFigure
            visible: root.totalHours > 0
            text: root.totalHours
            color: root.foreground
            size: root.figureSize(String(root.totalHours) + String(root.totalMinutes), Math.max(1, root.contentWidth * (root.medium ? 0.53 : 1) - root.dp(40)), root.dp(root.small ? 42 : root.medium ? 48 : 62))
        }
        FaceText {
            anchors.baseline: hoursFigure.baseline
            visible: root.totalHours > 0
            rightPadding: root.dp(6)
            text: Translation.tr("h")
            font.pixelSize: root.dp(15)
            font.weight: Font.DemiBold
            color: root.accent
        }
        FaceDisplay {
            id: minutesFigure
            text: root.totalMinutes
            color: root.foreground
            size: hoursFigure.size
        }
        FaceText {
            anchors.baseline: minutesFigure.baseline
            text: Translation.tr("min")
            font.pixelSize: root.dp(15)
            font.weight: Font.DemiBold
            color: root.accent
        }
    }

    // The hours, midnight to now lit, the hour that runs in the accent.
    Row {
        id: chart
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: root.large ? figure.bottom : undefined
        anchors.topMargin: root.dp(10)
        anchors.bottom: root.large ? undefined : parent.bottom
        anchors.bottomMargin: root.small ? root.dp(22) : 0
        height: root.dp(root.large ? 64 : root.medium ? 42 : 30)
        visible: root.on
        spacing: root.dp(2)

        Repeater {
            model: 24
            delegate: Item {
                id: hourBar
                required property int index
                readonly property real level: root.hourly[hourBar.index] / root.peak
                width: Math.max(1, (chart.width - chart.spacing * 23) / 24)
                height: chart.height
                Rectangle {
                    anchors.bottom: parent.bottom
                    width: parent.width
                    height: hourBar.index > root.hourNow ? root.dp(2) : Math.max(root.dp(2), parent.height * hourBar.level)
                    radius: Math.min(width / 2, root.dp(2))
                    color: hourBar.index === root.hourNow ? root.accent
                        : hourBar.index > root.hourNow ? Qt.alpha(root.foreground, 0.08) : Qt.alpha(root.foreground, 0.32)
                    Behavior on height { enabled: root.moving; NumberAnimation { duration: Looks.effectiveDuration(180); easing.type: Easing.OutCubic } }
                }
            }
        }
    }

    // Small: the app that held it most, in one line under the hours.
    FaceText {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        visible: root.on && root.small && root.leaders.length > 0
        text: root.leaders.length > 0 ? Translation.tr("Most: %1").arg(root.leaders[0].name) + " · " + ScreenTime.formatDuration(root.leaders[0].seconds) : ""
        font.pixelSize: root.dp(12)
        color: root.foregroundSecondary
    }

    // Medium: that app beside the figure, its icon, its name and its time.
    Row {
        anchors.right: parent.right
        anchors.verticalCenter: figure.verticalCenter
        visible: root.on && root.medium && root.leaders.length > 0
        spacing: root.dp(10)
        FaceAppIcon {
            anchors.verticalCenter: parent.verticalCenter
            appId: root.leaders.length > 0 ? String(root.leaders[0].originalId ?? root.leaders[0].id) : ""
            size: root.dp(30)
        }
        Column {
            anchors.verticalCenter: parent.verticalCenter
            spacing: root.dp(1)
            FaceText {
                width: Math.max(0, Math.min(implicitWidth, root.contentWidth * 0.33))
                text: root.leaders.length > 0 ? root.leaders[0].name : ""
                font.pixelSize: root.dp(13)
                font.weight: Font.DemiBold
                color: root.foreground
            }
            FaceText {
                text: root.leaders.length > 0 ? ScreenTime.formatDuration(root.leaders[0].seconds) : ""
                figures: true
                font.pixelSize: root.dp(12)
                color: root.foregroundSecondary
            }
        }
    }

    Column {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        visible: root.on && root.large
        spacing: root.dp(8)

        Repeater {
            model: root.large ? root.leaders : []
            delegate: Item {
                id: app
                required property var modelData
                width: parent.width
                height: root.dp(30)
                FaceAppIcon {
                    id: appIcon
                    anchors.verticalCenter: parent.verticalCenter
                    appId: String(app.modelData.originalId ?? app.modelData.id)
                    size: root.dp(24)
                }
                FaceText {
                    id: appName
                    anchors.left: appIcon.right
                    anchors.leftMargin: root.dp(10)
                    anchors.right: appTime.left
                    anchors.rightMargin: root.dp(8)
                    anchors.top: parent.top
                    text: app.modelData.name
                    font.pixelSize: root.dp(13)
                    color: root.foreground
                }
                FaceText {
                    id: appTime
                    anchors.right: parent.right
                    anchors.top: parent.top
                    text: ScreenTime.formatDuration(app.modelData.seconds)
                    figures: true
                    font.pixelSize: root.dp(13)
                    font.weight: Font.Medium
                    color: root.foregroundSecondary
                }
                FaceBar {
                    anchors.left: appName.left
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    implicitHeight: root.dp(4)
                    level: app.modelData.seconds / Math.max(1, root.total)
                    foreground: root.foreground
                    tint: root.accent
                }
            }
        }
    }
}
