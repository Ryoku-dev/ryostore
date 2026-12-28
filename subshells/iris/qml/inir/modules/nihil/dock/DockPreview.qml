pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import inir.modules.common
import inir.services
import inir.modules.nihil.style
import inir.modules.nihil.state
import inir.modules.nihil.overview

// What an app in the dock holds, shown beside its icon after a moment: its name, and a picture of each of its windows to
// click (the middle button or the cross closes one). An app without windows, or with pictures off, shows its name alone.
NGlass {
    id: root

    property var app: null
    // The app's windows as the dock matched them to its icon, by the app's resolved identity: a raw app id differs in
    // case or form (Alacritty, org.gnome.Nautilus) and showed no window at all.
    property var appWindows: []
    property bool pictures: true
    property bool vertical: false
    // The screen's length along the dock: no more pictures than fit on it.
    property real space: 0

    readonly property real shotWidth: NihilStyle.s(208)
    readonly property real shotHeight: NihilStyle.s(124)
    readonly property real gap: NihilStyle.s(8)
    readonly property real pad: NihilStyle.s(10)
    readonly property real head: NihilStyle.s(36)
    // A long name ends in an ellipsis, so the pane never grows past this with it.
    readonly property real nameMax: NihilStyle.s(280)
    readonly property int fits: {
        const step = root.vertical ? root.shotHeight + NihilStyle.s(26) + root.gap : root.shotWidth + root.gap
        const room = root.space - NihilStyle.s(16) - (root.vertical ? root.head + root.pad : root.pad * 2) + root.gap
        return NihilStyle.clamp(Math.floor(room / step), 1, 6)
    }
    // The most it reaches out from the dock: the dock keeps this room, so its window never resizes as a preview opens.
    readonly property real reach: root.vertical
        ? (root.pictures ? Math.max(root.shotWidth, root.nameMax + NihilStyle.s(8)) + root.pad * 2 : root.nameMax + NihilStyle.s(28))
        : (root.pictures ? root.head + root.shotHeight + NihilStyle.s(26) + root.pad : root.head)

    // In a steady order, so focusing one does not shuffle the pictures.
    readonly property var windows: root.app ? (CompositorService.isJay ? root.appWindows : root.appWindows.slice().sort((a, b) => a.id - b.id)).slice(0, root.fits) : []
    readonly property var byId: {
        const map = {}
        for (const win of root.windows) map[win.id] = win
        return map
    }
    readonly property string pictured: root.showsWindows && !CompositorService.isJay ? root.windows.map(win => win.id).join(",") : ""
    readonly property string name: root.app ? (AppSearch.lookupDesktopEntry(root.app.appId)?.name ?? root.app.appId) : ""
    readonly property bool showsWindows: root.pictures && root.windows.length > 0
    readonly property real nameWidth: Math.min(title.implicitWidth, root.nameMax)
    readonly property bool hovered: hover.hovered
    // A window was picked: the dock closes the preview.
    signal chosen()

    implicitWidth: root.showsWindows ? Math.max(shots.implicitWidth, root.nameWidth + NihilStyle.s(8)) + root.pad * 2 : root.nameWidth + NihilStyle.s(28)
    implicitHeight: root.showsWindows ? root.head + shots.implicitHeight + root.pad : root.head
    radius: root.showsWindows ? NihilStyle.radiusCard : root.height / 2
    tint: NihilStyle.menuBackground
    followPointer: true

    HoverHandler { id: hover }

    // The pictures on hand show at once; fresh ones are taken once the pointer stays a moment, as ii's dock does, and
    // not at each change of a window, which made a click on a picture wait for the capture.
    Timer {
        id: capture
        interval: 260
        onTriggered: if (root.visible && root.showsWindows && !CompositorService.isJay) WindowPreviewService.captureForTaskView(root.windows.map(win => win.id), 30000)
    }
    onPicturedChanged: if (root.visible && root.pictured.length > 0) capture.restart()
    onVisibleChanged: {
        if (!root.visible) capture.stop()
        else if (root.pictured.length > 0) {
            WindowPreviewService.initialize()
            capture.restart()
        }
    }

    NText {
        id: title
        x: root.showsWindows ? root.pad + NihilStyle.s(4) : NihilStyle.s(14)
        y: root.showsWindows ? NihilStyle.s(10) : (parent.height - height) / 2
        width: root.showsWindows ? parent.width - root.pad * 2 - NihilStyle.s(8) : parent.width - NihilStyle.s(28)
        text: root.appWindows.length > 1 ? Translation.tr("%1 · %2 windows").arg(root.name).arg(root.appWindows.length) : root.name
        font.weight: Font.DemiBold
    }

    Grid {
        id: shots
        visible: root.showsWindows
        x: root.pad
        y: root.head
        columns: root.vertical ? 1 : -1
        rows: root.vertical ? -1 : 1
        spacing: root.gap
        Repeater {
            // Keyed by window id: a window that changes keeps its picture instead of being built again.
            model: ScriptModel { values: root.showsWindows ? root.windows.map(win => win.handle ?? win.id) : [] }
            MouseArea {
                id: shot
                required property var modelData
                readonly property var win: (CompositorService.isJay ? root.windows.find(win => win.handle === shot.modelData) : root.byId[shot.modelData]) ?? ({})
                width: root.shotWidth
                height: root.shotHeight + NihilStyle.s(26)
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                acceptedButtons: Qt.LeftButton | Qt.MiddleButton
                Accessible.role: Accessible.Button
                Accessible.name: shot.win.title ?? ""
                onClicked: mouse => {
                    if (mouse.button === Qt.MiddleButton) {
                        if (CompositorService.isJay) shot.win.handle?.close()
                        else NiriService.closeWindow(shot.modelData)
                    } else {
                        if (CompositorService.isJay) shot.win.handle?.activate()
                        else NiriService.focusWindow(shot.modelData)
                        root.chosen()
                    }
                }
                WindowShot {
                    id: picture
                    width: root.shotWidth
                    height: root.shotHeight
                    radius: NihilStyle.r(12)
                    windowId: CompositorService.isJay ? -1 : shot.modelData
                    appId: shot.win.app_id ?? ""
                    decodeWidth: 480
                    jayToplevel: CompositorService.isJay ? shot.win.handle : null
                    live: root.visible
                }
                Rectangle {
                    anchors.fill: picture
                    radius: picture.radius
                    color: "transparent"
                    border.width: shot.win.is_focused ? 2 : 1
                    border.color: shot.win.is_focused ? NihilStyle.accent : shot.containsMouse ? Qt.alpha(NihilStyle.text, 0.4) : NihilStyle.border
                }
                NButton {
                    visible: shot.containsMouse
                    anchors.right: picture.right
                    anchors.top: picture.top
                    anchors.margins: NihilStyle.s(6)
                    width: NihilStyle.s(26)
                    height: width
                    icon: "close"
                    iconSize: NihilStyle.s(13)
                    tone: NihilStyle.scrim
                    Accessible.name: Translation.tr("Close")
                    onClicked: {
                        if (CompositorService.isJay) shot.win.handle?.close()
                        else NiriService.closeWindow(shot.modelData)
                    }
                }
                NText {
                    anchors.bottom: parent.bottom
                    x: NihilStyle.s(2)
                    width: parent.width - NihilStyle.s(4)
                    text: shot.win.title ?? ""
                    font.pixelSize: NihilStyle.textSmall
                    color: shot.win.is_focused ? NihilStyle.text : NihilStyle.textSecondary
                }
            }
        }
    }
}
