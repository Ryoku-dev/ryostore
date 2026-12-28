pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.modules.common
import inir.modules.ansi.style

// The snake, on the grid the desktop is written on. The arrows turn it, space starts and holds.
Pane {
    id: root
    readonly property int across: Math.max(8, Math.floor(root.cols / 2))
    readonly property int down: Math.max(6, root.rows)
    readonly property int best: Config.options?.ansi?.snake?.best ?? 0
    property var body: []
    property point way: Qt.point(1, 0)
    property var turns: []
    property point food: Qt.point(0, 0)
    property bool going: false
    property bool lost: false
    readonly property int score: Math.max(0, root.body.length - 4)
    status: root.score + " / " + root.best
    hints: "←↑↓→  ␣ " + (root.going ? Translation.tr("Pause") : Translation.tr("Start"))
    onActiveChanged: if (!root.active) root.going = false
    onAcrossChanged: root.lay()
    onDownChanged: root.lay()
    Component.onCompleted: root.lay()
    function lay(): void {
        const y = Math.floor(root.down / 2), x = Math.floor(root.across / 3)
        root.body = [0, 1, 2, 3].map(i => Qt.point(x - i, y))
        root.way = Qt.point(1, 0)
        root.turns = []
        root.lost = false
        root.going = false
        root.feed()
    }
    function feed(): void {
        const free = []
        for (let y = 0; y < root.down; y++) for (let x = 0; x < root.across; x++) if (!root.body.some(part => part.x === x && part.y === y)) free.push(Qt.point(x, y))
        root.food = free[Math.floor(Math.random() * free.length)] ?? Qt.point(-1, -1)
    }
    function turn(x: int, y: int): void {
        const last = root.turns[root.turns.length - 1] ?? root.way
        if (last.x === -x && last.y === -y || last.x === x && last.y === y || root.turns.length > 2) return
        root.turns = root.turns.concat([Qt.point(x, y)])
        if (!root.lost) root.going = true
    }
    function flip(): void { if (root.lost) root.lay(); root.going = !root.going }
    function key(event: var): bool {
        switch (event.key) {
        case Qt.Key_Left: case Qt.Key_H: root.turn(-1, 0); return true
        case Qt.Key_Right: case Qt.Key_L: root.turn(1, 0); return true
        case Qt.Key_Up: case Qt.Key_K: root.turn(0, -1); return true
        case Qt.Key_Down: case Qt.Key_J: root.turn(0, 1); return true
        case Qt.Key_Space: case Qt.Key_Return: root.flip(); return true
        }
        return false
    }
    Timer {
        interval: Math.max(60, 140 - root.score * 2)
        repeat: true
        running: root.going && root.active && root.live
        onTriggered: {
            if (root.turns.length > 0) { root.way = root.turns[0]; root.turns = root.turns.slice(1) }
            const head = Qt.point((root.body[0].x + root.way.x + root.across) % root.across, (root.body[0].y + root.way.y + root.down) % root.down)
            const ate = head.x === root.food.x && head.y === root.food.y
            const rest = ate ? root.body : root.body.slice(0, -1)
            if (rest.some(part => part.x === head.x && part.y === head.y)) {
                root.going = false
                root.lost = true
                if (root.score > root.best) Config.setNestedValue("ansi.snake.best", root.score)
                return
            }
            root.body = [head].concat(rest)
            if (ate) root.feed()
        }
    }
    Rectangle { width: root.across * 2 * Tui.cw; height: root.down * Tui.ch; color: Qt.alpha(Tui.fg, 0.03) }
    Rectangle { x: root.food.x * 2 * Tui.cw; y: root.food.y * Tui.ch; width: Tui.cw * 2; height: Tui.ch; color: Tui.red }
    Repeater {
        model: root.body.length
        Rectangle {
            required property int index
            readonly property point spot: root.body[index] ?? Qt.point(-9, -9)
            x: spot.x * 2 * Tui.cw
            y: spot.y * Tui.ch
            width: Tui.cw * 2
            height: Tui.ch
            color: root.lost ? Tui.dim : index === 0 ? Tui.fg : Tui.accent
        }
    }
    TText { anchors.centerIn: parent; visible: root.lost; say: " " + Tui.say(Translation.tr("It bit itself: %1").arg(root.score)) + " "; font.bold: true; Rectangle { z: -1; anchors.fill: parent; color: Tui.bg } }
    TapHandler { enabled: !root.desk; onTapped: root.flip() }
}
