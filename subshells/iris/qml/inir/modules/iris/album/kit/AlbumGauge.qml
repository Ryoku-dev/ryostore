import QtQuick
import inir.modules.common.widgets
import inir.modules.iris.style

// A level said by itself (volume, microphone, brightness): its glyph, Music's line and the figure. The Island says it in
// its own face and a bar beside itself, with this one part.
Item {
    id: root

    property string glyph: "volume_up"
    property real value: 0
    property bool muted: false
    property bool figured: true
    property real tail: Math.round(16 * IrisStyle.density)
    readonly property bool known: Number.isFinite(root.value)

    MaterialSymbol {
        id: mark
        x: root.tail
        anchors.verticalCenter: parent.verticalCenter
        // The box stays as the glyph changes with the level, so the line under it never starts elsewhere.
        width: iconSize
        horizontalAlignment: Text.AlignHCenter
        text: root.glyph
        fill: 1
        iconSize: Math.round(20 * IrisStyle.density)
        color: root.muted ? IrisStyle.textTertiary : IrisStyle.text
    }
    AlbumLevel {
        anchors.verticalCenter: parent.verticalCenter
        anchors.left: mark.right
        anchors.leftMargin: Math.round(12 * IrisStyle.density)
        anchors.right: root.figured ? figure.left : parent.right
        anchors.rightMargin: root.figured ? Math.round(12 * IrisStyle.density) : root.tail
        seekable: false
        rest: Math.round(6 * IrisStyle.density)
        value: root.muted || !root.known ? 0 : shown_
        property real shown_: root.known ? root.value : 0
        Behavior on shown_ { NumberAnimation { duration: IrisStyle.duration(140); easing.type: IrisStyle.feedbackEasing } }
    }
    AlbumWords {
        id: figure
        visible: root.figured
        anchors.right: parent.right
        anchors.rightMargin: root.tail
        anchors.verticalCenter: parent.verticalCenter
        width: Math.max(implicitWidth, Math.round(figure.font.pixelSize * 2.7))
        elide: Text.ElideNone
        horizontalAlignment: Text.AlignRight
        text: root.known ? Math.round(root.value * 100) + "%" : "—"
        color: root.muted ? IrisStyle.textTertiary : IrisStyle.text
        font.features: ({ "tnum": 1 })
    }
}
