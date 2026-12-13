pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Shapes
import QtQuick.Effects
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: moon
    required property var controller
    required property bool active
    readonly property bool compact: controller.presentedCompact
    readonly property bool mediaEnabled: controller.showMedia
    readonly property var player: controller.mediaPlayer
    readonly property color paper: controller.bg
    readonly property color ink: controller.ivory
    readonly property color quiet: controller.soft
    readonly property color accent: controller.accent
    readonly property int motion: controller.motionDuration

    screen: controller.modelData
    anchors { right: true }
    margins.right: 14
    implicitWidth: compact ? 76 : 224
    implicitHeight: compact ? (mediaEnabled ? 196 : 96) : (mediaEnabled ? 354 : 144)
    color: "transparent"
    visible: active && !controller.hasFullscreen
    exclusionMode: compact ? ExclusionMode.Normal : ExclusionMode.Ignore
    exclusiveZone: visible && compact ? 90 : 0
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    WlrLayershell.namespace: "sukunabikona-tsukiyo"

    component EditorialText: Text {
        font.family: moon.controller.serifFont
        font.pixelSize: 15
        color: moon.ink
        horizontalAlignment: Text.AlignHCenter
        elide: Text.ElideRight
        renderType: Text.QtRendering
    }

    component Rule: Rectangle {
        Layout.fillWidth: true
        Layout.preferredHeight: 1
        color: moon.controller.lineSoft
    }

    component TransportKey: Item {
        id: key
        required property string symbol
        required property bool available
        signal tapped()
        implicitWidth: 28
        implicitHeight: 28
        property bool focal: false
        property real glyphScale: 1
        Rectangle {
            anchors.centerIn: parent
            width: parent.width
            height: parent.height
            radius: key.focal ? height / 2 : 2
            color: hit.containsMouse && key.available ? moon.controller.tint10 : "transparent"
            border.width: key.focal ? 1 : 0
            border.color: key.available ? moon.accent : moon.controller.lineSoft
            Behavior on color { ColorAnimation { duration: moon.motion } }
        }
        Shape {
            anchors.centerIn: parent
            width: 18
            height: 18
            antialiasing: true
            scale: key.glyphScale
            opacity: key.available ? 1 : .35
            ShapePath {
                strokeWidth: -1
                fillColor: key.symbol === "play" || key.symbol === "pause" ? moon.accent : moon.ink
                PathSvg {
                    path: {
                        switch (key.symbol) {
                        case "previous": return "M4 3H6V15H4Z M14 3L7 9L14 15Z"
                        case "next": return "M12 3H14V15H12Z M4 3L11 9L4 15Z"
                        case "pause": return "M5 3H7.5V15H5Z M10.5 3H13V15H10.5Z"
                        default: return "M5 2.5L15 9L5 15.5Z"
                        }
                    }
                }
            }
        }
        MouseArea {
            id: hit
            anchors.fill: parent
            enabled: key.available
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: key.tapped()
        }
    }

    component Cover: Rectangle {
        id: cover
        property bool lunar: false
        radius: lunar ? width / 2 : 0
        color: moon.controller.raised
        clip: true
        Rectangle {
            id: lunarMask
            anchors.fill: parent
            radius: width / 2
            color: "white"
            visible: false
            layer.enabled: cover.lunar
        }
        Image {
            id: art
            anchors.fill: parent
            source: moon.player ? moon.player.trackArtUrl : ""
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            layer.enabled: cover.lunar && status === Image.Ready
            layer.effect: MultiEffect {
                maskEnabled: true
                maskSource: lunarMask
                maskThresholdMin: .5
                maskSpreadAtMin: 1
            }
        }
        EditorialText {
            anchors.centerIn: parent
            text: "♪"
            font.pixelSize: moon.compact ? 18 : 36
            color: moon.quiet
            visible: art.status !== Image.Ready
        }
        Rectangle {
            anchors.fill: parent
            color: "transparent"
            radius: cover.radius
            border.color: moon.controller.lineSoft
            border.width: 1
        }
    }

    component Play: TransportKey {
        focal: true
        symbol: moon.player && moon.player.isPlaying ? "pause" : "play"
        available: !!moon.player && moon.player.canTogglePlaying
        onTapped: if (moon.player) moon.player.togglePlaying()
    }
    component Previous: TransportKey {
        symbol: "previous"
        available: !!moon.player && moon.player.canGoPrevious
        onTapped: if (moon.player) moon.player.previous()
    }
    component Next: TransportKey {
        symbol: "next"
        available: !!moon.player && moon.player.canGoNext
        onTapped: if (moon.player) moon.player.next()
    }

    Rectangle {
        anchors.fill: parent
        enabled: !moon.controller.transitioning
        opacity: moon.controller.transitionAlpha
        transform: Scale {
            origin.x: moon.width
            origin.y: moon.height / 2
            xScale: .25 + .75 * moon.controller.transitionAlpha
            yScale: .66 + .34 * moon.controller.transitionAlpha
        }
        color: moon.paper
        border.width: 1
        border.color: moon.controller.hairline
        radius: moon.compact ? 15 : 6
        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 0
            width: moon.compact ? 18 : 34
            height: 1
            color: moon.accent
        }

        Loader {
            anchors.fill: parent
            anchors.margins: moon.compact ? 7 : 18
            sourceComponent: moon.compact ? compactContent : expandedContent
        }
    }

    Component {
        id: expandedContent
        ColumnLayout {
            spacing: 8
            Item {
                Layout.fillWidth: true
                Layout.preferredHeight: 70
                Column {
                    anchors.centerIn: parent
                    spacing: 1
                    EditorialText {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: Qt.formatTime(moon.controller.now, "HH:mm")
                        font.pixelSize: 48
                        font.weight: Font.Light
                    }
                    EditorialText {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: Qt.formatDate(moon.controller.now, "d MMMM")
                        font.family: moon.controller.cleanFont
                        font.pixelSize: 11
                        font.letterSpacing: 1.4
                        color: moon.quiet
                    }
                }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: moon.controller.toggleRail()
                }
            }
            Rule { visible: moon.mediaEnabled }
            ColumnLayout {
                visible: moon.mediaEnabled
                Layout.fillWidth: true
                spacing: 4
                Cover {
                    Layout.alignment: Qt.AlignHCenter
                    Layout.preferredWidth: 132
                    Layout.preferredHeight: 132
                }
                EditorialText {
                    Layout.fillWidth: true
                    text: moon.player ? moon.controller.trim(moon.player.trackTitle, "Unknown track") : "Nothing playing"
                    font.pixelSize: 16
                }
                EditorialText {
                    Layout.fillWidth: true
                    visible: !!moon.player
                    text: moon.player ? moon.controller.trim(moon.player.trackArtist, "Unknown artist") : ""
                    font.family: moon.controller.cleanFont
                    font.pixelSize: 11
                    color: moon.quiet
                }
                RowLayout {
                    Layout.alignment: Qt.AlignHCenter
                    spacing: 10
                    Previous {}
                    Play { Layout.preferredWidth: 32; Layout.preferredHeight: 32 }
                    Next {}
                }
            }
            Item { Layout.fillHeight: true; Layout.minimumHeight: 0 }
            Rule {}
            EditorialText {
                Layout.fillWidth: true
                Layout.preferredHeight: 18
                text: "Styles"
                font.family: moon.controller.cleanFont
                font.pixelSize: 11
                font.letterSpacing: 1
                color: styleHit.containsMouse ? moon.accent : moon.quiet
                MouseArea {
                    id: styleHit
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: moon.controller.togglePicker()
                }
            }
        }
    }

    Component {
        id: compactContent
        ColumnLayout {
            spacing: 5
            Item {
                Layout.fillWidth: true
                Layout.preferredHeight: 52
                Column {
                    anchors.centerIn: parent
                    spacing: -3
                    EditorialText {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: Qt.formatTime(moon.controller.now, "HH")
                        font.pixelSize: 24
                        lineHeightMode: Text.FixedHeight
                        lineHeight: 25
                        font.weight: Font.Light
                    }
                    EditorialText {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: Qt.formatTime(moon.controller.now, "mm")
                        font.pixelSize: 24
                        lineHeightMode: Text.FixedHeight
                        lineHeight: 25
                        font.weight: Font.Light
                        color: moon.accent
                    }
                }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: moon.controller.toggleRail()
                }
            }
            Rectangle {
                visible: moon.mediaEnabled
                Layout.alignment: Qt.AlignHCenter
                Layout.preferredWidth: 20
                Layout.preferredHeight: 1
                color: moon.controller.lineSoft
            }
            Item {
                visible: moon.mediaEnabled
                Layout.alignment: Qt.AlignHCenter
                Layout.preferredWidth: 54
                Layout.preferredHeight: 54
                Rectangle {
                    anchors.fill: parent
                    radius: width / 2
                    color: "transparent"
                    border.width: 1
                    border.color: moon.controller.lineSoft
                }
                Cover {
                    lunar: true
                    anchors.centerIn: parent
                    width: 46
                    height: 46
                }
            }
            RowLayout {
                visible: moon.mediaEnabled
                Layout.alignment: Qt.AlignHCenter
                spacing: 1
                Previous { Layout.preferredWidth: 17; Layout.preferredHeight: 26; glyphScale: .82 }
                Play { Layout.preferredWidth: 26; Layout.preferredHeight: 26; glyphScale: .9 }
                Next { Layout.preferredWidth: 17; Layout.preferredHeight: 26; glyphScale: .82 }
            }
            Item { Layout.fillHeight: true; Layout.minimumHeight: 0 }
            Rectangle {
                Layout.alignment: Qt.AlignHCenter
                Layout.preferredWidth: 20
                Layout.preferredHeight: 1
                color: moon.controller.lineSoft
            }
            EditorialText {
                Layout.fillWidth: true
                Layout.preferredHeight: 18
                text: "Styles"
                font.family: moon.controller.cleanFont
                font.pixelSize: 11
                color: compactStyleHit.containsMouse ? moon.accent : moon.quiet
                MouseArea {
                    id: compactStyleHit
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: moon.controller.togglePicker()
                }
            }
        }
    }
}
