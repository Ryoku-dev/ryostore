pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Widgets
import inir
import inir.services
import inir.modules.common
import inir.modules.waffle.looks

// Who is here: the picture, a greeting and the name, the machine under it, and the keys to lock, to Settings and to
// the session. Large adds how long the machine has been on, the shell, the desktop and the weather outside.
WaffleWidgetFace {
    id: root

    readonly property string name: SystemInfo.displayName || SystemInfo.username || ""
    readonly property string greeting: DateTime.greeting
    readonly property string machine: [(root.widget.showHostname ?? true) ? SystemInfo.hostname : "", SystemInfo.distroName].filter(value => value && value.length > 0).join(" · ")
    readonly property bool weather: root.large && (root.widget.showWeather ?? true) && Weather.enabled
        && !String(Weather.data?.temp ?? "--").startsWith("--")
    property int pictureIndex: 0

    Row {
        id: who
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        spacing: root.dp(12)

        ClippingRectangle {
            id: picture
            visible: root.widget.showAvatar ?? true
            width: root.dp(root.small ? 46 : root.medium ? 58 : 88)
            height: width
            radius: width / 2
            color: Qt.alpha(root.accent, 0.22)

            Image {
                id: photo
                anchors.fill: parent
                source: Directories.avatarSourceAt(root.pictureIndex)
                sourceSize: Qt.size(picture.width * 2, picture.height * 2)
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                onStatusChanged: {
                    if (status === Image.Error && root.pictureIndex + 1 < Directories.userAvatarPaths.length)
                        Qt.callLater(() => root.pictureIndex++)
                }
            }
            FaceText {
                anchors.centerIn: parent
                visible: photo.status !== Image.Ready
                text: (root.name || "?").charAt(0).toUpperCase()
                font.pixelSize: picture.height * 0.42
                font.weight: Font.DemiBold
                color: root.foreground
            }
        }
        Column {
            anchors.verticalCenter: picture.verticalCenter
            width: parent.width - (picture.visible ? picture.width + parent.spacing : 0)
            spacing: root.dp(2)
            FaceText {
                width: parent.width
                visible: !root.small
                text: root.greeting
                font.pixelSize: root.dp(12)
                font.weight: Font.DemiBold
                color: root.accent
            }
            FaceText {
                width: parent.width
                text: root.name
                font.pixelSize: root.dp(root.small ? 16 : root.medium ? 22 : 26)
                font.weight: Font.DemiBold
                color: root.foreground
            }
            FaceText {
                width: parent.width
                visible: root.machine.length > 0
                text: root.machine
                font.pixelSize: root.dp(12)
                color: root.foregroundSecondary
            }
        }
    }

    Column {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: keys.top
        anchors.bottomMargin: root.dp(16)
        visible: root.large
        spacing: root.dp(10)

        Repeater {
            model: root.large ? [
                { glyph: "bolt", name: Translation.tr("Uptime"), value: String((DateTime.uptimeDisplay ?? DateTime.uptime) ?? "") },
                { glyph: "keyboard", name: Translation.tr("Shell"), value: String(Quickshell.env("SHELL") ?? "").split("/").pop() },
                { glyph: "desktop", name: Translation.tr("Desktop"), value: String(SystemInfo.desktopEnvironment || SystemInfo.windowingSystem) },
                ...(root.weather ? [{ glyph: "sun", name: String(Weather.visibleCity || Translation.tr("Weather")), value: Weather.withRain(Weather.data?.temp, true) }] : [])
            ].filter(fact => fact.value.length > 0) : []

            delegate: Item {
                id: fact
                required property var modelData
                width: parent.width
                height: root.dp(26)
                FaceIcon {
                    id: factGlyph
                    anchors.verticalCenter: parent.verticalCenter
                    text: fact.modelData.glyph
                    size: root.dp(14)
                    color: root.accent
                }
                FaceText {
                    anchors.left: factGlyph.right
                    anchors.right: factValue.left
                    anchors.rightMargin: root.dp(8)
                    anchors.leftMargin: root.dp(8)
                    anchors.verticalCenter: parent.verticalCenter
                    text: fact.modelData.name
                    font.pixelSize: root.dp(14)
                    color: root.foregroundSecondary
                }
                FaceText {
                    id: factValue
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    width: Math.min(implicitWidth, parent.width * 0.48)
                    horizontalAlignment: Text.AlignRight
                    text: fact.modelData.value
                    figures: true
                    font.pixelSize: root.dp(14)
                    font.weight: Font.Medium
                    color: root.foreground
                }
            }
        }
    }

    // Words on the keys when the longest fits a third of the row; glyphs alone when it does not.
    Row {
        id: keys
        readonly property real third: (parent.width - spacing * 2) / 3
        readonly property bool worded: !root.small
            && Math.max(lockWord.implicitWidth, setWord.implicitWidth, sessionWord.implicitWidth) + root.dp(46) <= keys.third
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        spacing: root.dp(6)

        FaceText { id: lockWord; visible: false; text: Translation.tr("Lock"); font.pixelSize: root.dp(12); font.weight: Font.Medium }
        FaceText { id: setWord; visible: false; text: Translation.tr("Settings"); font.pixelSize: root.dp(12); font.weight: Font.Medium }
        FaceText { id: sessionWord; visible: false; text: Translation.tr("Session"); font.pixelSize: root.dp(12); font.weight: Font.Medium }

        FaceKey {
            face: root
            width: Math.floor(keys.third)
            glyph: "lock"
            label: keys.worded ? lockWord.text : ""
            Accessible.name: lockWord.text
            onClicked: root.widget.lockScreen()
        }
        FaceKey {
            face: root
            width: Math.floor(keys.third)
            glyph: "settings"
            label: keys.worded ? setWord.text : ""
            Accessible.name: setWord.text
            onClicked: GlobalStates.openSettings()
        }
        FaceKey {
            face: root
            width: Math.floor(keys.third)
            glyph: "power"
            label: keys.worded ? sessionWord.text : ""
            Accessible.name: sessionWord.text
            onClicked: GlobalStates.sessionOpen = true
        }
    }
}
