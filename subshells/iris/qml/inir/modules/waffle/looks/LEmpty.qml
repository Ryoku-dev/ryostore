import QtQuick

// What a surface shows while it has nothing: its glyph in light, a line that says so and one that says what comes.
Column {
    id: root
    property string icon: ""
    property string title: ""
    property string note: ""
    /// The glyph's height; it steps aside where there is no room.
    property real art: Lattice.s(108)

    width: Lattice.s(300)
    spacing: Lattice.space1

    LEmptyIcon {
        anchors.horizontalCenter: parent.horizontalCenter
        visible: root.icon.length > 0 && root.art > 0
        width: Math.round(root.art * 1.5)
        height: illustrated ? root.art : Math.min(root.art, Lattice.s(44))
        icon: root.icon
    }
    LText {
        width: parent.width
        horizontalAlignment: Text.AlignHCenter
        text: root.title
        strong: true
        wrapMode: Text.Wrap
    }
    LText {
        width: parent.width
        visible: root.note.length > 0
        horizontalAlignment: Text.AlignHCenter
        text: root.note
        kind: "caption"
        color: Lattice.textSecondary
        wrapMode: Text.Wrap
    }
}
