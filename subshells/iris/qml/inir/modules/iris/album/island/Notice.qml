import QtQuick
import inir.modules.iris.style
import inir.modules.iris.album.kit

// A notice hung under a bar, said as the Island's own face says it: its picture, its two lines, and how far it has gone
// along the foot. It asks for the room its words take.
Item {
    id: root

    property var event: ({})
    property real maxWidth: 400 * root.d
    // Drives the hair, so it fills as the notice lands.
    property bool live: false
    readonly property real d: IrisStyle.density
    readonly property real tile: Math.round(root.height * 0.7)
    readonly property real lead: Math.round((root.height - root.tile) / 2)
    readonly property real gap: Math.round(10 * root.d)
    readonly property real tail: Math.round(18 * root.d)
    readonly property real share: Number(root.event?.value ?? -1)
    // A level is read in figures; an event coming or a job ending only fills.
    readonly property bool figured: root.share >= 0 && !["soon", "kept", "done"].includes(String(root.event?.kind ?? ""))
    readonly property bool alarmed: Boolean(root.event?.failed) || Qt.colorEqual(root.event?.tint ?? "transparent", IrisStyle.danger)
        || Qt.colorEqual(root.event?.tint ?? "transparent", IrisStyle.warning)
    readonly property real figureRoom: root.figured ? root.gap + Math.ceil(figure.implicitWidth) : 0
    implicitWidth: Math.ceil(Math.min(root.maxWidth, 400 * root.d,
        Math.max(168 * root.d, root.lead + root.tile + root.gap + Math.ceil(Math.max(name.implicitWidth, detail.implicitWidth)) + root.figureRoom + root.tail)))

    AlbumPlate {
        id: plate
        x: root.lead
        y: root.lead
        width: root.tile
        height: root.tile
        share: 0.5
        source: String(root.event?.image ?? "")
        glyph: String(root.event?.icon ?? "") === "lan" ? "settings_ethernet" : String(root.event?.icon ?? "notifications")
        live: true
        tint: root.alarmed ? root.event.tint : "transparent"
    }
    Column {
        x: root.lead + root.tile + root.gap
        width: root.width - x - root.tail - root.figureRoom
        anchors.verticalCenter: parent.verticalCenter
        AlbumWords { id: name; width: parent.width; text: String(root.event?.title ?? "") }
        AlbumWords { id: detail; visible: text.length > 0; width: parent.width; voice: "detail"; text: String(root.event?.detail ?? ""); font.features: ({ "tnum": 1 }) }
    }
    AlbumWords {
        id: figure
        visible: root.figured
        anchors.right: parent.right
        anchors.rightMargin: root.tail
        anchors.verticalCenter: parent.verticalCenter
        text: Math.round(root.share * 100) + "%"
        font.features: ({ "tnum": 1 })
    }
    Rectangle {
        visible: root.share >= 0
        x: Math.round(root.height * 0.34)
        y: root.height - height
        width: root.width - 2 * x
        height: Math.max(2, Math.round(2 * root.d))
        radius: height / 2
        color: IrisStyle.fillHover
        Rectangle {
            width: Math.round(parent.width * Math.max(0, Math.min(1, root.live ? root.share : 0)))
            height: parent.height
            radius: height / 2
            color: root.alarmed ? root.event.tint : IrisStyle.accent
            Behavior on width { enabled: root.live; NumberAnimation { duration: IrisStyle.duration(620); easing.type: Easing.BezierSpline; easing.bezierCurve: IrisStyle.moveCurve } }
        }
    }
}
