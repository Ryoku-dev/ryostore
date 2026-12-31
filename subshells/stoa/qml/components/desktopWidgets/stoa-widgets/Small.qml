import QtQuick
import Quickshell
import "../../../kit"

// One of the nine posters, another one each day. A press shows the next.
Card {
    id: root
    pad: 1
    implicitWidth: Look.px(270); implicitHeight: Look.px(400)
    property int more: 0
    readonly property int day: opts.daily === false ? 0 : Math.floor(clock.date.getTime() / 86400000 - clock.date.getTimezoneOffset() / 1440)
    function tapped() { root.more++ }
    SystemClock { id: clock; precision: SystemClock.Hours }
    Mini { anchors.fill: parent; p: Posters.all[(root.day + root.more) % Posters.all.length] }
}
