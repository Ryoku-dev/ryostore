pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import inir
import inir.services
import inir.modules.common
import inir.modules.nihil.style

// Arranging widgets under NiHiL: what the desktop recedes onto, and the card's edge. Loaded three times by the shared
// Background: `under` lays the void with the person's wallpaper out of focus behind the shrunk desktop, `over` draws the
// card's rim and gives the desktop `cardMask` to cut its corners, `inside` draws where the bar and the dock rest.
Item {
    id: root
    property string side: "under"
    property string output: ""
    property var room: null
    property var card: ({ x: 0, y: 0, s: 1, p: 0 })
    property bool waiting: false
    property string still: ""
    readonly property bool ready: root.side !== "under" || (under.item?.done ?? false)
    readonly property real p: Math.max(0, Math.min(1, root.card.p))
    readonly property real cardW: root.width * root.card.s
    readonly property real cardH: root.height * root.card.s
    readonly property real cornerSize: NihilStyle.radiusPanel * root.p

    // Only the side that shows it builds it, and off the frame that asks for it: the blur and the shadow are the stage's
    // costly parts, and the other sides never draw them.
    Loader {
        id: under
        anchors.fill: parent
        active: root.side === "under"
        asynchronous: true
        sourceComponent: Item {
            id: backdrop
            readonly property bool done: root.still === "" || stageStill.status === Image.Ready || stageStill.status === Image.Error
            property string lastStill: ""
            Component.onCompleted: if (root.still.length > 0) lastStill = root.still
            Connections {
                target: root
                function onStillChanged(): void { if (root.still.length > 0) backdrop.lastStill = root.still }
            }
            Item {
                anchors.fill: parent
                opacity: Math.min(1, root.p * 1.6)
                Rectangle { anchors.fill: parent; color: NihilStyle.background }
                Image {
                    id: stageStill
                    anchors.fill: parent
                    source: backdrop.lastStill
                    retainWhileLoading: true
                    sourceSize: Qt.size(Math.round(root.width / 3), Math.round(root.height / 3))
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    cache: true
                    layer.enabled: root.p > 0 && stageStill.source.toString().length > 0
                    layer.effect: MultiEffect {
                        blurEnabled: true
                        blur: 1
                        blurMax: 48
                        saturation: -0.3
                        brightness: -0.12
                        autoPaddingEnabled: false
                    }
                }
                Rectangle { anchors.fill: parent; color: Qt.alpha(NihilStyle.background, 0.55) }
            }
            RectangularShadow {
                x: root.card.x
                y: root.card.y + NihilStyle.s(10) * root.p
                width: root.cardW
                height: root.cardH
                radius: root.cornerSize
                blur: 44
                spread: -8
                color: Qt.alpha("#000000", 0.6 * root.p)
            }
        }
    }

    readonly property Item cardMask: root.side === "over" ? mask : null
    readonly property real cardCorner: root.cornerSize / Math.max(0.2, root.card.s)
    readonly property bool cardCut: false
    Item {
        id: mask
        visible: false
        width: root.width
        height: root.height
        Rectangle { anchors.fill: parent; radius: root.cardCorner; antialiasing: true }
    }
    // The card's rim: a hairline with the palette's light along its top, like every NiHiL glass.
    Rectangle {
        visible: root.side === "over"
        x: root.card.x
        y: root.card.y
        width: root.cardW
        height: root.cardH
        radius: root.cornerSize
        color: "transparent"
        border.width: 1
        border.color: Qt.alpha(NihilStyle.text, 0.16 * root.p)
        antialiasing: true
    }
    Rectangle {
        visible: root.side === "over"
        x: root.card.x + root.cornerSize
        y: root.card.y
        width: Math.max(0, root.cardW - 2 * root.cornerSize)
        height: 1
        opacity: 0.7 * root.p
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0; color: "transparent" }
            GradientStop { position: 0.3; color: NihilStyle.highlight }
            GradientStop { position: 0.7; color: NihilStyle.highlightTint }
            GradientStop { position: 1; color: "transparent" }
        }
    }

    // ── inside: where the bar and the dock rest, in desktop px ──
    readonly property real hair: 1 / Math.max(0.2, root.card.s)
    readonly property var lit: {
        const out = {}
        if (root.side !== "inside" || DesktopArrange.dragOutput !== root.output || DesktopArrange.phase === "idle")
            return out
        for (const line of DesktopArrange.slots)
            for (const id of (line?.ids ?? [])) out[id] = true
        for (const id in DesktopArrange.matched) out[id] = true
        return out
    }
    Repeater {
        model: root.side === "inside" ? DesktopArrange.bodiesOf(root.output) : []
        delegate: Rectangle {
            id: body
            required property var modelData
            readonly property bool hot: Boolean(root.lit[body.modelData.id])
            opacity: root.p
            x: body.modelData.x
            y: body.modelData.y
            width: body.modelData.w
            height: body.modelData.h
            radius: body.modelData.radius ?? 0
            color: Qt.alpha(NihilStyle.background, body.hot ? 0.7 : 0.45)
            border.width: root.hair
            border.color: body.hot ? NihilStyle.accent : Qt.alpha(NihilStyle.text, 0.14)
            Behavior on color { ColorAnimation { duration: NihilStyle.durationShort } }
            Row {
                anchors.centerIn: parent
                spacing: NihilStyle.s(6) * root.hair
                visible: implicitHeight + 4 * root.hair <= body.height
                NIcon {
                    anchors.verticalCenter: parent.verticalCenter
                    text: body.modelData.id === "@dock" ? "dock_to_bottom" : "bar"
                    size: NihilStyle.s(14) * root.hair
                    color: body.hot ? NihilStyle.accent : NihilStyle.textSecondary
                }
                NText {
                    anchors.verticalCenter: parent.verticalCenter
                    // A band along a side is too narrow for the name: the glyph alone says it.
                    visible: implicitWidth + NihilStyle.s(30) * root.hair <= body.width
                    text: body.modelData.name ?? ""
                    color: body.hot ? NihilStyle.text : NihilStyle.textSecondary
                    font.pixelSize: NihilStyle.textCaption * root.hair
                    font.weight: Font.Medium
                }
            }
        }
    }
}
