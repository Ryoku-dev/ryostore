import QtQuick
import inir.services
import inir.modules.iris.style
import inir.modules.iris.widgets

// What every Island design (designs/<id>/Face.qml) stands on: the body it rests in, the clock's voice and the minute.
// A face is laid along its edge: a row across the top or the bottom, a column on a side one ("upright").
Item {
    id: face

    property var island: null
    property var modes: ["idle", "clock"]
    // It draws on the body's own rim, so a song's wings ride inside it (IrisIsland.faceWings).
    property bool edge: false
    // Its length along the edge.
    property real contentWidth: 0

    readonly property real d: IrisStyle.density
    readonly property bool upright: face.island?.vertical ?? false
    // The body's depth: the whole bar, or the seat a Shelf keeps for its Island.
    readonly property real h: face.island?.faceDepth ?? face.island?.compactHeight ?? 42
    // Room for two lines, one over the other.
    readonly property bool stacks: face.h >= Math.round(34 * face.d)
    // The body's corners, and the sides it is melted into.
    readonly property real corner: face.island?.faceCorner ?? Math.min(face.width, face.height) / 2
    readonly property var weld: face.island?.faceWeld ?? []
    // The side the body looks away from its edge: where a light under the glass sits.
    readonly property string foot: face.upright ? ((face.island?.rightEdge ?? false) ? "left" : "right")
        : (face.island?.bottomEdge ?? false) ? "top" : "bottom"
    readonly property real room: face.island?.faceRoom ?? Math.round(291 * face.d)
    readonly property bool nothingLook: face.island?.nothingLook ?? false
    readonly property date now: DateTime.clock.date
    readonly property int minute: Math.floor(face.now.getTime() / 60000)
    readonly property color mark: face.island?.clockAccent ?? IrisStyle.accent
    readonly property real figure: face.island?.figureSize ?? IrisStyle.typeHeadline
    readonly property string figureFace: face.nothingLook ? IrisStyle.fontDot : IrisStyle.figureFace(face.figure)
    readonly property string weekday: IrisFaceData.capitalized(Translation.locale.toString(face.now, "ddd").replace(/\./g, ""))
}
