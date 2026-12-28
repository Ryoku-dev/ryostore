pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Widgets
import inir.services
import inir.modules.common.functions
import inir.modules.nihil.style

// Every family installed, each as it looks: press one to wear it. The number on its corner is its turn on the switch
// shortcut; pressed, the family leaves that round or joins it at the end. The arrows walk them, Enter wears, Space numbers.
Column {
    id: root

    readonly property var families: Plugins.families
    readonly property real gap: NihilStyle.s(8)
    readonly property int fit: Math.max(1, Math.floor((root.width + root.gap) / (NihilStyle.s(96) + root.gap)))
    readonly property int across: Math.max(1, Math.ceil(root.families.length / Math.ceil(root.families.length / root.fit)))
    readonly property real tile: Math.floor((root.width - root.gap * (root.across - 1)) / root.across)
    property int at: Math.max(0, root.families.indexOf(Plugins.active))
    function wear(id: string): void { if (id !== Plugins.active) ShellExec.ipc("panelFamily", "set", [id]) }
    function walk(by: int): bool {
        const next = root.at + by
        if (next < 0 || next >= root.families.length) return false
        root.at = next
        return true
    }

    spacing: NihilStyle.s(12)
    activeFocusOnTab: true
    Accessible.role: Accessible.List
    Accessible.name: Translation.tr("Families")
    Keys.onLeftPressed: root.walk(-1)
    Keys.onRightPressed: root.walk(1)
    Keys.onUpPressed: event => event.accepted = root.walk(-root.across)
    Keys.onDownPressed: event => event.accepted = root.walk(root.across)
    Keys.onReturnPressed: root.wear(root.families[root.at])
    Keys.onEnterPressed: root.wear(root.families[root.at])
    Keys.onSpacePressed: Plugins.toggleInCycle(root.families[root.at])

    Grid {
        columns: root.across
        columnSpacing: root.gap
        rowSpacing: NihilStyle.s(12)

        Repeater {
            model: root.families

            delegate: MouseArea {
                id: card
                required property string modelData
                required property int index
                readonly property bool worn: Plugins.active === card.modelData
                readonly property int turn: Plugins.cycle.indexOf(card.modelData) + 1

                width: root.tile
                height: name.y + name.height
                hoverEnabled: true
                onContainsMouseChanged: if (containsMouse) root.at = card.index // Ryoku: the line below describes it
                cursorShape: Qt.PointingHandCursor
                Accessible.role: Accessible.RadioButton
                Accessible.name: Plugins.nameOf(card.modelData)
                Accessible.description: card.turn > 0 ? String(card.turn) : ""
                Accessible.checked: card.worn
                Accessible.onPressAction: root.wear(card.modelData)
                onClicked: root.wear(card.modelData)

                ClippingRectangle {
                    id: picture
                    width: parent.width
                    height: Math.round(width * 0.625)
                    radius: NihilStyle.r(14)
                    color: NihilStyle.fill
                    Image {
                        anchors.fill: parent
                        source: Plugins.picture(card.modelData)
                        sourceSize.width: 480
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                        mipmap: true
                    }
                    Rectangle {
                        anchors.fill: parent
                        color: NihilStyle.pictureShade
                        opacity: card.worn || card.containsMouse || root.activeFocus && root.at === card.index ? 0 : 0.28
                        Behavior on opacity { NumberAnimation { duration: NihilStyle.durationShort } }
                    }
                }
                NFocusRing {
                    anchors.fill: picture
                    shown: root.activeFocus && root.at === card.index
                    round: NihilStyle.r(14)
                }

                // Its turn, on the picture's corner; a plus while the shortcut passes it by.
                MouseArea {
                    id: number
                    anchors.right: picture.right
                    width: NihilStyle.s(34)
                    height: width
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Plugins.toggleInCycle(card.modelData)
                    Rectangle {
                        id: coin
                        anchors.centerIn: parent
                        width: NihilStyle.s(22)
                        height: width
                        radius: width / 2
                        color: card.turn > 0 ? NihilStyle.accent : Qt.alpha(NihilStyle.pictureShade, number.containsMouse ? 0.82 : 0.6)
                        scale: number.pressed ? 0.94 : 1
                        Behavior on color { ColorAnimation { duration: NihilStyle.durationShort } }
                        NText {
                            visible: card.turn > 0
                            anchors.centerIn: parent
                            text: String(card.turn)
                            figures: true
                            font.pixelSize: NihilStyle.textCaption
                            font.weight: Font.DemiBold
                            color: NihilStyle.accentText
                        }
                        NIcon {
                            visible: card.turn === 0
                            anchors.centerIn: parent
                            text: "add"
                            size: NihilStyle.s(13)
                            color: NihilStyle.pictureInk
                        }
                    }
                }

                Rectangle {
                    anchors.fill: name
                    radius: height / 2
                    color: card.worn ? NihilStyle.accent : "transparent"
                    Behavior on color { ColorAnimation { duration: NihilStyle.durationShort } }
                }
                NText {
                    id: name
                    y: picture.height + NihilStyle.s(6)
                    width: parent.width
                    height: NihilStyle.s(24)
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    text: Plugins.nameOf(card.modelData)
                    font.pixelSize: NihilStyle.textSmall
                    font.weight: card.worn ? Font.DemiBold : Font.Medium
                    color: card.worn ? NihilStyle.accentText : card.containsMouse ? NihilStyle.text : NihilStyle.textSecondary
                }
            }
        }
    }
    NText {
        width: parent.width
        text: Translation.tr(Plugins.taglineOf(root.families[root.at])) + "\n" + Translation.tr("Press a family to wear it. The number is its turn on the switch shortcut: press it to take the family out or put it back.")
        wrapMode: Text.WordWrap
        elide: Text.ElideNone
        font.pixelSize: NihilStyle.textSmall
        color: NihilStyle.textSecondary
    }
}
