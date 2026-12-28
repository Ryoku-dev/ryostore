pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import inir
import inir.services
import inir.modules.nihil.style
import inir.modules.nihil.state

// A window pinned as a floating thumbnail. It rests on one of eight spots round the free area of its screen (the corners
// and the middle of each side), clear of the bar and of a dock that keeps its room. Drag it: it follows the pointer
// exactly and glides to the nearest spot on release. The wheel or the grip on its inner corner sizes it from the corner it
// rests on. A click goes to the window. The surface spans the free area and takes the pointer only on the thumbnail, so
// the thumbnail moves inside it and never waits for the compositor to move a surface.
PanelWindow {
    id: root

    required property var modelData
    readonly property var win: (NiriService.windows ?? []).find(item => item.id === root.modelData.id) ?? null
    readonly property real aspect: NihilStyle.clamp((root.win?.layout?.window_size?.[0] ?? 16) / Math.max(1, root.win?.layout?.window_size?.[1] ?? 10), 0.4, 3.2)
    onWinChanged: if (!root.win) NihilState.unpin(root.modelData.id)

    // "top", "middle" or "bottom", then "Left", "Center" or "Right".
    readonly property string spot: root.modelData.spot ?? "bottomRight"
    readonly property real side: NihilStyle.clamp(root.modelData.side || NihilStyle.s(360), root.least, root.most)
    readonly property real gap: NihilStyle.s(20)
    readonly property real least: NihilStyle.s(180)
    readonly property real most: Math.max(root.least, Math.min(root.width * 0.6, (root.height - root.gap * 2) * root.aspect))

    screen: Quickshell.screens.find(item => item.name === root.modelData.output) ?? GlobalStates.focusedScreen ?? Quickshell.screens[0]
    color: "transparent"
    // The free area: the compositor keeps the surface off the room the bar and the dock hold.
    exclusionMode: ExclusionMode.Normal
    exclusiveZone: 0
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.namespace: "quickshell:nihil-pip"
    anchors { top: true; bottom: true; left: true; right: true }
    mask: Region { item: card }
    BackgroundEffect.blurRegion: CompositorService.blurRegions && NihilStyle.nativeBlurAvailable ? glass.region : null

    function restX(spot: string, width: real): real {
        return spot.endsWith("Left") ? root.gap : spot.endsWith("Right") ? root.width - width - root.gap : (root.width - width) / 2
    }
    function restY(spot: string, height: real): real {
        return spot.startsWith("top") ? root.gap : spot.startsWith("bottom") ? root.height - height - root.gap : (root.height - height) / 2
    }
    // The spot nearest a point: the thirds of the area, the middle third going to its nearest side.
    function spotAt(cx: real, cy: real): string {
        const col = cx < root.width / 3 ? "Left" : cx > root.width * 2 / 3 ? "Right" : "Center"
        let row = cy < root.height / 3 ? "top" : cy > root.height * 2 / 3 ? "bottom" : "middle"
        if (row === "middle" && col === "Center")
            row = cy < root.height / 2 ? "top" : "bottom"
        return row + col
    }

    Item {
        id: card

        readonly property bool held: mover.drag.active || grip.pressed
        width: Math.round(root.side)
        height: Math.round(root.side / root.aspect)
        x: root.restX(root.spot, card.width)
        y: root.restY(root.spot, card.height)
        Behavior on x { enabled: !card.held; NumberAnimation { duration: NihilStyle.durationMedium; easing.type: Easing.OutCubic } }
        Behavior on y { enabled: !card.held; NumberAnimation { duration: NihilStyle.durationMedium; easing.type: Easing.OutCubic } }
        scale: mover.drag.active ? 1.02 : 1
        Behavior on scale { NumberAnimation { duration: NihilStyle.durationShort } }

        NGlass {
            id: glass
            anchors.fill: parent
            radius: NihilStyle.radiusCard
            followPointer: true
            activeGlow: card.held ? 0.6 : 0
        }
        WindowShot {
            anchors.fill: parent
            anchors.margins: NihilStyle.s(3)
            radius: NihilStyle.radiusCard - NihilStyle.s(3)
            windowId: root.modelData.id
            appId: root.modelData.appId ?? ""
        }

        HoverHandler { id: hover }

        MouseArea {
            id: mover
            anchors.fill: parent
            cursorShape: drag.active ? Qt.ClosedHandCursor : Qt.OpenHandCursor
            drag.target: card
            drag.threshold: NihilStyle.s(6)
            drag.minimumX: 0
            drag.maximumX: root.width - card.width
            drag.minimumY: 0
            drag.maximumY: root.height - card.height
            onReleased: {
                if (!drag.active) return
                const spot = root.spotAt(card.x + card.width / 2, card.y + card.height / 2)
                // The drag wrote the place itself: the spot takes it back, and the card glides there.
                card.x = Qt.binding(() => root.restX(root.spot, card.width))
                card.y = Qt.binding(() => root.restY(root.spot, card.height))
                NihilState.setPip(root.modelData.id, { spot: spot })
            }
            onClicked: NiriService.focusWindow(root.modelData.id)
            onWheel: wheel => NihilState.setPip(root.modelData.id,
                { side: NihilStyle.clamp(root.side + (wheel.angleDelta.y > 0 ? 1 : -1) * NihilStyle.s(32), root.least, root.most) })
        }

        // What it is and the ways out, while the pointer is on it.
        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: NihilStyle.s(3)
            height: NihilStyle.s(44)
            radius: NihilStyle.radiusCard - NihilStyle.s(3)
            opacity: hover.hovered && !card.held ? 1 : 0
            visible: opacity > 0.01
            Behavior on opacity { NumberAnimation { duration: NihilStyle.durationShort } }
            gradient: Gradient {
                GradientStop { position: 0; color: Qt.alpha("#0B0C0F", 0.72) }
                GradientStop { position: 1; color: Qt.alpha("#0B0C0F", 0) }
            }
            NText {
                anchors.left: parent.left
                anchors.right: keys.left
                anchors.leftMargin: NihilStyle.s(12)
                anchors.rightMargin: NihilStyle.s(8)
                y: NihilStyle.s(9)
                text: root.win?.title ?? ""
                font.pixelSize: NihilStyle.textSmall
                font.weight: Font.Medium
                color: "#F5F6F8"
            }
            Row {
                id: keys
                anchors.right: parent.right
                anchors.rightMargin: NihilStyle.s(6)
                y: NihilStyle.s(5)
                spacing: NihilStyle.s(4)
                NButton {
                    width: NihilStyle.s(26)
                    height: width
                    radius: width / 2
                    tone: Qt.alpha("#0B0C0F", 0.4)
                    icon: "open_in_new"
                    iconSize: NihilStyle.s(13)
                    Accessible.name: Translation.tr("Go to window")
                    onClicked: NiriService.focusWindow(root.modelData.id)
                }
                NButton {
                    width: NihilStyle.s(26)
                    height: width
                    radius: width / 2
                    tone: Qt.alpha("#0B0C0F", 0.4)
                    icon: "close"
                    iconSize: NihilStyle.s(13)
                    Accessible.name: Translation.tr("Unpin thumbnail")
                    onClicked: NihilState.unpin(root.modelData.id)
                }
            }
        }

        // The grip on the corner that faces the screen: the corner the card rests on stays put while it sizes.
        MouseArea {
            id: grip
            readonly property bool fromLeft: !root.spot.endsWith("Left")
            readonly property bool fromTop: !root.spot.startsWith("top")
            width: NihilStyle.s(26)
            height: width
            x: grip.fromLeft ? 0 : parent.width - width
            y: grip.fromTop ? 0 : parent.height - height
            opacity: hover.hovered || grip.pressed ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: NihilStyle.durationShort } }
            cursorShape: grip.fromLeft === grip.fromTop ? Qt.SizeFDiagCursor : Qt.SizeBDiagCursor
            preventStealing: true
            property point start
            property real startSide: 0
            onPressed: mouse => {
                grip.start = grip.mapToItem(root.contentItem, mouse.x, mouse.y)
                grip.startSide = root.side
            }
            onPositionChanged: mouse => {
                if (!grip.pressed) return
                const at = grip.mapToItem(root.contentItem, mouse.x, mouse.y)
                const dx = (at.x - grip.start.x) * (grip.fromLeft ? -1 : 1)
                const dy = (at.y - grip.start.y) * (grip.fromTop ? -1 : 1) * root.aspect
                NihilState.setPip(root.modelData.id, { side: NihilStyle.clamp(grip.startSide + (Math.abs(dx) > Math.abs(dy) ? dx : dy), root.least, root.most) })
            }
            Rectangle {
                anchors.centerIn: parent
                width: NihilStyle.s(10)
                height: width
                radius: width / 2
                color: "#F5F6F8"
                border.width: 1
                border.color: Qt.alpha("#0B0C0F", 0.4)
            }
        }
    }
}
