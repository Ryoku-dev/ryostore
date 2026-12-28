pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Widgets
import inir.services
import inir.modules.nihil.style

// The accents as swatches, drawn on the sheet or over a picture: white is the text colour, the wallpaper accent shows the
// picture it comes from. With the keys, Left and Right move the choice.
Item {
    id: root

    required property var host
    property real availableWidth: 0
    readonly property real gap: NihilStyle.s(7)
    readonly property real diameter: Math.max(18, Math.min(NihilStyle.s(34), root.availableWidth > 0
        ? Math.floor((root.availableWidth - root.gap * (root.accents.length - 1)) / root.accents.length) : NihilStyle.s(34)))

    readonly property string chosen: NihilStyle.accentName
    readonly property var accents: [
        { id: "white", word: Translation.tr("White") },
        { id: "blue", word: Translation.tr("Blue") },
        { id: "green", word: Translation.tr("Green") },
        { id: "orange", word: Translation.tr("Orange") },
        { id: "yellow", word: Translation.tr("Yellow") },
        { id: "wallpaper", word: Translation.tr("From the wallpaper") },
        { id: "custom", word: Translation.tr("Custom") }
    ]
    readonly property int at: root.accents.findIndex(item => item.id === root.chosen)
    function step(by: int): void {
        const next = root.accents[NihilStyle.clamp(root.at + by, 0, root.accents.length - 1)]
        if (next && next.id !== root.chosen) root.host.write("look.accent", next.id)
    }

    implicitWidth: row.implicitWidth
    implicitHeight: row.implicitHeight
    activeFocusOnTab: true
    Keys.onLeftPressed: root.step(-1)
    Keys.onRightPressed: root.step(1)
    Keys.onReturnPressed: if (root.chosen === "custom") root.host.pickAccent()
    Keys.onSpacePressed: if (root.chosen === "custom") root.host.pickAccent()
    Accessible.role: Accessible.List
    Accessible.name: Translation.tr("Accent")

    Row {
        id: row
        spacing: root.gap

        Repeater {
            model: root.accents

            MouseArea {
                id: swatch
                required property var modelData
                readonly property bool here: root.chosen === swatch.modelData.id
                readonly property string colour: NihilStyle.accents[swatch.modelData.id] ?? ""

                width: root.diameter
                height: width
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                Accessible.role: Accessible.RadioButton
                Accessible.name: swatch.modelData.word
                Accessible.checked: swatch.here
                onClicked: swatch.modelData.id === "custom" ? root.host.pickAccent() : root.host.write("look.accent", swatch.modelData.id)

                Rectangle {
                    anchors.fill: parent
                    radius: width / 2
                    color: "transparent"
                    border.width: swatch.here ? 2 : 0
                    border.color: NihilStyle.text
                }
                ClippingRectangle {
                    anchors.fill: parent
                    anchors.margins: swatch.here ? NihilStyle.s(4) : swatch.containsMouse ? NihilStyle.s(1) : NihilStyle.s(2)
                    radius: width / 2
                    color: swatch.modelData.id === "custom" ? NihilStyle.customAccent : swatch.colour || NihilStyle.pictureInk
                    Behavior on anchors.margins { NumberAnimation { duration: NihilStyle.durationShort } }
                    NWallpaperPreview {
                        anchors.fill: parent
                        visible: swatch.modelData.id === "wallpaper"
                    }
                    NIcon {
                        anchors.centerIn: parent
                        visible: swatch.modelData.id === "custom"
                        text: "edit"
                        size: Math.min(NihilStyle.s(14), parent.width * 0.58)
                        color: NihilStyle.inkFor(NihilStyle.customAccent)
                    }
                }
            }
        }
    }
    NFocusRing { gap: NihilStyle.s(5); round: height / 2 }
}
