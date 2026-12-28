pragma ComponentBehavior: Bound

import QtQuick
import inir
import inir.services
import inir.modules.common
import inir.modules.common.functions
import inir.modules.common.widgets

Item {
    id: root

    required property string outputName
    required property var card
    required property rect room
    required property rect toolbar
    required property rect fallbackRoom
    readonly property var widget: DesktopEditStage.inspected?.output === root.outputName ? DesktopEditStage.inspected.widget : null
    readonly property bool open: root.widget !== null && GlobalStates.widgetEditMode
    property var held: null
    property real presentation: root.open ? 1 : 0
    onWidgetChanged: if (root.widget) root.held = root.widget
    onPresentationChanged: if (root.presentation <= 0 && !root.open) root.held = null
    Behavior on presentation { NumberAnimation { duration: Appearance.animation.elementMoveFast.duration; easing.type: Easing.OutCubic } }
    function close(): void { root.widget?.closeQuickControls() }

    Component.onCompleted: {
        DesktopEditStage.setSheetHost(root.outputName, true)
        if (root.widget) root.held = root.widget
    }
    Component.onDestruction: DesktopEditStage.setSheetHost(root.outputName, false)

    readonly property bool glassy: Appearance.colors.colLayer1.a < 0.9
    readonly property alias bodyItem: plate
    readonly property bool docked: root.presentation > 0 && root.position.x === root.fallbackRoom.x
    readonly property real gap: 16
    readonly property rect seen: Qt.rect(root.card.x + (root.held?.x ?? 0) * root.card.s,
        root.card.y + (root.held?.y ?? 0) * root.card.s,
        (root.held?.width ?? 0) * root.card.s, (root.held?.height ?? 0) * root.card.s)
    readonly property rect position: {
        const room = root.room
        const seen = root.seen
        const gap = root.gap
        const right = room.x + room.width
        const bottom = room.y + room.height
        const w = Math.min(352, room.width)
        const h = Math.min(514, room.height)
        const beside = Math.min(w, 312)
        const alignY = Math.max(room.y, Math.min(bottom - h, seen.y))
        const toolbar = root.toolbar
        const crosses = toolbar.height > 0 && toolbar.y < alignY + h && toolbar.y + toolbar.height > alignY
        const leftEdge = Math.min(seen.x, crosses ? toolbar.x : seen.x) - gap
        const rightEdge = Math.max(seen.x + seen.width, crosses ? toolbar.x + toolbar.width : 0) + gap
        const leftSpace = leftEdge - room.x
        const rightSpace = right - rightEdge
        if (rightSpace >= beside) return Qt.rect(rightEdge, alignY, Math.min(w, rightSpace), h)
        if (leftSpace >= beside) {
            const width = Math.min(w, leftSpace)
            return Qt.rect(leftEdge - width, alignY, width, h)
        }
        const gutter = 52
        const above = seen.y - room.y - gutter
        const below = bottom - (seen.y + seen.height + gutter)
        const center = Math.max(room.x, Math.min(right - w, seen.x + (seen.width - w) / 2))
        if (Math.max(above, below) >= 252) {
            const height = Math.min(h, Math.max(above, below))
            return Qt.rect(center, below >= above ? seen.y + seen.height + gutter : seen.y - gutter - height, w, height)
        }
        return root.fallbackRoom
    }

    Rectangle {
        id: plate
        visible: root.presentation > 0 && root.held !== null
        enabled: root.open
        x: Math.round(root.position.x)
        y: Math.round(root.position.y + 6 * (1 - root.presentation))
        width: Math.round(root.position.width)
        height: Math.ceil(Math.min(root.position.height, Math.max(160, (content.item?.naturalHeight ?? 340) + 24)))
        opacity: root.presentation
        radius: Appearance.rounding.large
        color: root.glassy ? ColorUtils.applyAlpha(Appearance.colors.colLayer1Base, 0.94) : Appearance.colors.colLayer1
        border.width: Appearance.angelEverywhere || Appearance.inirEverywhere || Appearance.regaliaEverywhere ? 1 : 0
        border.color: Appearance.colors.colOutlineVariant
        StyledRectangularShadow { target: plate; z: -1 }
        MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons; onPressed: plate.forceActiveFocus() }
        Loader {
            id: content
            anchors.fill: parent
            anchors.margins: 12
            active: root.held !== null
            sourceComponent: root.held?.sheetPages ?? null
        }
        Binding { target: content.item; property: "availableWidth"; value: content.width; when: content.item !== null }
        Binding { target: content.item; property: "availableHeight"; value: content.height; when: content.item !== null }
        Binding { target: content.item; property: "embedded"; value: true; when: content.item !== null }
    }
}
