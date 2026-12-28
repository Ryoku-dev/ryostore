pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.modules.ansi.style

// The windows one over another, the chosen one in front and the title of each showing over the one before it.
Item {
    id: root
    required property var host
    property bool open: false
    readonly property int count: root.host.windows.length
    readonly property int behind: Math.min(7, root.count - 1)
    readonly property int cols: Math.max(24, Math.min(Math.round(96 * root.host.size), Tui.cols(root.width * 0.86) - root.behind * 3))
    readonly property int rows: Math.max(7, Math.min(Tui.rows(root.height * 0.86) - root.behind, Math.round(root.cols * Tui.cw * 0.6 / Tui.ch) + 2))
    readonly property var regions: Array.from({ length: cards.count }, (_, i) => cards.itemAt(i)).filter(item => item?.blurs).map(item => item.region)
    readonly property int fromX: Tui.snapW((root.width - (root.cols + root.behind * 3) * Tui.cw) / 2)
    readonly property int fromY: Tui.snapH((root.height - (root.rows + root.behind) * Tui.ch) / 2) + root.behind * Tui.ch

    Repeater {
        id: cards
        model: root.host.windows
        TReveal {
            id: card
            required property var modelData
            required property int index
            readonly property int depth: (card.index - root.host.at + root.count) % root.count
            open: root.open && card.depth <= 7
            z: -card.depth
            width: root.cols * Tui.cw
            height: root.rows * Tui.ch
            x: root.fromX + Math.min(7, card.depth) * Tui.cw * 3
            y: root.fromY - Math.min(7, card.depth) * Tui.ch
            Behavior on x { enabled: card.still; NumberAnimation { duration: Tui.ms(130); easing.type: Easing.OutCubic } }
            Behavior on y { enabled: card.still; NumberAnimation { duration: Tui.ms(130); easing.type: Easing.OutCubic } }
            TFrame {
                anchors.fill: parent
                ground: true
                groundColor: Qt.alpha(Tui.bg, Math.max(0.94, Tui.opacity))
                focused: card.depth === 0
                raw: true
                padX: 0
                titleKind: card.depth === 0 ? "inverse" : Tui.title === "inverse" ? "line" : Tui.title
                titleSide: "left"
                title: AppSearch.appName(card.modelData.appId) + (card.depth === 0 ? "" : "  " + card.modelData.title)
                status: card.depth === 0 ? (root.host.at + 1) + "/" + root.count : ""
                footer: card.depth === 0 ? card.modelData.title : ""
                Loader {
                    anchors.fill: parent
                    active: card.depth <= 1 || item !== null && card.depth < 7
                    sourceComponent: WindowPicture { win: card.modelData; plain: root.host.plain; chosen: card.depth === 0 }
                }
            }
            THand {
                anchors.fill: parent
                acceptedButtons: Qt.LeftButton | Qt.MiddleButton
                Accessible.role: Accessible.ListItem
                Accessible.name: card.modelData.title
                onClicked: mouse => mouse.button === Qt.MiddleButton ? root.host.shut(card.index) : root.host.take(card.index)
            }
        }
    }
}
