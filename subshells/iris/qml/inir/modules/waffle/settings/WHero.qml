pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import inir.modules.common.glyph
import inir.modules.common.widgets
import inir.modules.waffle.looks

// The head of a page about the desktop: its picture stands at the far side and loses focus toward the words, with no
// frame between them. Without a picture a glyph in light takes its place. Narrow, the picture goes above and leaves down.
Item {
    id: root
    property string title: ""
    property string facts: ""
    property url picture: ""
    property string glyph: ""
    /// A drawing of one's own in the glyph's place; its alpha is the shape.
    property Component art: null
    /// What the picture does when pressed; empty keeps it a picture.
    property string pressName: ""
    default property alias content: column.data
    signal pressed()

    readonly property bool wide: root.width >= Lattice.s(540)
    readonly property bool pictured: String(root.picture).length > 0
    Layout.fillWidth: true
    // Ryoku: the narrow stage's height by value; stage.height follows this one, which loops while the page lays out.
    implicitHeight: root.wide ? Math.max(Lattice.s(212), column.implicitHeight + Lattice.space6 * 2)
        : Lattice.s(150) + column.implicitHeight + Lattice.space4

    Item {
        id: stage
        anchors.right: parent.right
        width: root.wide ? Math.round(root.width * 0.64) : root.width
        height: root.wide ? root.height : Lattice.s(150)
        activeFocusOnTab: activeFocus || root.pictured && root.pressName.length > 0
        Accessible.role: Accessible.Link
        Accessible.ignored: !activeFocusOnTab
        Accessible.name: root.pressName
        Keys.onReturnPressed: root.pressed()
        Keys.onEnterPressed: root.pressed()
        Keys.onSpacePressed: root.pressed()

        StyledImage {
            id: photo
            anchors.fill: parent
            source: root.picture
            fillMode: Image.PreserveAspectCrop
            verticalAlignment: Image.AlignTop
            asynchronous: true
            retainWhileLoading: true
            sourceSize.width: 1000
        }
        GlyphDissolve {
            surface: "settings"
            anchors.fill: parent
            source: photo
            visible: root.pictured
            opacity: photo.painted ? 1 : 0
            way: root.wide ? 180 : 90
            start: root.wide ? 0.42 : 0.4
            end: 1
            radius: Lattice.radiusPanel
            points: 0
            ragged: 0.06
            Behavior on opacity { NumberAnimation { duration: Lattice.slow; easing.type: Easing.OutCubic } }
        }
        LLight {
            anchors.fill: parent
            visible: !root.pictured && (root.art !== null || root.glyph.length > 0)
            icon: root.pictured || root.art ? "" : root.glyph
            art: root.pictured ? null : root.art ?? (icon.length > 0 ? vector : null)
            centre: Qt.point(0.72, 0.54)
            reach: 1.05
            way: 180
            calmLeft: 0.3
            awake: hand.hovered
        }
        LPointer {
            id: hand
            x: Math.round(parent.width * (root.wide ? 0.35 : 0))
            width: parent.width - x
            height: parent.height
            enabled: root.pressName.length > 0
            cursorShape: Qt.PointingHandCursor
            onClicked: root.pressed()
        }
        LFocusRing { shown: stage.activeFocus; round: Lattice.radiusPanel }
    }
    ColumnLayout {
        id: column
        y: root.wide ? Math.round((root.height - height) / 2) : stage.height
        width: root.wide ? Math.min(Lattice.s(360), Math.round(root.width * 0.48)) : root.width
        spacing: Lattice.space2
        LText {
            Layout.fillWidth: true
            text: root.title
            kind: "title"
            Accessible.role: Accessible.Heading
        }
        LText {
            Layout.fillWidth: true
            text: root.facts
            color: Lattice.textSecondary
            elide: Text.ElideMiddle
        }
    }
}
