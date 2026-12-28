import QtQuick

// A widget of Album with nothing to show: its mark at the head, what is true and what comes next at the foot.
Item {
    id: root
    required property var leaf
    property string glyph: ""
    property string title: ""
    property string detail: ""
    anchors.fill: parent
    Mark { leaf: root.leaf; flush: true; text: root.glyph; size: root.leaf.face.large ? 40 : 28 }
    Foot { leaf: root.leaf; y: parent.height - height; width: parent.width; lines: 2; title: root.title; detail: root.detail }
}
