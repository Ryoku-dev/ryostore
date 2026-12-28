pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
import inir.services
import inir.modules.common
import inir.modules.common.functions
import inir.modules.common.widgets
import inir.modules.common.glyph
import inir.modules.shared.background.edit
import inir.modules.shared.background.widgets

Item {
    id: root

    property var entries: []
    readonly property real gap: 10
    readonly property int columns: Math.max(2, Math.floor((root.width + root.gap) / (176 + root.gap)))
    readonly property real cardWidth: Math.floor((root.width - root.gap * (root.columns - 1)) / root.columns)

    Layout.fillWidth: true
    implicitHeight: grid.implicitHeight

    WidgetPortraits {
        id: portraits
        running: root.visible
        keys: root.entries.map(entry => entry.key)
        screenWidth: root.Screen.width
        screenHeight: root.Screen.height
    }

    Grid {
        id: grid
        columns: root.columns
        spacing: root.gap

        Repeater {
            model: root.entries
            delegate: RippleButton {
                id: card
                required property var modelData
                readonly property bool worn: DesktopWidgetLayout.effectiveEnabled(card.modelData.key, Boolean(card.modelData.defaultOn))
                readonly property bool awake: card.worn || card.hovered || card.activeFocus
                readonly property color ink: shade.words
                width: root.cardWidth
                height: 148
                buttonRadius: Appearance.rounding.normal
                colBackground: card.worn ? Appearance.colors.colSecondaryContainer : Appearance.colors.colLayer2
                colBackgroundHover: card.worn ? Appearance.colors.colSecondaryContainerHover : Appearance.colors.colLayer2Hover
                colRipple: card.worn ? Appearance.colors.colSecondaryContainerActive : Appearance.colors.colLayer2Active
                Accessible.role: Accessible.CheckBox
                Accessible.name: Translation.tr(card.modelData.name)
                Accessible.checked: card.worn
                onClicked: DesktopWidgetLayout.setGloballyEnabled(card.modelData.key, !card.worn)

                contentItem: Item {
                    anchors.fill: parent

                    ClippingRectangle {
                        anchors.fill: parent
                        radius: card.buttonRadius
                        color: "#050507"
                        Item {
                            id: stage
                            anchors.fill: parent
                            Image {
                                id: back
                                anchors.fill: parent
                                source: Wallpapers.effectiveWallpaperUrl
                                sourceSize.width: 480
                                fillMode: Image.PreserveAspectCrop
                                asynchronous: true
                                retainWhileLoading: true
                            }
                            GlyphField {
                                anchors.fill: parent
                                source: back
                                tracker: card
                            }
                            PosterShade { id: shade; anchors.fill: parent }
                            Image {
                                id: shot
                                readonly property real ratio: shot.implicitHeight > 0 ? shot.implicitWidth / shot.implicitHeight : 1
                                width: Math.round(Math.min(stage.width - 24, (stage.height - 56) * shot.ratio))
                                height: Math.round(width / shot.ratio)
                                x: Math.round((stage.width - width) / 2)
                                y: 42 + Math.round((stage.height - 52 - height) / 2)
                                source: portraits.url(card.modelData.key)
                                asynchronous: true
                                mipmap: true
                                retainWhileLoading: true
                            }
                            Loader {
                                anchors.fill: parent
                                active: shot.status !== Image.Ready
                                sourceComponent: LitGlyph {
                                    glyph: DesktopWidgetRegistry.glyph(card.modelData.key)
                                    ground: "transparent"
                                    centre: Qt.point(0.5, 0.64)
                                    reach: 0.62
                                    awake: card.awake
                                }
                            }
                        }
                    }
                    RowLayout {
                        anchors { left: parent.left; right: parent.right; leftMargin: 14; rightMargin: 12 }
                        height: 42
                        spacing: 6
                        StyledText {
                            Layout.fillWidth: true
                            text: Translation.tr(card.modelData.name)
                            elide: Text.ElideRight
                            font.weight: Font.DemiBold
                            color: card.ink
                        }
                        Rectangle {
                            implicitWidth: 24
                            implicitHeight: 24
                            radius: 12
                            color: card.worn ? Appearance.colors.colPrimary : ColorUtils.applyAlpha(card.ink, card.awake ? 0.22 : 0.12)
                            MaterialSymbol {
                                anchors.centerIn: parent
                                text: card.worn ? "check" : "add"
                                iconSize: 16
                                color: card.worn ? Appearance.colors.colOnPrimary : card.ink
                            }
                        }
                    }
                }
            }
        }
    }
}
