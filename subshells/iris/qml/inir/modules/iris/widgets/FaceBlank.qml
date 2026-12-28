pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import inir.modules.common.widgets
import inir.modules.iris.style
import inir.modules.iris.components

// What a face says when it has nothing to show: a mark in its colour, what is true, what comes next. Every face's
// empty, offline and error state is this one block, centred where its content would sit; a key can follow it. Under Album it
// is only its words, on the left at the foot (`restY`), where every widget of that Design says its own.
ColumnLayout {
    id: blank
    // sized by its content: a nested layout fills its column by default and took the room meant for others
    Layout.fillHeight: false
    required property var face
    property string glyph: ""
    property bool glyphFill: false
    property string title: ""
    property string detail: ""
    property color tint: blank.face.accent
    spacing: blank.face.dp(blank.plain ? 1 : 4)

    // Keep compact faces and independent Designs in their own voice. A clear face
    // reads the wallpaper beneath this widget, which can disagree with the shell.
    readonly property bool plain: blank.face.album && !blank.face.designed
    // Where it stands in a room `space` tall: at the foot under Album, else where the face puts it.
    function restY(space: real, own: real): real { return blank.plain ? Math.round(space - blank.implicitHeight) : own }
    // Under Album, its glyph at the head of the face, as the printed widgets rest; not where a header already names it.
    property bool marked: false
    MaterialSymbol {
        id: blankMark
        parent: blank.parent
        visible: blank.plain && blank.marked && blank.visible
        x: -Math.round((iconSize - drawn.advanceWidth) / 2 + drawn.tightBoundingRect.x)
        y: -Math.round(iconSize * 0.1) // iris-literal: the air every glyph carries over it
        text: blank.glyph
        iconSize: blank.face.px(blank.face.large ? 40 : 28)
        font.weight: 300
        color: blank.face.ink
        TextMetrics { id: drawn; font: blankMark.font; text: blank.glyph }
    }
    readonly property bool lit: !blank.plain && !blank.face.small && !blank.face.nothing && !blank.face.stocked && !blank.face.designed
    Loader {
        visible: blank.lit
        active: visible
        Layout.alignment: Qt.AlignHCenter
        Layout.preferredHeight: blank.face.dp(blank.face.large ? 72 : 52)
        Layout.preferredWidth: Layout.preferredHeight * 1.5
        sourceComponent: IrisLight {
            glyph: blank.glyph
            paper: blank.face.lightBackdrop
            tint: blank.tint
            warmth: blank.face.accent2
        }
    }
    Rectangle {
        visible: !blank.lit && !blank.plain
        Layout.alignment: Qt.AlignHCenter
        Layout.preferredWidth: blank.face.dp(blank.face.large ? 52 : blank.face.small ? 34 : 40)
        Layout.preferredHeight: Layout.preferredWidth
        Layout.bottomMargin: blank.face.dp(4)
        radius: IrisStyle.capsule(width)
        color: blank.face.nothing ? "transparent" : IrisStyle.tintFill(blank.tint)
        border.width: blank.face.nothing ? Math.max(1, blank.face.dp(1.5)) : 0
        border.color: blank.face.ink
        MaterialSymbol {
            anchors.centerIn: parent
            text: blank.glyph
            fill: blank.glyphFill ? 1 : 0
            iconSize: Math.round(parent.width * 0.5)
            color: blank.tint
        }
    }
    FaceText {
        face: blank.face
        Layout.fillWidth: true
        horizontalAlignment: blank.plain ? Text.AlignLeft : Text.AlignHCenter
        text: IrisFaceData.unwidowed(blank.title)
        size: blank.plain ? 14.5 : blank.face.small ? 13 : 14
        weight: Font.DemiBold
        wrapMode: Text.Wrap
        maximumLineCount: 2
    }
    FaceText {
        face: blank.face
        visible: !blank.face.small && blank.detail.length > 0
        Layout.fillWidth: true
        horizontalAlignment: blank.plain ? Text.AlignLeft : Text.AlignHCenter
        text: IrisFaceData.unwidowed(blank.detail)
        color: blank.face.inkSecondary
        size: 12
        wrapMode: Text.Wrap
        maximumLineCount: 2
    }
}
