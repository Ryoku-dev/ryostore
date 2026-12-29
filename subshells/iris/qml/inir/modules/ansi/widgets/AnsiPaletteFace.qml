pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.modules.common.functions
import inir.modules.ansi.style

// Five colours from the wallpaper, the cover or a throw of the dice. A press copies one, the right button keeps it.
AnsiFace {
    id: root
    readonly property var colours: Array.from(root.widget.colours ?? [])
    readonly property var kept: Array.from(root.widget.kept ?? [])
    readonly property string source: String(root.widget.from ?? "wallpaper")
    property int copied: -1
    Timer { id: fade; interval: 1400; onTriggered: root.copied = -1 }
    title: Translation.tr("Palette")
    status: Tui.say(root.copied >= 0 ? Translation.tr("Copied") : root.source === "random" ? Translation.tr("Random") : root.source === "music" ? Translation.tr("Cover") : Translation.tr("Wallpaper"))
    readonly property bool named: root.cols >= 38
    readonly property int each: Math.floor(root.cols / 5)

    Row {
        id: row
        Repeater {
            model: 5
            THand {
                id: chip
                required property int index
                readonly property string hex: String(root.colours[chip.index] ?? "")
                readonly property bool held: String(root.kept[chip.index] ?? "").length > 0
                width: (root.each + (chip.index < root.cols % 5 ? 1 : 0)) * Tui.cw
                height: (root.rows - (root.named ? 1 : 0) - (root.large ? 2 : 0)) * Tui.ch
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                Accessible.role: Accessible.Button
                Accessible.name: chip.hex
                onClicked: mouse => {
                    if (chip.hex.length === 0) return
                    if (mouse?.button === Qt.RightButton) { root.widget.keep(chip.index); return }
                    root.widget.copy(chip.hex)
                    root.copied = chip.index
                    fade.restart()
                }
                Rectangle {
                    id: tile
                    anchors.fill: parent
                    color: chip.hex.length > 0 ? chip.hex : Tui.track
                    Behavior on color { ColorAnimation { duration: Tui.ms(320) } }
                    TText {
                        anchors.centerIn: parent
                        visible: chip.held || root.copied === chip.index || chip.over
                        say: root.copied === chip.index ? "ok" : chip.held ? "[*]" : ""
                        color: ColorUtils.contrastRatio(tile.color, "#101010") > 4.5 ? "#101010" : "#f5f5f5"
                        font.bold: true
                    }
                }
                TText {
                    y: parent.height
                    visible: root.named
                    width: parent.width
                    say: chip.hex.toLowerCase()
                    color: chip.over ? Tui.fg : Tui.dim
                }
            }
        }
    }
    TSegmented {
        visible: root.large
        anchors.bottom: parent.bottom
        width: Math.min(implicitWidth, parent.width)
        focusable: false
        accessibleName: Translation.tr("Colours from")
        current: root.source
        options: [{ value: "wallpaper", label: Translation.tr("Wallpaper") }, { value: "music", label: Translation.tr("Cover") }, { value: "random", label: Translation.tr("Random") }]
        onPicked: value => value === "random" ? root.widget.shuffle() : root.widget.setFamilyOption("source", value)
    }
}
