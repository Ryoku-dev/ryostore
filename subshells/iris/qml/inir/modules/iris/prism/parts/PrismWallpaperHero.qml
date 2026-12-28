pragma ComponentBehavior: Bound
import QtQuick
import Quickshell.Widgets
import inir
import inir.services
import inir.modules.common
import inir.modules.iris.prism.core
import inir.modules.iris.prism.model
import inir.modules.iris.prism.fx
import inir.modules.iris.prism.controls

// Wallpaper opens on the person's own desktop: their picture large, the Island where it sits, and on it the two things
// people come here for, a new picture and the next one. Under it the pictures they wore before, one press each to wear
// again, and the way to all of them. No file names, no counts: the pictures say it.
Item {
    id: root

    readonly property string worn: String(Wallpapers.effectiveWallpaperPath ?? "")
    readonly property real gap: PrismTheme.dp(12)
    // As many tiles as keep each near a thumbnail's width; the last one opens every wallpaper.
    readonly property int most: Math.max(3, Math.min(6, Math.floor((root.width + root.gap) / (PrismTheme.dp(170) + root.gap)) - 1))
    readonly property var choices: PrismModel.wallpaperChoices(root.most)
    readonly property real tileW: Math.floor((root.width - root.gap * root.most) / (root.most + 1))
    readonly property real tileH: Math.round(root.tileW * 10 / 16)
    implicitHeight: desk.height + root.gap + root.tileH

    ClippingRectangle {
        id: desk
        width: root.width
        height: Math.round(Math.min(root.width * 0.45, PrismTheme.dp(380)))
        radius: PrismTheme.cardRadius
        color: PrismTheme.night
        // Under the picture, and in its place while there is none: the desktop's own colours, never a black hole.
        PrismFlow {
            anchors.fill: parent
            tint: "blue"
            seed: 0.57
            centre: Qt.point(0.62, 0.4)
            thickness: 0.6
        }
        PrismEditorialImage {
            id: picture
            anchors.fill: parent
            wallpaperPath: root.worn
            decodeWidth: Math.round(desk.width * 1.5)
            tracker: desk
        }
        // A step of smoke at the foot so the keys hold over a bright picture.
        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            height: Math.max(PrismTheme.dp(98), Math.round(parent.height * 0.42))
            gradient: Gradient {
                GradientStop { position: 0; color: "transparent" }
                GradientStop { position: 0.68; color: PrismTheme.spot }
                GradientStop { position: 1; color: PrismTheme.spot }
            }
        }
        MouseArea {
            id: deskArea
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            Accessible.role: Accessible.Button
            Accessible.name: Translation.tr("Change wallpaper")
            onClicked: PrismModel.openWallpaperGallery()
        }
        // What it is: the picture's name, or the way to a first one.
        Column {
            x: PrismTheme.dp(22)
            anchors.bottom: parent.bottom
            anchors.bottomMargin: PrismTheme.dp(22)
            width: Math.max(1, actions.x - x - PrismTheme.dp(12))
            spacing: PrismTheme.dp(2)
            PrismText {
                width: parent.width
                text: root.worn.length > 0 ? PrismModel.wallpaperName(root.worn) : Translation.tr("No wallpaper yet")
                color: PrismTheme.paper
                font.pixelSize: PrismTheme.head
                font.weight: Font.DemiBold
                elide: Text.ElideRight
            }
            PrismText {
                width: parent.width
                visible: root.worn.length === 0
                text: Translation.tr("Pick one and Shima takes its colours.")
                color: PrismTheme.paper
                opacity: 0.72 // iris-literal: secondary words on the art, the same in every scheme
                font.pixelSize: PrismTheme.small
            }
        }
        Row {
            id: actions
            anchors.right: parent.right
            anchors.rightMargin: PrismTheme.dp(20)
            anchors.bottom: parent.bottom
            anchors.bottomMargin: PrismTheme.dp(20)
            spacing: PrismTheme.dp(10)
            PrismRound {
                id: next
                anchors.verticalCenter: parent.verticalCenter
                overArt: true
                smoked: true
                implicitWidth: PrismTheme.dp(36)
                glyph: "shuffle"
                activeFocusOnTab: true
                Accessible.role: Accessible.Button
                Keys.onReturnPressed: clicked()
                Keys.onSpacePressed: clicked()
                Accessible.name: Translation.tr("Next wallpaper")
                onClicked: Wallpapers.nextWallpaper(Appearance.m3colors.darkmode, NiriService.currentOutput)
            }
            PrismPill {
                tone: "art"
                glyph: "photo_library"
                text: Translation.tr("Change wallpaper")
                onClicked: PrismModel.openWallpaperGallery()
            }
        }
    }

    // The ones worn before, then the way to all of them.
    Row {
        y: desk.height + root.gap
        spacing: root.gap
        Repeater {
            model: root.choices
            delegate: MouseArea {
                id: tile
                required property string modelData
                width: root.tileW
                height: root.tileH
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                Accessible.role: Accessible.Button
                Accessible.name: PrismModel.wallpaperName(tile.modelData)
                onClicked: PrismModel.wearWallpaper(tile.modelData)
                ClippingRectangle {
                    anchors.fill: parent
                    radius: PrismTheme.dp(16)
                    color: PrismTheme.fill
                    scale: tile.pressed ? 0.97 : 1
                    Behavior on scale { NumberAnimation { duration: PrismTheme.ms(140); easing.type: Easing.OutCubic } }
                    PrismEditorialImage {
                        id: thumb
                        anchors.fill: parent
                        wallpaperPath: tile.modelData
                        decodeWidth: PrismTheme.dp(340)
                        tracker: tile
                        opacity: tile.containsMouse ? 1 : 0.88
                        Behavior on opacity { NumberAnimation { duration: PrismTheme.ms(140); easing.type: Easing.OutCubic } }
                    }
                }
            }
        }
        MouseArea {
            id: all
            // One tile's room whatever the count: stretched over the rest of a short line it read as an empty box.
            width: root.tileW
            height: root.tileH
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            Accessible.role: Accessible.Button
            Accessible.name: Translation.tr("All wallpapers")
            activeFocusOnTab: true
            Keys.onReturnPressed: PrismModel.openWallpaperGallery()
            Keys.onSpacePressed: PrismModel.openWallpaperGallery()
            onClicked: PrismModel.openWallpaperGallery()
            Rectangle {
                anchors.fill: parent
                radius: PrismTheme.dp(16)
                // A way on, not a picture: no plate at rest, the wash only under the pointer or the keys.
                color: all.pressed ? PrismTheme.fillPress : all.containsMouse || all.activeFocus ? PrismTheme.fillHover : Qt.alpha(PrismTheme.fillHover, 0)
                border.width: all.activeFocus ? 1 : 0
                border.color: PrismTheme.navVoice
                Behavior on color { enabled: !Recolour.moving; ColorAnimation { duration: PrismTheme.ms(120); easing.type: Easing.OutCubic } }
            }
            Column {
                anchors.centerIn: parent
                spacing: PrismTheme.dp(6)
                PrismGlyph {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: "photo_library"
                    iconSize: PrismTheme.dp(22)
                    color: PrismTheme.ink
                }
                PrismText {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: Translation.tr("All wallpapers")
                    color: all.containsMouse || all.activeFocus ? PrismTheme.ink : PrismTheme.ink2
                    font.pixelSize: PrismTheme.small
                    font.weight: Font.Medium
                }
            }
        }
    }
}
