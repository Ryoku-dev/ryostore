import QtQuick
import inir.modules.iris.style

// The line a face is laid on: a row along the top or the bottom edge, a column on a side one, everything centred across it.
Grid {
    id: line
    required property IslandFace face
    // How long it runs along the edge.
    // (A Grid with columns to spare keeps one step past its last item: it is not part of the line.)
    readonly property real along: line.face.upright ? line.implicitHeight : line.implicitWidth - line.spacing
    anchors.centerIn: parent
    anchors.horizontalCenterOffset: line.face.upright ? 0 : Math.round(line.spacing / 2)
    columns: line.face.upright ? 1 : 24
    spacing: Math.round((line.face.upright ? 7 : 10) * line.face.d)
    horizontalItemAlignment: Grid.AlignHCenter
    verticalItemAlignment: Grid.AlignVCenter
}
