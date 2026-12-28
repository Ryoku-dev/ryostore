pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import Quickshell.Widgets
import inir.services
import inir.modules.common.glyph
import inir.modules.nihil.style

// A choice of looks, each drawn as what it gives instead of named in a list: `art` "glass" lays a pane of every material
// over the wallpaper, "pattern" paints every pattern, "hand" takes the wallpaper apart with every glyph. The arrows walk them, as in any of the family's choices.
Item {
    id: root

    property string art: "glass"
    property var options: []
    property var current
    property string accessibleName: ""
    signal picked(var value)

    readonly property real gap: NihilStyle.s(8)
    readonly property int fit: Math.max(1, Math.floor((root.width + root.gap) / (NihilStyle.s(104) + root.gap)))
    // A last row of one or two reads as leftovers: the rows share the tiles.
    readonly property int across: root.options.length <= root.fit ? root.options.length : Math.min(root.fit, Math.ceil(root.options.length / Math.ceil(root.options.length / root.fit)))
    readonly property real tile: Math.min(NihilStyle.s(190), Math.floor((root.width - root.gap * (root.across - 1)) / Math.max(1, root.across)))
    readonly property int at: root.options.findIndex(option => String(option.value) === String(root.current))
    function step(by: int): void {
        const next = root.options[NihilStyle.clamp(root.at + by, 0, root.options.length - 1)]
        if (next && String(next.value) !== String(root.current)) root.picked(next.value)
    }

    implicitHeight: tiles.implicitHeight
    activeFocusOnTab: true
    Keys.onLeftPressed: root.step(-1)
    Keys.onRightPressed: root.step(1)
    Keys.onUpPressed: event => { if (root.at >= root.across) root.step(-root.across); else event.accepted = false }
    Keys.onDownPressed: event => { if (root.at + root.across < root.options.length) root.step(root.across); else event.accepted = false }
    Accessible.role: Accessible.List
    Accessible.name: root.accessibleName

    // The wallpaper under the corner of a pane, near enough to tell its finish: the ribs, the rim and the grain at twice
    // their size, the picture frosted through all but the lens, which bends it.
    component Glass: Item {
        id: glass
        property int material: 0
        readonly property bool lens: glass.material === 5
        readonly property real near: 2
        NWallpaperPreview { anchors.fill: parent }
        ClippingRectangle {
            id: pane
            x: Math.round(glass.width * 0.2)
            y: Math.round(glass.height * 0.26)
            width: glass.width
            height: glass.height
            radius: NihilStyle.r(16)
            color: "transparent"
            Item {
                x: -pane.x
                y: -pane.y
                width: glass.width
                height: glass.height
                scale: glass.lens ? 1.5 : 1
                layer.enabled: !glass.lens
                layer.effect: MultiEffect {
                    blurEnabled: true
                    blurMax: 32
                    blur: glass.material === 4 ? 0.22 : 0.85
                    autoPaddingEnabled: false
                }
                NWallpaperPreview { anchors.fill: parent }
            }
        }
        NGlass {
            x: pane.x
            y: pane.y
            width: pane.width / glass.near
            height: pane.height / glass.near
            transformOrigin: Item.TopLeft
            scale: glass.near
            radius: pane.radius / glass.near
            material: glass.material
            frosted: true
            blurred: false
            shadow: 0.3
            edgeLight: 1.5
            grain: glass.material === 1 ? 1.5 : 0.2
            tint: glass.material === 1 ? Qt.alpha("#B9BEC8", 0.34) // literal: frost reads pale in either scheme
                : Qt.alpha(NihilStyle.glassBase, glass.lens ? 0.06 : glass.material === 4 ? 0.2 : glass.material === 6 ? 0.1 : 0.56)
        }
        // The flutes, each one lit on its near side: in the pane's own light they are too faint to tell at this size.
        ClippingRectangle {
            visible: glass.material === 2
            x: pane.x
            y: pane.y
            width: pane.width
            height: pane.height
            radius: pane.radius
            color: "transparent"
            Row {
                Repeater {
                    model: glass.material === 2 ? Math.max(0, Math.ceil(pane.width / NihilStyle.s(13))) : 0
                    Rectangle {
                        width: NihilStyle.s(13)
                        height: pane.height
                        gradient: Gradient {
                            orientation: Gradient.Horizontal
                            GradientStop { position: 0; color: Qt.alpha(NihilStyle.pictureInk, 0.26) }
                            GradientStop { position: 0.5; color: Qt.alpha(NihilStyle.pictureInk, 0.05) }
                            GradientStop { position: 1; color: Qt.alpha(NihilStyle.pictureShade, 0.3) }
                        }
                    }
                }
            }
        }
        Column {
            x: pane.x + NihilStyle.s(12)
            y: pane.y + NihilStyle.s(13)
            spacing: NihilStyle.s(5)
            Repeater {
                model: [0.5, 0.32]
                Rectangle {
                    required property real modelData
                    required property int index
                    width: Math.round(glass.width * modelData)
                    height: NihilStyle.s(3)
                    radius: height / 2
                    color: Qt.alpha(NihilStyle.text, index === 0 ? 0.9 : 0.5)
                }
            }
        }
    }

    Grid {
        id: tiles
        columns: root.across
        columnSpacing: root.gap
        rowSpacing: NihilStyle.s(12)
        Repeater {
            model: root.options
            MouseArea {
                id: choice
                required property var modelData
                readonly property bool here: String(choice.modelData.value) === String(root.current)
                width: root.tile
                height: art.height + name.height + NihilStyle.s(6)
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                Accessible.role: Accessible.RadioButton
                Accessible.name: choice.modelData.label
                Accessible.checked: choice.here
                onClicked: if (!choice.here) root.picked(choice.modelData.value)

                ClippingRectangle {
                    id: art
                    width: parent.width
                    height: Math.round(width * 0.68)
                    radius: NihilStyle.r(14)
                    color: NihilStyle.inset
                    Loader {
                        anchors.fill: parent
                        sourceComponent: ({ pattern: patternArt, hand: handArt })[root.art] ?? glassArt
                    }
                    Component { id: glassArt; Glass { material: NihilStyle.indexFor(choice.modelData.value) } }
                    Component { id: patternArt; NPattern { pattern: Number(choice.modelData.value); glow: 1.2 } }
                    Component {
                        id: handArt
                        Item {
                            Image {
                                id: whole
                                anchors.fill: parent
                                visible: false
                                source: Wallpapers.effectiveWallpaperUrl
                                sourceSize.width: 420
                                fillMode: Image.PreserveAspectCrop
                                asynchronous: true
                                retainWhileLoading: true
                            }
                            GlyphHand {
                                anchors.fill: parent
                                source: whole
                                value: String(choice.modelData.value)
                                tint: NihilStyle.accent
                            }
                        }
                    }
                }
                // What is chosen wears the accent, as a segment does.
                Rectangle {
                    id: name
                    y: art.height + NihilStyle.s(6)
                    width: parent.width
                    height: Math.max(NihilStyle.s(26), caption.implicitHeight + NihilStyle.s(8))
                    radius: height / 2
                    color: choice.here ? NihilStyle.accent : choice.containsMouse ? NihilStyle.fillHover : Qt.alpha(NihilStyle.fillHover, 0)
                    Behavior on color { ColorAnimation { duration: NihilStyle.durationShort } }
                    NText {
                        id: caption
                        anchors.centerIn: parent
                        width: parent.width - NihilStyle.s(12)
                        horizontalAlignment: Text.AlignHCenter
                        wrapMode: Text.Wrap
                        maximumLineCount: 2
                        text: choice.modelData.label
                        elide: Text.ElideRight
                        font.pixelSize: NihilStyle.textSmall
                        font.weight: Font.Medium
                        color: choice.here ? NihilStyle.accentText : choice.containsMouse ? NihilStyle.text : NihilStyle.textSecondary
                    }
                }
            }
        }
    }
    NFocusRing { round: NihilStyle.r(14) }
}
