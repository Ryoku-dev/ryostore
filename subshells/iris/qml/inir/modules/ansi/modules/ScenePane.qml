import QtQuick
import inir.services
import inir.modules.common
import inir.modules.ansi.style

// Something to look at: fire, a globe, the sea. The arrows or a click change it, space holds it still.
Pane {
    id: root
    property bool held: false
    readonly property string scene: Tui.oneOf(String(root.pick("ansi.scene", Config.options?.ansi?.scene?.name ?? "globe")), Tui.scenes)
    readonly property var names: ({ rain: "Rain", fire: "Fire", stars: "Stars", plasma: "Plasma", ring: "Ring", globe: "World", lava: "Lava", sea: "Ocean" })
    status: Translation.tr(root.names[root.scene])
    hints: "←→ " + Tui.say(Translation.tr("Change")) + "  ␣ " + Tui.say(root.held ? Translation.tr("Resume") : Translation.tr("Pause"))
    function step(by: int): void {
        if (!root.widget) Config.setNestedValue("ansi.scene.name", Tui.scenes[(Tui.scenes.indexOf(root.scene) + by + Tui.scenes.length) % Tui.scenes.length])
    }
    function key(event: var): bool {
        if (event.key === Qt.Key_Right || event.key === Qt.Key_L) root.step(1)
        else if (event.key === Qt.Key_Left || event.key === Qt.Key_H) root.step(-1)
        else if (event.key === Qt.Key_Space) root.held = !root.held
        else return false
        return true
    }
    TScene { anchors.fill: parent; scene: root.scene; running: root.live && !root.held && !GameMode.active }
    TapHandler { enabled: !root.desk; onTapped: root.step(1) }
    WheelHandler { enabled: !root.desk; onWheel: event => root.step(event.angleDelta.y > 0 ? -1 : 1) }
}
