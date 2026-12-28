pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Widgets
import inir.services
import inir.modules.common
import inir.modules.common.glyph
import inir.modules.waffle.looks

// A colour theme as the desktop it makes: a window, the taskbar and its accent in that theme's own colours, over the
// wallpaper when the theme takes its colours from it. The worn one takes an accent stroke and a check beside its name.
Item {
    id: tile
    required property var preset
    property bool previewOnly: false
    readonly property int rim: tile.previewOnly ? Lattice.s(6) : Lattice.space2
    readonly property bool worn: ThemeService.currentTheme === tile.preset.id
    readonly property bool fromWallpaper: !tile.preset.colors
    readonly property real u: Math.max(1, stage.height / 100)

    function tone(key: string, fallback: string): color {
        if (tile.worn || tile.fromWallpaper) return Appearance.m3colors[key] ?? fallback
        if (tile.preset.colors === "custom") return Config.options?.appearance?.customTheme?.[key] ?? fallback
        return tile.preset.colors[key] ?? fallback
    }
    readonly property color ground: tile.tone("m3background", "#101014")
    readonly property color pane: tile.tone("m3surfaceContainer", "#1c1c22")
    readonly property color paneHigh: tile.tone("m3surfaceContainerHigh", "#26262e")
    readonly property color words: tile.tone("m3onSurface", "#f0f0f4")
    readonly property color primary: tile.tone("m3primary", "#6ea8fe")
    readonly property color secondary: tile.tone("m3secondary", "#9aa7bd")
    readonly property color tertiary: tile.tone("m3tertiary", "#c9a3e0")

    function wear(): void { ThemeService.setTheme(tile.preset.id) }

    implicitHeight: tile.previewOnly ? Lattice.s(196) : stage.height + name.implicitHeight + description.implicitHeight + Lattice.space6 + Lattice.space2
    activeFocusOnTab: activeFocus || !tile.previewOnly
    Accessible.ignored: tile.previewOnly
    Keys.onReturnPressed: tile.wear()
    Keys.onEnterPressed: tile.wear()
    Keys.onSpacePressed: tile.wear()
    Accessible.role: Accessible.RadioButton
    Accessible.name: tile.preset.name ?? ""
    Accessible.description: tile.preset.description ?? ""
    Accessible.checked: tile.worn
    Accessible.onPressAction: tile.wear()

    Rectangle {
        anchors.fill: parent
        radius: Lattice.radiusCard
        color: tile.previewOnly ? "#101010" : pointer.pressed ? Looks.settings.cardPressed : pointer.hovered ? Looks.settings.cardHover : Looks.settings.card
        border.width: !tile.previewOnly && tile.worn ? 2 : 1
        border.color: !tile.previewOnly && tile.worn ? Lattice.accent : Lattice.strokeCard
        Behavior on color { animation: ColorAnimation { duration: Lattice.brisk } }
    }

    ClippingRectangle {
        id: stage
        x: tile.rim
        y: tile.rim
        width: Math.max(0, tile.width - 2 * tile.rim)
        height: tile.previewOnly ? Math.max(0, tile.height - 2 * tile.rim) : Math.round(width * 9 / 16)
        radius: Lattice.radiusControl
        color: tile.ground

        Image {
            id: back
            visible: tile.previewOnly || tile.fromWallpaper
            anchors.fill: parent
            source: visible ? Wallpapers.effectiveWallpaperUrl : ""
            sourceSize.width: tile.previewOnly ? 616 : 360
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
        }
        GlyphField {
            anchors.fill: parent
            source: back
            tracker: tile
            active: back.visible
            tint: Lattice.accent
        }
        // A theme with colours of its own lights its ground with them.
        Rectangle {
            visible: !tile.previewOnly && !tile.fromWallpaper
            anchors.fill: parent
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0.1; color: "transparent" }
                GradientStop { position: 0.75; color: Qt.alpha(tile.tertiary, 0.2) }
                GradientStop { position: 1; color: Qt.alpha(tile.primary, 0.48) }
            }
        }

        Rectangle {
            id: pane
            x: 11 * tile.u
            y: 14 * tile.u
            width: parent.width - 2 * x
            height: 56 * tile.u
            radius: 5 * tile.u
            color: tile.pane
            border.width: 1
            border.color: Qt.alpha(tile.words, 0.1)
            Rectangle {
                id: miniSidebar
                width: parent.width * 0.27
                height: parent.height
                radius: parent.radius
                color: tile.paneHigh
                Repeater {
                    model: 4
                    Rectangle {
                        required property int index
                        x: 5 * tile.u
                        y: (9 + index * 10) * tile.u
                        width: miniSidebar.width - 2 * x
                        height: 5 * tile.u
                        radius: height / 2
                        color: index === 1 ? tile.primary : Qt.alpha(tile.words, 0.2)
                    }
                }
            }
            Column {
                x: parent.width * 0.27 + 8 * tile.u
                y: 9 * tile.u
                spacing: 5 * tile.u
                Rectangle { width: pane.width * 0.3; height: 6 * tile.u; radius: 2 * tile.u; color: Qt.alpha(tile.words, 0.85) }
                Rectangle { width: pane.width * 0.5; height: 3.5 * tile.u; radius: height / 2; color: Qt.alpha(tile.words, 0.34) }
                Rectangle { width: pane.width * 0.42; height: 3.5 * tile.u; radius: height / 2; color: Qt.alpha(tile.words, 0.34) }
            }
            Rectangle {
                anchors { right: parent.right; bottom: parent.bottom; margins: 7 * tile.u }
                width: 26 * tile.u
                height: 10 * tile.u
                radius: 3 * tile.u
                color: tile.primary
            }
        }

        Rectangle {
            readonly property real inset: Lattice.barFloating ? 2 * tile.u : 0
            anchors {
                left: parent.left
                right: parent.right
                bottom: Lattice.barBottom ? parent.bottom : undefined
                top: Lattice.barBottom ? undefined : parent.top
                margins: inset
            }
            radius: inset
            height: 15 * tile.u
            color: tile.previewOnly ? Lattice.taskbar : Qt.alpha(tile.paneHigh, 0.94)
            Row {
                anchors.verticalCenter: parent.verticalCenter
                x: Lattice.bar.leftAlignApps ? 4 * tile.u : Math.round((parent.width - width) / 2)
                spacing: 4.5 * tile.u
                LEmblem { size: 7.5 * tile.u; tone: tile.primary }
                Repeater {
                    model: [Qt.alpha(tile.words, 0.5), tile.secondary, tile.tertiary]
                    Rectangle { required property color modelData; width: 7.5 * tile.u; height: width; radius: 2 * tile.u; color: modelData }
                }
            }
        }

    }

    LText {
        id: name
        visible: !tile.previewOnly
        x: Lattice.space4
        y: stage.y + stage.height + Lattice.space3
        width: tile.width - 2 * x - (tile.worn ? Lattice.space7 : 0)
        text: tile.preset.name ?? ""
        elide: Text.ElideRight
    }
    LText {
        id: description
        visible: !tile.previewOnly
        x: name.x
        y: name.y + name.height + Lattice.space1
        width: tile.width - 2 * x
        text: tile.preset.description ?? ""
        kind: "caption"
        color: Lattice.textSecondary
        elide: Text.ElideRight
    }
    Rectangle {
        visible: !tile.previewOnly && tile.worn
        anchors.right: parent.right
        anchors.rightMargin: name.x
        anchors.verticalCenter: name.verticalCenter
        width: Lattice.s(20)
        height: width
        radius: width / 2
        color: Lattice.accent
        LIcon { anchors.centerIn: parent; name: "checkmark"; size: Lattice.s(12); color: Lattice.accentInk }
    }

    LToolTip {
        text: tile.preset.description ?? ""
        extraVisibleCondition: pointer.hovered && !pointer.held && text.length > 0
    }
    WFocusVisual { shown: tile.activeFocus; radius: Lattice.radiusCard; margin: 0 }
    LPointer {
        id: pointer
        enabled: !tile.previewOnly
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: tile.wear()
    }
}
