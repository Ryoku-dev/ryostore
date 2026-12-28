pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Widgets
import inir.services
import inir.modules.common.widgets
import inir.modules.common.glyph
import inir.modules.waffle.looks

ClippingRectangle {
    id: tile

    property string title: ""
    property string picture: ""
    property bool on: false
    readonly property bool awake: tile.on || pointer.hovered || tile.activeFocus
    readonly property int pad: Lattice.space4
    signal toggled()

    implicitHeight: Lattice.s(156)
    radius: Lattice.radiusCard
    color: pointer.pressed ? Looks.settings.cardPressed : pointer.hovered || tile.activeFocus ? Looks.settings.cardHover : Looks.settings.card
    border.width: 1
    border.color: Looks.settings.cardStroke
    activeFocusOnTab: true
    Keys.onReturnPressed: tile.toggled()
    Keys.onEnterPressed: tile.toggled()
    Keys.onSpacePressed: tile.toggled()
    Accessible.role: Accessible.CheckBox
    Accessible.name: tile.title
    Accessible.checkable: true
    Accessible.checked: tile.on
    Accessible.onPressAction: tile.toggled()
    Behavior on color { animation: ColorAnimation { duration: Lattice.brisk } }

    Item {
        id: stage
        anchors.fill: parent

        ClippingRectangle {
            id: desk
            anchors.fill: parent
            color: Looks.settings.wallpaperStandIn
            StyledImage {
                id: back
                anchors.fill: parent
                fillMode: Image.PreserveAspectCrop
                source: Wallpapers.effectiveWallpaperUrl
                sourceSize.width: 512
                asynchronous: true
            }
            GlyphField {
                anchors.fill: parent
                source: back
                tracker: tile
                tint: Lattice.accent
            }
            PosterShade { id: shade; anchors.fill: parent }
            Image {
                id: shot
                readonly property real ratio: shot.implicitHeight > 0 ? shot.implicitWidth / shot.implicitHeight : 1
                width: Math.round(Math.min(desk.width - Lattice.s(24), (desk.height - head.height - Lattice.s(14)) * shot.ratio))
                height: Math.round(width / shot.ratio)
                x: Math.round((desk.width - width) / 2)
                y: head.height + Math.round((desk.height - head.height - Lattice.s(12) - height) / 2)
                source: tile.picture
                asynchronous: true
                mipmap: true
                retainWhileLoading: true
            }
        }
    }
    Item {
        id: head
        width: tile.width
        height: Lattice.s(44)
        LText {
            anchors { left: parent.left; leftMargin: tile.pad; right: mark.left; rightMargin: Lattice.space3; verticalCenter: parent.verticalCenter }
            text: tile.title
            strong: true
            color: shade.words
            elide: Text.ElideRight
        }
        Rectangle {
            id: mark
            anchors { right: parent.right; rightMargin: Lattice.space3; verticalCenter: parent.verticalCenter }
            width: Lattice.s(24)
            height: width
            radius: Lattice.radiusControl
            color: tile.on ? Lattice.accent : Qt.rgba(1, 1, 1, tile.awake ? 0.22 : 0.12)
            LIcon {
                anchors.centerIn: parent
                name: tile.on ? "checkmark" : "add"
                color: tile.on ? Looks.colors.accentFg : shade.words
                size: Lattice.s(14)
            }
        }
    }

    WFocusVisual { shown: tile.activeFocus; radius: tile.radius; margin: 0 }
    LPointer {
        id: pointer
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: tile.toggled()
    }
}
