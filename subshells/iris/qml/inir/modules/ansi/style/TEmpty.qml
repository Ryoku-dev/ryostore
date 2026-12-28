import QtQuick

// What a place says when there is nothing in it: a drawing where there is room for one, a line, and what puts it right.
Column {
    id: root

    property string say: ""
    property string drawing: ""
    property string cure: ""        // the word of the button under it
    property bool on: false         // Enter presses it
    // The room it stands in.
    property int cols: Tui.cols(root.parent?.width ?? 0)
    property int rows: Tui.rows(root.parent?.height ?? 0)
    readonly property int tall: 7 + (root.cure.length > 0 ? 2 : 0)
    readonly property bool drawn: root.drawing.length > 0 && root.cols >= 20 && root.rows >= root.tall
    signal cured()

    width: root.cols * Tui.cw
    TSprite {
        visible: root.drawn
        x: Tui.snapW((parent.width - width) / 2)
        name: root.drawing
    }
    Item { width: 1; height: Tui.ch; visible: root.drawn && root.rows > root.tall }
    TText { width: parent.width; horizontalAlignment: Text.AlignHCenter; label: true; say: root.say; color: Tui.dim; wrapMode: Text.WordWrap; maximumLineCount: 3 }
    Item { width: 1; height: Tui.ch; visible: root.cure.length > 0 }
    TButton { anchors.horizontalCenter: parent.horizontalCenter; visible: root.cure.length > 0; focusable: false; on: root.on; label: root.cure; onClicked: root.cured() }
}
