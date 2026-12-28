import QtQuick
import Quickshell
import inir.modules.common.widgets

PopupToolTip {
    id: root

    property bool below: !Lattice.barBottom

    anchorEdges: root.below ? Edges.Bottom : Edges.Top
    horizontalPadding: Lattice.space4
    verticalPadding: Lattice.space2 + 1
    horizontalMargin: Lattice.space3
    verticalMargin: Lattice.space3
    contentComponent: Component {
        Item {
            id: body

            property bool shown: false
            implicitWidth: Math.min(Lattice.s(320), words.implicitWidth) + root.horizontalPadding * 2
            implicitHeight: words.implicitHeight + root.verticalPadding * 2
            anchors.centerIn: parent
            opacity: body.shown ? 1 : 0
            transform: Translate { y: body.shown ? 0 : (root.below ? -Lattice.space2 : Lattice.space2) }
            Behavior on opacity { NumberAnimation { duration: Lattice.brisk; easing.type: Easing.OutCubic } }

            LSurface {
                anchors.fill: parent
                level: "flyout"
                radius: Lattice.radiusControl
                elevation: 12
                blurred: false
                color: Lattice.neutral(Lattice.dark ? 0.17 : 0.985, 1)
            }
            LText {
                id: words
                x: root.horizontalPadding
                y: root.verticalPadding
                width: Math.min(Lattice.s(320), implicitWidth)
                kind: "caption"
                text: root.text
                wrapMode: Text.Wrap
                elide: Text.ElideNone
                maximumLineCount: 4
            }
        }
    }
}
