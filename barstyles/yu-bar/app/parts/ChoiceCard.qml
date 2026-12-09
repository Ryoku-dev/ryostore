import QtQuick

// One of a few drawn options: a card with a drawing on a patch of "screen" and
// its name below; the chosen one is outlined.
Pressable {
    id: root

    property string text
    property bool chosen: false
    // height of the screen patch, and what is drawn centred on it
    property real screenHeight: 68
    property int screenMargin: 16
    default property alias drawing: sheet.data

    Card {
        anchors.fill: parent
        look: root.look
        // the pointer draws the edge out, a choice settles it
        stroke: root.chosen ? (root.look.ink ? root.look.text : root.look.accent)
            : root.hovered ? root.look.lineStrong : root.look.line
        line: root.chosen ? 2 : root.look.galdr || root.hovered ? 1 : 0
    }
    Plate {
        x: root.screenMargin
        y: 16
        width: parent.width - 2 * root.screenMargin
        height: root.screenHeight
        look: root.look
        corner: Math.min(8, root.look.cardRadius)
        facet: 8
        fill: root.look.surface

        Item {
            id: sheet
            anchors.fill: parent
        }
    }
    Label {
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 12
        x: 12
        width: parent.width - 24
        horizontalAlignment: Text.AlignHCenter
        elide: Text.ElideRight
        look: root.look
        text: root.text
        color: root.chosen || root.hovered ? root.look.text : root.look.muted
        Behavior on color {
            enabled: !root.look.brutal
            ColorAnimation { duration: root.look.hoverMs }
        }
        font.pixelSize: 12
    }
}
