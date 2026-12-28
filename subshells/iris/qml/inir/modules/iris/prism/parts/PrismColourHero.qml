pragma ComponentBehavior: Bound
import QtQuick
import inir.services
import inir.modules.iris.style
import inir.modules.iris.prism.core
import inir.modules.iris.prism.model
import inir.modules.iris.prism.fx
import inir.modules.iris.prism.controls

// Colour's head (his 11-18: "más énfasis en la estética visual de acentos y colores", "menos colorcitos locos"): each
// colour iRiS wears drawn as light, the page's own art lit in that one colour over the page.
// Each says its role, its name and what it is now, and a press goes to its group.
Item {
    id: root
    signal pickGroup(string title)

    readonly property real gap: PrismTheme.dp(10)
    readonly property bool compact: root.width < PrismTheme.dp(720) * IrisStyle.typeScale
    readonly property real cardHeight: Math.max(PrismTheme.dp(root.compact ? 112 : PrismTheme.tones ? 160 : 206),
        PrismTheme.dp(root.compact ? 28 : PrismTheme.tones ? 90 : 108) + 2 * PrismTheme.body + PrismTheme.head + PrismTheme.small)
    implicitHeight: root.compact ? root.cardHeight * root.roles.length + root.gap * (root.roles.length - 1) : root.cardHeight

    readonly property var roles: [
        { group: "Accent", name: "Accent", use: "Switches, levels, the chosen", path: "iris.appearance.accent" },
        { group: "Highlight", name: "Highlight", use: "The glanced detail", path: "iris.appearance.highlight" },
        { group: "Signal", name: "Signal", use: "Live, urgent, final", path: "iris.appearance.signal" }
    ].filter(role => role.group !== "Highlight" || !IrisStyle.mono)

    Flow {
        width: root.width
        spacing: root.gap
        Repeater {
            model: root.roles
            delegate: Item {
                id: card
                required property var modelData
                required property int index
                readonly property var row: PrismModel.find(card.modelData.path)
                readonly property string said: { const _ = PrismModel.revision; return card.row ? PrismModel.sayNow(card.row) : "" }
                // Read here, not through a getter on the model: a Repeater copies its model's entries once, so a getter
                // there froze the card in the colour it had when Settings opened.
                readonly property color c: card.modelData.group === "Accent" ? IrisStyle.accent
                    : card.modelData.group === "Highlight" ? IrisStyle.secondaryAccent : IrisStyle.signal
                width: root.compact ? root.width : Math.floor((root.width - root.gap * (root.roles.length - 1)) / root.roles.length)
                height: root.cardHeight

                PrismFlow {
                    width: root.compact ? parent.width * 0.43 : parent.width
                    anchors.right: parent.right
                    height: root.compact ? parent.height : Math.max(1, words.y + PrismTheme.dp(12))
                    radius: PrismTheme.cardRadius
                    palette: [Qt.darker(card.c, 1.35), card.c, Qt.lighter(card.c, 1.22)]
                    seed: 0.17 + card.index * 0.31
                    // The sample melts into the sheet before the words, including over glass.
                    bare: true
                    centre: root.compact ? Qt.point(0.74, 0.48) : Qt.point(0.54, 0.32)
                    thickness: root.compact ? 0.86 : 0.94
                    fade: root.compact ? 1 : 0.57
                    side: root.compact ? 0.68 : 0
                }
                Rectangle {
                    anchors.fill: parent
                    radius: PrismTheme.cardRadius
                    color: "transparent"
                    border.width: hit.activeFocus ? PrismTheme.dp(2) : 0
                    border.color: PrismTheme.accentInk
                }
                Column {
                    id: words
                    x: PrismTheme.tones ? 0 : PrismTheme.dp(12)
                    y: root.compact ? Math.round((card.height - height) / 2) : Math.round(card.height * 0.49)
                    width: (root.compact ? parent.width * 0.6 : parent.width) - 2 * x
                    spacing: PrismTheme.dp(3)
                    PrismText {
                        width: parent.width
                        text: Translation.tr(card.modelData.name)
                        color: PrismTheme.ink
                        font.pixelSize: PrismTheme.body
                        font.weight: Font.DemiBold
                    }
                    PrismText {
                        width: parent.width
                        visible: card.said.length > 0
                        text: card.said
                        color: PrismTheme.ink
                        font.pixelSize: PrismTheme.head
                        wrapMode: Text.Wrap
                        maximumLineCount: 2
                        font.weight: Font.Bold
                    }
                    PrismText {
                        width: parent.width
                        text: Translation.tr(card.modelData.use)
                        color: PrismTheme.ink2
                        font.pixelSize: PrismTheme.small
                        wrapMode: Text.Wrap
                        maximumLineCount: 2
                    }
                }
                Rectangle {
                    anchors.fill: parent
                    radius: PrismTheme.cardRadius
                    color: PrismTheme.fillPress
                    opacity: hit.pressed ? 1 : hit.containsMouse ? 0.45 : 0
                    Behavior on opacity { NumberAnimation { duration: PrismTheme.ms(120); easing.type: Easing.OutCubic } }
                }
                MouseArea {
                    id: hit
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    Accessible.role: Accessible.Button
                    Accessible.name: Translation.tr(card.modelData.name) + ", " + card.said
                    Accessible.onPressAction: root.pickGroup(card.modelData.group)
                    activeFocusOnTab: true
                    Keys.onSpacePressed: root.pickGroup(card.modelData.group)
                    Keys.onReturnPressed: root.pickGroup(card.modelData.group)
                    onClicked: root.pickGroup(card.modelData.group)
                }
            }
        }
    }
}
