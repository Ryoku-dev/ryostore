pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Widgets
import inir.services
import inir.modules.common
import inir.modules.common.glyph
import inir.modules.waffle.looks

// A choice of looks, each drawn as what it gives over the desktop's own wallpaper. `art` names the subject: "scheme",
// "material", "accent", "switcher", "desktops" or "glyph". Chosen as a theme is: the accent's stroke and a check.
Item {
    id: root

    property string art: ""
    property var options: []
    property var current
    property string accessibleName: ""
    signal picked(var value)

    readonly property int fit: Math.max(1, Math.floor((root.width + tiles.columnSpacing) / (Lattice.s(132) + tiles.columnSpacing)))
    // A last row of one or two reads as leftovers: the rows share the tiles.
    readonly property int across: root.options.length <= root.fit ? Math.max(1, root.options.length)
        : Math.ceil(root.options.length / Math.ceil(root.options.length / root.fit))
    readonly property int tile: Math.min(Lattice.s(root.across > 2 ? 260 : 196), Math.floor((root.width - tiles.columnSpacing * (root.across - 1)) / root.across))
    readonly property int at: root.options.findIndex(option => option.value === root.current)
    function step(by: int): void {
        const next = root.options[Lattice.clamp(root.at + by, 0, root.options.length - 1)]
        if (next && next.value !== root.current) root.picked(next.value)
    }

    implicitHeight: tiles.implicitHeight
    activeFocusOnTab: activeFocus || root.enabled
    Keys.onLeftPressed: root.step(-1)
    Keys.onRightPressed: root.step(1)
    Keys.onUpPressed: event => { if (root.at >= root.across) root.step(-root.across); else event.accepted = false }
    Keys.onDownPressed: event => { if (root.at + root.across < root.options.length) root.step(root.across); else event.accepted = false }
    Accessible.role: Accessible.List
    Accessible.name: root.accessibleName

    component Photo: Image {
        source: Wallpapers.effectiveWallpaperUrl
        sourceSize.width: 420
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        retainWhileLoading: true
    }

    Grid {
        id: tiles
        columns: root.across
        columnSpacing: Lattice.space3
        rowSpacing: Lattice.space4
        Repeater {
            model: root.options
            Item {
                id: choice
                required property var modelData
                readonly property bool here: choice.modelData.value === root.current
                width: root.tile
                height: stage.height + name.height + Lattice.space3
                Accessible.role: Accessible.RadioButton
                Accessible.name: choice.modelData.displayName
                Accessible.checked: choice.here

                ClippingRectangle {
                    id: stage
                    width: parent.width
                    height: Math.round(width * 0.6)
                    radius: Lattice.radiusCard
                    color: Lattice.layer
                    Photo { id: photo; anchors.fill: parent; visible: root.art !== "glyph" }
                    Loader {
                        anchors.fill: parent
                        sourceComponent: ({ scheme: schemeArt, material: materialArt, accent: accentArt, switcher: switcherArt,
                            desktops: desktopsArt, glyph: glyphArt })[root.art] ?? null
                    }
                    Component { id: schemeArt; WDrawnPane { light: choice.modelData.value === "light" } }
                    Component { id: materialArt; WDrawnPane { material: choice.modelData.value; behind: photo } }
                    Component { id: accentArt; WDrawnPane { accent: choice.modelData.tone } }
                    Component { id: switcherArt; WDrawnWindows { layout: choice.modelData.value } }
                    Component { id: desktopsArt; WDrawnWindows { layout: choice.modelData.value } }
                    Component {
                        id: glyphArt
                        Item {
                            Photo { id: whole; anchors.fill: parent; visible: false }
                            GlyphHand {
                                anchors.fill: parent
                                source: whole
                                value: choice.modelData.value
                                tint: Lattice.accent
                            }
                        }
                    }
                }
                Rectangle {
                    anchors.fill: stage
                    radius: stage.radius
                    color: "transparent"
                    border.width: choice.here ? 2 : 1
                    border.color: choice.here ? Lattice.accent : pointer.hovered ? Lattice.strong : Lattice.strokeSurface
                }
                Rectangle {
                    visible: choice.here
                    anchors { right: stage.right; top: stage.top; margins: Lattice.space3 }
                    width: Lattice.s(20)
                    height: width
                    radius: width / 2
                    color: Lattice.accent
                    LIcon { anchors.centerIn: parent; name: "checkmark"; size: Lattice.s(12); color: Lattice.accentInk }
                }
                LText {
                    id: name
                    y: stage.height + Lattice.space3
                    width: parent.width
                    text: choice.modelData.displayName
                    strong: choice.here
                    elide: Text.ElideRight
                    color: choice.here || pointer.hovered ? Lattice.text : Lattice.textSecondary
                }
                Item {
                    anchors.fill: stage
                    WFocusVisual { shown: root.activeFocus && choice.here; radius: stage.radius }
                }
                LPointer {
                    id: pointer
                    anchors.fill: parent
                    enabled: root.enabled
                    cursorShape: Qt.PointingHandCursor
                    onClicked: if (!choice.here) root.picked(choice.modelData.value)
                }
            }
        }
    }
}
