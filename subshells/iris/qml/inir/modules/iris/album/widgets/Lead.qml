import QtQuick

// How a widget of Album speaks: a figure over its two lines, at the foot of what holds it.
Item {
    id: root
    required property var leaf
    property var parts: []
    property string text: ""
    property real size: 46
    property string title: ""
    property string detail: ""
    property bool rolls: true
    property color tone: root.leaf.ink
    readonly property real figureTop: figure.y
    implicitWidth: Math.max(figure.implicitWidth, foot.implicitWidth)
    implicitHeight: figure.implicitHeight + root.leaf.face.dp(10) + foot.implicitHeight
    height: implicitHeight
    Figure { id: figure; leaf: root.leaf; parts: root.parts; text: root.text; size: root.size; room: root.width; rolls: root.rolls; tone: root.tone }
    Foot { id: foot; leaf: root.leaf; y: figure.implicitHeight + root.leaf.face.dp(10); width: root.width; title: root.title; detail: root.detail }
}
