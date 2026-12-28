pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import inir
import inir.services
import inir.modules.common
import inir.modules.common.functions
import inir.modules.common.widgets

// Arranging widgets under Material: the surface the desktop recedes onto, and the card's edge. Loaded three times by
// the desktop (shared Background): `under` lays the surface and the card's shadow behind the shrunk desktop, `over` draws
// the card's outline on top and gives the desktop `cardMask`, the card's shape at full size, to cut its corners, and
// `inside` (shrunk with the desktop, under its widgets) draws where the bar and the dock rest.
Item {
    id: root
    property string side: "under"
    property string output: ""
    property var room: null
    property var card: ({ x: 0, y: 0, s: 1, p: 0 })
    property bool waiting: false
    property string still: ""
    // The stage's still is decoded (or will never be): the desktop holds the zoom until it is.
    readonly property bool ready: root.side !== "under" || (under.item?.done ?? false)
    readonly property real p: Math.max(0, Math.min(1, root.card.p))
    readonly property real cardX: root.card.x
    readonly property real cardY: root.card.y
    readonly property real cardW: root.width * root.card.s
    readonly property real cardH: root.height * root.card.s
    readonly property real cornerSize: Appearance.rounding.large * root.p

    // The surface: Material's base layer with a quiet dot lattice, tiled from one cell so nothing repaints per frame.
    // The person's own wallpaper out of focus and a step darker behind the card; blurred once, nothing per frame.
    // Only the side that shows it builds it, and off the frame that asks for it: the blur and the shadow are the stage's
    // costly parts, and the other sides never draw them.
    Loader {
        id: under
        anchors.fill: parent
        active: root.side === "under"
        asynchronous: true
        sourceComponent: Item {
            readonly property bool done: root.still === "" || stageStill.ready || stageStill.settled
            Item {
                anchors.fill: parent
                opacity: root.waiting ? 0 : Math.min(1, root.p * 1.6)
                Rectangle { anchors.fill: parent; color: Appearance.colors.colLayer0 }
                // A new wallpaper fades in once decoded; set in place, the still emptied and the stage flashed. Blurred as
                // its own layer: a MultiEffect fed a hidden crossfader kept an empty texture once the slots swapped.
                WallpaperCrossfader {
                    id: stageStill
                    anchors.fill: parent
                    visible: stageStill.ready
                    source: root.still
                    sourceSize: Qt.size(Math.round(root.width / 3), Math.round(root.height / 3))
                    fillMode: Image.PreserveAspectCrop
                    enableTransitions: true
                    transitionType: "crossfade"
                    transitionBaseDuration: 320
                    layer.enabled: true
                    layer.effect: MultiEffect {
                        blurEnabled: true
                        blur: 1
                        blurMax: 40
                        saturation: -0.15
                        autoPaddingEnabled: false
                    }
                }
                Rectangle { anchors.fill: parent; color: ColorUtils.applyAlpha(Appearance.colors.colLayer0, 0.45) }
            }
            RectangularShadow {
                x: root.cardX
                y: root.cardY + 8 * root.p
                width: root.cardW
                height: root.cardH
                radius: root.cornerSize
                blur: 36
                spread: -6
                color: ColorUtils.applyAlpha(Appearance.colors.colShadow, 0.55 * root.p)
            }
        }
    }

    // The card's shape at the desktop's own size (it is shrunk with it).
    readonly property Item cardMask: root.side === "over" ? mask : null
    // The card's corner in desktop px and whether it is cut: the desktop's own shader draws the shape.
    readonly property real cardCorner: root.cornerSize / Math.max(0.2, root.card.s)
    readonly property bool cardCut: false
    Item {
        id: mask
        visible: false
        width: root.width
        height: root.height
        Rectangle {
            anchors.fill: parent
            radius: root.cornerSize / Math.max(0.2, root.card.s)
            antialiasing: true
        }
    }

    // ── inside: the bar and the dock where they rest, in desktop px ──
    readonly property real hair: 1 / Math.max(0.2, root.card.s)
    Repeater {
        model: root.side === "inside" ? DesktopArrange.bodiesOf(root.output) : []
        delegate: Rectangle {
            id: body
            required property var modelData
            // Grows in with the card: at full size it would stand over the bar while that slides away.
            opacity: root.p
            x: body.modelData.x
            y: body.modelData.y
            width: body.modelData.w
            height: body.modelData.h
            radius: Math.min(Math.max(body.modelData.radius ?? 0, Appearance.rounding.normal), Math.min(width, height) / 2)
            color: ColorUtils.applyAlpha(Appearance.colors.colPrimaryContainer, 0.29)
            Rectangle {
                anchors.centerIn: parent
                width: nameRow.implicitWidth + 16 * root.hair
                height: nameRow.implicitHeight + 6 * root.hair
                radius: height / 2
                color: Appearance.colors.colSecondaryContainer
                visible: width <= body.width && height <= body.height
                Row {
                    id: nameRow
                    anchors.centerIn: parent
                    spacing: 6 * root.hair
                    MaterialSymbol {
                        anchors.verticalCenter: parent.verticalCenter
                        text: body.modelData.id === "@dock" ? "dock_to_bottom" : "toolbar"
                        iconSize: 16 * root.hair
                        color: Appearance.colors.colOnSecondaryContainer
                    }
                    StyledText {
                        anchors.verticalCenter: parent.verticalCenter
                        text: body.modelData.name ?? ""
                        color: Appearance.colors.colOnSecondaryContainer
                        font.pixelSize: Appearance.font.pixelSize.smaller * root.hair
                        font.weight: Font.Medium
                    }
                }
            }
        }
    }
}
