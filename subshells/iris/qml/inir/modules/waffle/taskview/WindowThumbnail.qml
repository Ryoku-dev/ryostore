pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Widgets
import inir
import inir.services
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.waffle.looks
import inir.modules.waffle.bar
import inir.modules.waffle.state

Item {
    id: root

    required property var windowData
    required property int workspaceSlot
    required property int indexInWorkspace
    required property int totalInWorkspace
    required property real thumbnailWidth
    required property real thumbnailHeight
    required property real workspaceSpacing
    property var placement: null
    required property real screenWidth

    property real proportion: 1.0
    property real proportionOffset: 0.0
    property real tileWidth: 0
    property int previewTotalInWorkspace: totalInWorkspace
    property bool isBeingDragged: false
    property bool isKeyboardFocused: false
    property string searchQuery: ""

    // Track focus state - compare with currently focused window
    property var _focusedWindowId: {
        if (CompositorService.isJay) return CompositorService.jayActiveWindow?.id ?? ""
        const wins = NiriService.windows ?? []
        const focused = wins.find(w => w.is_focused)
        return focused?.id ?? -1
    }
    readonly property var jayToplevel: CompositorService.isJay
        ? CompositorService.jayToplevelForWindow(String(windowData?.id ?? "")) : null
    readonly property bool canControl: !CompositorService.isJay || !!jayToplevel
    readonly property bool isFocused: windowData?.id === _focusedWindowId

    readonly property bool isMaximized: tileWidth > 0 && tileWidth >= (screenWidth - 60)

    function highlightText(text: string): string {
        const plain = part => part.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;")
        const at = searchQuery.length > 0 ? text.toLowerCase().indexOf(searchQuery.toLowerCase()) : -1
        if (at < 0) return plain(text)
        const end = at + searchQuery.length
        return plain(text.slice(0, at)) + "<font color='" + Lattice.accentText + "'><b>" + plain(text.slice(at, end)) + "</b></font>" + plain(text.slice(end))
    }

    signal dragStarted(int workspaceIdx, int windowId)
    signal dragEnded()
    signal dragCanceled()
    signal focusRequested(int workspaceSlot)  // Request to center this workspace

    // Layout calculations - uniform padding for centered content
    readonly property real padding: Lattice.space4
    readonly property real gap: Lattice.space3
    readonly property int effectiveTotal: isBeingDragged ? totalInWorkspace : previewTotalInWorkspace
    readonly property real totalGaps: gap * Math.max(0, effectiveTotal - 1)
    readonly property real availableWidth: thumbnailWidth - padding * 2 - totalGaps
    readonly property real cellWidth: availableWidth * proportion
    readonly property real cellHeight: thumbnailHeight - padding * 2
    readonly property real titleBarHeight: placement ? Lattice.s(36) : Lattice.s(28)

    readonly property real wsOffsetX: workspaceSlot * (thumbnailWidth + workspaceSpacing)
    readonly property real baseX: placement ? placement.x : wsOffsetX + padding + (availableWidth * proportionOffset) + (gap * indexInWorkspace)
    readonly property real baseY: placement ? placement.y : padding

    x: baseX
    y: baseY
    width: placement?.width ?? cellWidth
    height: placement?.height ?? cellHeight

    Drag.keys: ["windowId"]
    Drag.mimeData: ({ "windowId": (windowData?.id ?? 0).toString() })
    z: Drag.active ? 1000 : 0

    property bool hovered: false
    property bool closeHovered: false

    // Entry animation - respects GameMode
    opacity: 0
    scale: 0.9

    Component.onCompleted: {
        if (Lattice.motion) {
            windowEntryAnim.start()
        } else {
            opacity = 1
            scale = 1
        }
    }

    SequentialAnimation {
        id: windowEntryAnim
        PauseAnimation { duration: Lattice.ms(Math.min(8, root.workspaceSlot * 3 + root.indexInWorkspace) * 30) }
        ParallelAnimation {
            NumberAnimation {
                target: root
                property: "opacity"
                to: 1
                duration: Lattice.calm
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Lattice.decelerate
            }
            NumberAnimation {
                target: root
                property: "scale"
                to: 1
                duration: Lattice.slow
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Lattice.decelerate
            }
        }
    }

    Behavior on x {
        enabled: !root.Drag.active
        NumberAnimation {
            duration: Lattice.calm
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Lattice.glide
        }
    }
    Behavior on y {
        enabled: !root.Drag.active
        NumberAnimation {
            duration: Lattice.calm
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Lattice.glide
        }
    }
    Behavior on width {
        enabled: !root.Drag.active
        NumberAnimation {
            duration: Lattice.calm
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Lattice.glide
        }
    }
    Behavior on height {
        enabled: !root.Drag.active
        NumberAnimation {
            duration: Lattice.calm
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Lattice.glide
        }
    }

    Item {
        id: windowContainer
        anchors.fill: parent

        Behavior on opacity {
            NumberAnimation { duration: Lattice.brisk }
        }

        LSurface {
            anchors.fill: parent
            level: "sheet"
            elevation: root.hovered || root.isKeyboardFocused || root.Drag.active ? 28 : 12
            radius: Lattice.radiusPanel
            color: root.hovered || root.Drag.active ? Lattice.taskCardHover : Lattice.taskCard
            outline: root.hovered ? Lattice.accent : Lattice.strokeSurface
        }
        Rectangle {
            visible: root.hovered
            anchors.fill: parent
            radius: Lattice.radiusPanel
            color: "transparent"
            border.width: 2
            border.color: Lattice.accent
        }

        ClippingRectangle {
            id: windowRect
            anchors.fill: parent
            anchors.margins: 1
            radius: Lattice.radiusPanel - 1
            color: "transparent"

            // Title bar
            Item {
                id: titleBar
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.right: parent.right
                height: root.titleBarHeight
                z: 1

                LAppIcon {
                    id: appMark
                    x: Lattice.space3
                    anchors.verticalCenter: parent.verticalCenter
                    appId: root.windowData?.app_id ?? ""
                    size: Lattice.s(16)
                }
                LText {
                    id: caption
                    anchors.left: appMark.right
                    anchors.leftMargin: Lattice.space3
                    anchors.right: parent.right
                    anchors.rightMargin: root.canControl ? root.titleBarHeight : Lattice.space3
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.highlightText(root.windowData?.title ?? "")
                    textFormat: Text.StyledText
                    kind: "caption"
                    strong: root.isFocused
                    elide: Text.ElideRight
                }
                Rectangle {
                    visible: root.isFocused
                    anchors { horizontalCenter: appMark.horizontalCenter; bottom: parent.bottom }
                    width: Lattice.s(12)
                    height: Lattice.s(2)
                    radius: Lattice.radiusIndicator
                    color: Lattice.accent
                }
            }

            // Preview area - shows icon first, preview fades in when ready
            Item {
                id: previewArea
                anchors.top: titleBar.bottom
                anchors.leftMargin: Lattice.space3 - 1
                anchors.rightMargin: Lattice.space3 - 1
                anchors.bottomMargin: Lattice.space3 - 1
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom

                readonly property int windowId: CompositorService.isJay ? -1 : root.windowData?.id ?? 0
                property string previewUrl: ""

                // Loading shimmer effect
                Rectangle {
                    id: shimmerBg
                    anchors.fill: parent
                    color: Lattice.layerQuiet
                    visible: windowPreview.status !== Image.Ready && !liveShot.streaming

                    Rectangle {
                        id: shimmer
                        width: parent.width * 0.4
                        height: parent.height
                        x: -width
                        gradient: Gradient {
                            orientation: Gradient.Horizontal
                            GradientStop { position: 0.0; color: "transparent" }
                            GradientStop { position: 0.5; color: Lattice.subtleHover }
                            GradientStop { position: 1.0; color: "transparent" }
                        }

                        SequentialAnimation on x {
                            running: shimmerBg.visible && previewArea.previewUrl !== "" && Lattice.motion
                            loops: Animation.Infinite
                            NumberAnimation {
                                from: -shimmer.width
                                to: shimmerBg.width
                                duration: 1200
                                easing.type: Easing.InOutQuad
                            }
                            PauseAnimation { duration: 400 }
                        }
                    }
                }

                // Always visible icon - shown until preview loads
                LAppIcon {
                    id: fallbackIcon
                    anchors.centerIn: parent
                    appId: root.windowData?.app_id ?? ""
                    size: Math.round(Math.min(Lattice.s(56), parent.width * 0.5))
                    opacity: windowPreview.status === Image.Ready || liveShot.streaming ? 0 : 0.8

                    Behavior on opacity {
                        NumberAnimation {
                            duration: Lattice.calm
                            easing.type: Easing.OutQuad
                        }
                    }
                }

                // Preview image - fill container
                Image {
                    id: windowPreview
                    source: previewArea.previewUrl
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    smooth: true
                    mipmap: true
                    anchors.fill: parent
                    opacity: status === Image.Ready && !liveShot.streaming ? 1 : 0

                    Behavior on opacity {
                        NumberAnimation {
                            duration: Lattice.calm
                            easing.type: Easing.OutQuad
                        }
                    }
                }

                // The window itself, streamed over the still while Task View is open.
                LiveWindowCapture {
                    id: liveShot
                    anchors.fill: windowPreview
                    windowId: previewArea.windowId > 0 ? previewArea.windowId : -1
                    jayToplevel: root.jayToplevel
                    active: WaffleState.taskViewOpen
                }

                // Listen for preview updates
                Connections {
                    target: CompositorService.isJay ? null : WindowPreviewService
                    function onPreviewUpdated(updatedId: int): void {
                        if (updatedId === previewArea.windowId) {
                            const url = WindowPreviewService.getPreviewUrl(updatedId)
                            previewArea.previewUrl = url
                        }
                    }
                    function onCaptureComplete(): void {
                        // Refresh URL in case cache changed
                        const url = WindowPreviewService.getPreviewUrl(previewArea.windowId)
                        if (url) {
                            previewArea.previewUrl = url
                        }
                    }
                }

                // Also watch for previewCache changes directly
                Connections {
                    target: CompositorService.isJay ? null : WindowPreviewService
                    function onPreviewCacheChanged(): void {
                        if (!previewArea.previewUrl) {
                            const url = WindowPreviewService.getPreviewUrl(previewArea.windowId)
                            if (url) previewArea.previewUrl = url
                        }
                    }
                }

                // Check if preview already exists on load
                Component.onCompleted: {
                    // Delay slightly to ensure service is ready
                    Qt.callLater(() => {
                        if (CompositorService.isJay) return
                        const url = WindowPreviewService.getPreviewUrl(windowId)
                        if (url) {
                            previewUrl = url
                        }
                    })
                }
            }
        }

        LFocusRing { round: Lattice.radiusPanel; shown: root.isKeyboardFocused }

        Item {
            anchors.fill: parent
            z: 10

            DragEscape {
                id: thumbEscape
                active: root.isBeingDragged
            }

            // Drag/click area
            MouseArea {
                id: dragArea
                anchors.fill: parent
                hoverEnabled: true
                enabled: !thumbEscape.letGo
                drag.target: CompositorService.isJay ? null : root
                acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton

                property real pressX: 0
                property real pressY: 0
                property bool wasDragging: false

                onEntered: root.hovered = true
                onExited: if (!root.closeHovered) root.hovered = false

                onPressed: mouse => {
                    if (mouse.x > parent.width - 20 && mouse.y < 20) {
                        mouse.accepted = false
                        return
                    }

                    // Middle-click to close window
                    if (mouse.button === Qt.MiddleButton) {
                        CompositorService.taskViewWindowAction(root.windowData?.id, true)
                        return
                    }

                    // Right-click opens context menu (no drag)
                    if (mouse.button === Qt.RightButton) {
                        if (!root.canControl) return
                        // Close any other open menu first
                        if (GlobalStates.activeTaskViewMenu && GlobalStates.activeTaskViewMenu !== contextMenu) {
                            GlobalStates.activeTaskViewMenu.active = false
                        }
                        GlobalStates.activeTaskViewMenu = contextMenu
                        contextMenu.active = true
                        mouse.accepted = true
                        return
                    }

                    // Only left button starts drag
                    pressX = mouse.x
                    pressY = mouse.y
                    wasDragging = false
                    if (CompositorService.isJay) return
                    root.isBeingDragged = true
                    const ws = NiriService.workspaces?.[root.windowData?.workspace_id]
                    root.dragStarted(ws?.idx ?? -1, root.windowData?.id ?? -1)
                    root.Drag.active = true
                    root.Drag.source = root
                    root.Drag.hotSpot.x = mouse.x
                    root.Drag.hotSpot.y = mouse.y
                }

                onPositionChanged: mouse => {
                    // Only track drag for left button
                    if (root.Drag.active && mouse.buttons & Qt.LeftButton) {
                        const dx = Math.abs(mouse.x - pressX)
                        const dy = Math.abs(mouse.y - pressY)
                        if (dx > 10 || dy > 10) wasDragging = true
                    }
                }

                onReleased: mouse => {
                    if (mouse.button !== Qt.LeftButton) return

                    const wasActualDrag = wasDragging

                    if (root.isBeingDragged) {
                        root.Drag.active = false
                        root.isBeingDragged = false
                        root.dragEnded()
                    }
                    root.x = Qt.binding(() => root.baseX)
                    root.y = Qt.binding(() => root.baseY)

                    // Left click without drag = focus window and center on its workspace
                    if (mouse.button === Qt.LeftButton && !wasActualDrag) {
                        root.focusRequested(root.workspaceSlot)
                        if (!CompositorService.taskViewWindowAction(root.windowData?.id, false)) return
                        if (Config.options?.waffles?.taskView?.closeOnSelect) {
                            WaffleState.taskViewOpen = false
                        }
                    }
                }

                // Esc or a lost grab: the window stays where it was
                onCanceled: {
                    if (!root.isBeingDragged) return
                    root.Drag.active = false
                    root.isBeingDragged = false
                    root.dragCanceled()
                    root.x = Qt.binding(() => root.baseX)
                    root.y = Qt.binding(() => root.baseY)
                }

                onDoubleClicked: mouse => {
                    if (mouse.button === Qt.LeftButton) {
                        if (CompositorService.taskViewWindowAction(root.windowData?.id, false))
                            WaffleState.taskViewOpen = false
                    }
                }
            }

            LToolTip {
                text: root.windowData?.title ?? ""
                extraVisibleCondition: false
                alternativeVisibleCondition: root.hovered && caption.truncated && !root.Drag.active && !root.closeHovered
            }

            // Close button in titleBar corner
            Rectangle {
                id: closeBtn
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: Lattice.s(5)
                width: Lattice.s(28)
                height: Lattice.space7
                radius: Lattice.radiusControl
                color: closeBtnArea.containsMouse ? Lattice.critical : "transparent"
                visible: root.canControl && root.hovered && !root.Drag.active
                z: 20

                Behavior on color {
                    animation: ColorAnimation { duration: Lattice.quick; easing.type: Easing.BezierSpline; easing.bezierCurve: Lattice.glide }
                }

                LIcon {
                    anchors.centerIn: parent
                    name: "dismiss"
                    size: Lattice.s(12)
                    color: closeBtnArea.containsMouse ? Lattice.on(Lattice.critical) : Lattice.text
                }

                MouseArea {
                    id: closeBtnArea
                    anchors.fill: parent
                    hoverEnabled: true
                    onEntered: { root.hovered = true; root.closeHovered = true }
                    onExited: root.closeHovered = false
                    onClicked: CompositorService.taskViewWindowAction(root.windowData?.id, true)
                }
            }

        }

        // Context menu - waffle style, positioned below thumbnail
        BarMenu {
            id: contextMenu
            anchorItem: windowContainer
            popupBelow: true
            closeOnFocusLost: false
            closeOnHoverLost: true
            anchorHovered: root.hovered

            onActiveChanged: {
                if (!active && GlobalStates.activeTaskViewMenu === contextMenu) {
                    GlobalStates.activeTaskViewMenu = null
                }
            }

            model: [
                {
                    iconName: "open",
                    text: Translation.tr("Switch to Window"),
                    action: () => {
                        contextMenu.active = false
                        if (CompositorService.taskViewWindowAction(root.windowData?.id, false))
                            WaffleState.taskViewOpen = false
                    }
                },
                { type: "separator" },
                {
                    iconName: "dismiss",
                    text: Translation.tr("Close Window"),
                    action: () => {
                        contextMenu.active = false
                        CompositorService.taskViewWindowAction(root.windowData?.id, true)
                    }
                }
            ]
        }
    }
}
