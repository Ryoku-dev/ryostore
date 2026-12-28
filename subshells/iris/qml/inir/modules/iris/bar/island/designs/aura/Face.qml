pragma ComponentBehavior: Bound
import QtQuick
import inir
import inir.services
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.iris.style
import inir.modules.iris.components
import inir.modules.iris.widgets
import inir.modules.iris.bar.island

// Aura: the Island ringed in the spectrum, as a phone's edge lights when its assistant listens; the time in the
// middle. The colours stand still at rest and turn once round while the pointer is over the Island. The colours and
// the turn are the person's (iris.bar.faces.aura).
IslandFace {
    id: root
    edge: true
    contentWidth: root.upright ? clock.implicitHeight + Math.round(16 * root.d) : clock.implicitWidth + Math.round(12 * root.d)
    property real turn: 30
    readonly property var options: Config.options?.iris?.bar?.faces?.aura ?? ({})
    // Five stops round the ring; the sixth closes it on the first.
    readonly property var palette: IrisStyle.islandLight(String(root.options.colours ?? "spectrum"), DateTime.clock.date.getHours())
    readonly property bool hovered: aura.hovered

    HoverHandler { id: aura }
    NumberAnimation on turn {
        running: root.hovered && IrisStyle.motionEnabled && root.options.turns !== false
        from: root.turn
        to: root.turn + 360
        duration: 2400
        loops: 1
    }

    IslandRim {
        anchors.fill: parent
        corner: root.corner
        weld: root.weld
        halo: 0.28
        angle: root.turn
        stops: [[0, root.palette[0]], [0.2, root.palette[1]], [0.4, root.palette[2]], [0.6, root.palette[3]], [0.8, root.palette[4]], [1, root.palette[0]]]
    }
    IslandFaceClock { id: clock; anchors.centerIn: parent; face: root }
}
