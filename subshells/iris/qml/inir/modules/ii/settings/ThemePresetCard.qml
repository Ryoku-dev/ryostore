import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
import inir.services
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.common.glyph

Item {
    id: root
    required property var preset
    property bool forceActive: false
    property bool isActive: forceActive || preset.id === ThemeService.currentTheme
    readonly property bool favoriteEnabled: preset.saved !== true
    readonly property bool isFavorite: favoriteEnabled && (Config.options?.appearance?.favoriteThemes ?? []).includes(preset.id)

    // With `pictured` the card shows the desktop this theme makes over its name; without, the name and its swatches.
    property bool pictured: false
    readonly property real pictureHeight: root.pictured ? Math.round((root.width - 12) * 0.5) : 0

    signal clicked()

    // What the card needs to show its whole name, measured chosen (DemiBold) and with the trailing check or star slot
    // always counted, so choosing it never changes its width: "Auto (Wallpaper)" was cut once its check showed (10-29).
    TextMetrics {
        id: nameMetrics
        text: root.preset.name
        font.family: nameText.font.family
        font.pixelSize: nameText.font.pixelSize
        font.weight: Font.DemiBold
    }
    implicitWidth: Math.ceil(8 + 34 + 6 + (root.preset.saved === true ? 19 : 0) + nameMetrics.advanceWidth + 6 + 28 + 4)

    // Helper to safely get color from preset
    function getColor(key, fallback) {
        if (!preset.colors) return Appearance.m3colors[key] ?? fallback
        if (preset.colors === "custom") return Config.options?.appearance?.customTheme?.[key] ?? fallback
        return preset.colors[key] ?? fallback
    }

    function toggleFavorite() {
        let favs = Config.options?.appearance?.favoriteThemes ?? []
        if (root.isFavorite) {
            favs = favs.filter(t => t !== preset.id)
        } else {
            favs = [...favs, preset.id]
        }
        Config.setNestedValue("appearance.favoriteThemes", favs)
    }

    implicitHeight: 36 + (root.pictured ? root.pictureHeight + 6 : 0)
    activeFocusOnTab: activeFocus || root.pictured
    Accessible.role: Accessible.RadioButton
    Accessible.name: root.preset.name
    Accessible.checked: root.isActive
    Accessible.onPressAction: root.clicked()
    Keys.onReturnPressed: root.clicked()
    Keys.onSpacePressed: root.clicked()

    // Card background
    Rectangle {
        id: cardBg
        anchors.fill: parent
        radius: root.pictured ? Appearance.rounding.normal : Appearance.rounding.small
        border.width: root.activeFocus ? 2 : 0
        border.color: Appearance.colors.colPrimary

        // Get primary color from THIS preset (not current theme)
        readonly property color presetPrimary: root.getColor("m3primary", "#6366f1")

        // chosen is Settings' tonal fill, not a ring in the preset's own primary (a dark preset's ink vanished on it)
        color: root.isActive
            ? (cardMouseArea.containsMouse ? Appearance.colors.colSecondaryContainerHover : Appearance.colors.colSecondaryContainer)
            : cardMouseArea.containsMouse ? Appearance.colors.colLayer2Hover : Appearance.colors.colLayer2

        Behavior on color { enabled: Appearance.colourFades; ColorAnimation { duration: 100 } }
    }

    Loader {
        x: 6
        y: 6
        width: root.width - 12
        height: root.pictureHeight
        active: root.pictured
        sourceComponent: ClippingRectangle {
            id: scene
            readonly property real u: height / 100
            readonly property bool own: Boolean(root.preset.colors)
            readonly property color words: root.getColor("m3onSurface", "#e6e1e9")
            readonly property color low: root.getColor("m3surfaceContainer", "#211f26")
            readonly property color high: root.getColor("m3surfaceContainerHigh", "#2b2930")
            radius: Math.max(2, Appearance.rounding.normal - 6)
            color: root.getColor("m3background", "#141218")

            // Auto takes its colours from the wallpaper: it stands on it.
            Image {
                id: ground
                visible: !scene.own
                anchors.fill: parent
                source: scene.own ? "" : Wallpapers.effectiveWallpaperUrl
                sourceSize.width: 360
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
            }
            GlyphField {
                anchors.fill: parent
                source: ground
                tracker: root
                active: !scene.own
            }
            Rectangle {
                x: 6 * scene.u
                y: 6 * scene.u
                width: parent.width - 2 * x
                height: 15 * scene.u
                radius: height / 2
                color: scene.low
                Rectangle { x: 3 * scene.u; y: 3 * scene.u; width: 9 * scene.u; height: width; radius: width / 2; color: root.getColor("m3primary", "#6366f1") }
                Rectangle { anchors.centerIn: parent; width: 30 * scene.u; height: 4 * scene.u; radius: height / 2; color: Qt.alpha(scene.words, 0.5) }
                Rectangle { anchors { right: parent.right; rightMargin: 3 * scene.u; verticalCenter: parent.verticalCenter } width: 24 * scene.u; height: 9 * scene.u; radius: height / 2; color: root.getColor("m3secondaryContainer", "#4a4458") }
            }
            Rectangle {
                id: lead
                x: 6 * scene.u
                y: 27 * scene.u
                width: parent.width * 0.5
                height: parent.height - y - 6 * scene.u
                radius: 13 * scene.u
                color: root.getColor("m3primaryContainer", "#4f378b")
                Rectangle { x: 9 * scene.u; y: 10 * scene.u; width: parent.width * 0.42; height: 13 * scene.u; radius: 4 * scene.u; color: root.getColor("m3onPrimaryContainer", "#eaddff") }
                Rectangle { x: 9 * scene.u; y: 30 * scene.u; width: parent.width * 0.6; height: 4.5 * scene.u; radius: height / 2; color: Qt.alpha(root.getColor("m3onPrimaryContainer", "#eaddff"), 0.6) }
                Rectangle {
                    x: 9 * scene.u
                    anchors { bottom: parent.bottom; bottomMargin: 10 * scene.u }
                    width: parent.width - 2 * x
                    height: 6 * scene.u
                    radius: height / 2
                    color: Qt.alpha(root.getColor("m3onPrimaryContainer", "#eaddff"), 0.24)
                    Rectangle { width: parent.width * 0.64; height: parent.height; radius: height / 2; color: root.getColor("m3primary", "#d0bcff") }
                }
            }
            Rectangle {
                id: side
                x: lead.x + lead.width + 5 * scene.u
                y: lead.y
                width: parent.width - x - 6 * scene.u
                height: 34 * scene.u
                radius: 13 * scene.u
                color: scene.high
                Rectangle { x: 8 * scene.u; y: 9 * scene.u; width: parent.width * 0.55; height: 5 * scene.u; radius: height / 2; color: Qt.alpha(scene.words, 0.8) }
                Rectangle { x: 8 * scene.u; y: 19 * scene.u; width: parent.width * 0.38; height: 4 * scene.u; radius: height / 2; color: Qt.alpha(scene.words, 0.4) }
            }
            Row {
                x: side.x
                y: side.y + side.height + 5 * scene.u
                spacing: 5 * scene.u
                readonly property real cell: (side.width - 2 * spacing) / 3
                readonly property real room: scene.height - y - 6 * scene.u
                Repeater {
                    model: [root.getColor("m3primary", "#d0bcff"), root.getColor("m3tertiaryContainer", "#633b48"), root.getColor("m3secondaryContainer", "#4a4458")]
                    Rectangle {
                        required property color modelData
                        required property int index
                        width: parent.cell
                        height: parent.room
                        radius: index === 0 ? Math.min(width, height) / 2 : 9 * scene.u
                        color: modelData
                    }
                }
            }
        }
    }

    MouseArea {
        id: cardMouseArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }

    // Content row
    RowLayout {
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
        height: 36
        anchors.leftMargin: root.pictured ? 12 : 8
        anchors.rightMargin: 4
        spacing: 6

        // Color swatches - simple overlapping circles
        Row {
            visible: !root.pictured
            spacing: -4

            Repeater {
                model: [
                    { key: "m3primary", fallback: "#6366f1" },
                    { key: "m3secondary", fallback: "#818cf8" },
                    { key: "m3background", fallback: "#0f0f23" }
                ]

                Rectangle {
                    required property var modelData
                    required property int index

                    width: 14
                    height: 14
                    radius: 7
                    color: root.getColor(modelData.key, modelData.fallback)
                    border.width: 1
                    border.color: Qt.rgba(0, 0, 0, 0.25)
                    z: 3 - index
                }
            }
        }

        MaterialSymbol {
            visible: root.preset.saved === true
            text: "bookmark"
            iconSize: 13
            color: cardBg.presetPrimary
        }

        // Theme name - clickable area for selecting theme
        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true

            StyledText {
                id: nameText
                anchors.verticalCenter: parent.verticalCenter
                anchors.left: parent.left
                anchors.right: parent.right
                text: preset.name
                font.pixelSize: Appearance.font.pixelSize.smaller
                font.weight: root.isActive ? Font.DemiBold : Font.Normal
                color: root.isActive
                    ? Appearance.colors.colOnSecondaryContainer
                    : Appearance.colors.colOnLayer2
                elide: Text.ElideRight
            }

        }

        // Favorite button - separate clickable area
        Rectangle {
            id: starButton
            width: 28
            height: 28
            radius: 14
            color: starMouseArea.containsMouse
                ? (root.isFavorite ? Appearance.colors.colLayer1Hover : Appearance.colors.colTertiaryContainer)
                : "transparent"
            visible: root.favoriteEnabled && (root.isFavorite || cardMouseArea.containsMouse || starMouseArea.containsMouse)

            Behavior on color {
                enabled: Appearance.colourFades
                animation: ColorAnimation { duration: Appearance.animation.elementMoveFast.duration; easing.type: Appearance.animation.elementMoveFast.type; easing.bezierCurve: Appearance.animation.elementMoveFast.bezierCurve }
            }

            MaterialSymbol {
                anchors.centerIn: parent
                text: "star"
                fill: root.isFavorite ? 1 : 0
                iconSize: 16
                color: root.isFavorite
                    ? Appearance.colors.colTertiary
                    : starMouseArea.containsMouse
                        ? Appearance.colors.colOnTertiaryContainer
                        : Appearance.colors.colSubtext
            }

            MouseArea {
                id: starMouseArea
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.toggleFavorite()
            }

            StyledToolTip {
                text: root.isFavorite ? Translation.tr("Remove from favorites") : Translation.tr("Add to favorites")
                visible: starMouseArea.containsMouse
            }
        }

        // Active check
        MaterialSymbol {
            visible: root.isActive && !starButton.visible
            text: "check"
            iconSize: 16
            color: Appearance.colors.colOnSecondaryContainer
        }
    }

    // Tooltip for theme description
    StyledToolTip {
        text: preset.description ?? ""
        visible: cardMouseArea.containsMouse && (preset.description ?? "").length > 0
        delay: 500
    }
}
