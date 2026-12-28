pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.modules.waffle.looks

// Five colours read from the wallpaper, the song's cover, or dealt at random. A press copies one; the right button keeps
// it through the next read. Large names each and offers where they come from.
WaffleWidgetFace {
    id: root

    readonly property var colours: Array.from(root.widget.colours ?? [])
    readonly property var kept: Array.from(root.widget.kept ?? [])
    readonly property string from: String(root.widget.from ?? "wallpaper")
    property int copied: -1
    readonly property bool ready: root.colours.some(colour => String(colour).length > 0)

    Timer {
        id: copiedFade
        interval: 1400
        onTriggered: root.copied = -1
    }

    FaceHead {
        id: head
        face: root
        glyph: "palette"
        title: root.small ? Translation.tr("Palette") : root.from === "random" ? Translation.tr("Random") : root.from === "music" ? Translation.tr("From the cover") : Translation.tr("From the wallpaper")
        trailing: root.copied >= 0 ? Translation.tr("Copied") : ""
        trailingColor: root.accent

        FaceKey {
            face: root
            implicitWidth: root.dp(24)
            implicitHeight: root.dp(24)
            glyph: "shuffle"
            glyphSize: root.dp(13)
            Accessible.name: Translation.tr("Shuffle")
            onClicked: root.widget.shuffle()
        }
    }

    Row {
        id: swatches
        visible: root.ready
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: head.bottom
        anchors.topMargin: root.dp(10)
        anchors.bottom: sources.visible ? sources.top : parent.bottom
        anchors.bottomMargin: sources.visible ? root.dp(12) : 0
        spacing: root.dp(root.small ? 4 : 8)

        Repeater {
            model: 5
            delegate: MouseArea {
                id: chip
                required property int index
                readonly property string hex: String(root.colours[chip.index] ?? "")
                readonly property bool held: String(root.kept[chip.index] ?? "").length > 0

                width: (swatches.width - swatches.spacing * 4) / 5
                height: swatches.height
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                Accessible.role: Accessible.Button
                Accessible.name: chip.hex
                onClicked: mouse => {
                    if (chip.hex.length === 0) return
                    if (mouse.button === Qt.RightButton) {
                        root.widget.keep(chip.index)
                        return
                    }
                    root.widget.copy(chip.hex)
                    root.copied = chip.index
                    copiedFade.restart()
                }

                Rectangle {
                    id: tile
                    width: parent.width
                    height: parent.height - (label.visible ? label.height + root.dp(6) : 0)
                    radius: Math.max(0, Math.min(width / 2, height / 2, root.dp(root.small ? 8 : 12)))
                    color: chip.hex.length > 0 ? chip.hex : Qt.alpha(root.foreground, 0.08)
                    border.width: 1
                    border.color: Qt.alpha(root.foreground, chip.containsMouse ? 0.38 : 0.12)
                    scale: chip.pressed ? 0.96 : 1
                    Behavior on border.color { ColorAnimation { duration: Looks.effectiveDuration(100) } }
                    Behavior on color { ColorAnimation { duration: Looks.effectiveDuration(180) } }
                    Behavior on scale { NumberAnimation { duration: Looks.effectiveDuration(100) } }

                    readonly property color ink: tile.color.hslLightness > 0.6 ? "#101217" : "#F5F6F8"
                    FaceIcon {
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: root.dp(8)
                        visible: chip.held || root.copied === chip.index
                        text: root.copied === chip.index ? "check" : "pin"
                        size: root.dp(14)
                        color: tile.ink
                    }
                }
                FaceText {
                    id: label
                    anchors.bottom: parent.bottom
                    width: parent.width
                    visible: !root.small && (root.widget.showHex ?? true)
                    horizontalAlignment: Text.AlignHCenter
                    text: chip.hex.replace("#", "").toUpperCase()
                    figures: true
                    font.pixelSize: root.dp(11)
                    fontSizeMode: Text.HorizontalFit
                    minimumPixelSize: root.dp(8)
                    color: chip.containsMouse ? root.foreground : root.foregroundTertiary
                }
            }
        }
    }

    Column {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: head.bottom
        anchors.topMargin: root.dp(6)
        anchors.bottom: sources.visible ? sources.top : parent.bottom
        visible: !root.ready
        spacing: root.dp(6)
        Item {
            width: parent.width
            height: Math.max(0, parent.height - shuffleKey.height - root.dp(6))
            FaceBlank {
                face: root
                glyph: "palette"
                title: Translation.tr("Palette")
                detail: ""
            }
        }
        FaceKey {
            id: shuffleKey
            anchors.horizontalCenter: parent.horizontalCenter
            face: root
            glyph: "shuffle"
            label: Translation.tr("Random")
            onClicked: root.widget.shuffle()
        }
    }

    Row {
        id: sources
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        visible: root.large
        spacing: root.dp(6)
        Repeater {
            model: [
                { value: "wallpaper", glyph: "image", name: Translation.tr("Wallpaper") },
                { value: "music", glyph: "music", name: Translation.tr("Cover") },
                { value: "random", glyph: "shuffle", name: Translation.tr("Random") }
            ]
            delegate: FaceKey {
                required property var modelData
                face: root
                width: Math.floor((sources.width - sources.spacing * 2) / 3)
                glyph: modelData.glyph
                label: modelData.name
                lit: root.from === modelData.value
                onClicked: modelData.value === "random" ? root.widget.shuffle() : root.widget.setFamilyOption("source", modelData.value)
            }
        }
    }
}
