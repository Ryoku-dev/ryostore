pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.modules.ansi.style

// A reel: the window chosen stands in the middle, and the ones before and after it pass by its sides.
Item {
    id: root
    required property var host
    property bool open: false
    readonly property int count: root.host.windows.length
    readonly property int most: Math.round(Tui.clamp(64 * root.host.size, 24, Tui.cols(root.width) * 0.7))
    readonly property int sides: root.count > 4 ? 2 : 1
    readonly property var regions: Array.from({ length: frames.count }, (_, i) => frames.itemAt(i)).filter(item => item?.blurs).map(item => item.region)
    function colsOf(far: int): int { return Math.max(16, Math.round(root.most * [1, 0.62, 0.42, 0.3][Math.min(3, far)])) }
    function rowsOf(far: int): int { return Math.max(5, Math.round(root.colsOf(far) * Tui.cw * 0.6 / Tui.ch) + 2) }
    // Where a pane begins, by how far it is from the middle.
    function placeOf(way: int): int {
        const far = Math.abs(way)
        let from = Math.round((root.width - root.colsOf(0) * Tui.cw) / 2)
        if (way > 0) { from += (root.colsOf(0) + 2) * Tui.cw; for (let i = 1; i < far; i++) from += (root.colsOf(i) + 2) * Tui.cw }
        else for (let i = 1; i <= far; i++) from -= (root.colsOf(i) + 2) * Tui.cw
        return from
    }
    Repeater {
        id: frames
        model: root.host.windows
        TReveal {
            id: card
            required property var modelData
            required property int index
            // The short way round, so the last one stands before the first.
            readonly property int way: { const ahead = (card.index - root.host.at + root.count) % root.count; return ahead > root.count / 2 ? ahead - root.count : ahead }
            readonly property int far: Math.abs(card.way)
            open: root.open && card.far <= root.sides
            z: -card.far
            width: root.colsOf(card.far) * Tui.cw
            height: root.rowsOf(card.far) * Tui.ch
            x: root.placeOf(card.way)
            y: Math.round((root.height - height) / 2)
            Behavior on x { enabled: card.still && Tui.motion > 0; NumberAnimation { duration: Tui.ms(150); easing.type: Easing.OutCubic } }
            TFrame {
                anchors.fill: parent
                ground: true
                focused: card.way === 0
                raw: true
                padX: 0
                titleKind: card.way === 0 ? "inverse" : Tui.title === "inverse" ? "line" : Tui.title
                title: AppSearch.appName(card.modelData.appId)
                status: card.way === 0 ? (root.host.at + 1) + "/" + root.count : ""
                footer: card.modelData.title
                WindowPicture { anchors.fill: parent; win: card.modelData; plain: root.host.plain; chosen: card.way === 0; opacity: card.way === 0 ? 1 : 0.7 }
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
