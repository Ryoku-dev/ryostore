pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import inir.modules.common
import inir.services
import inir.modules.nihil.style
import inir.modules.nihil.state

// The dash: pinned and running apps on a strip of glass, and the key to the app grid.
NGlass {
    id: root

    required property string output
    // The room along its edge, for fitting the icons when their size is left to the dash.
    property real room: 1000
    signal menuAsked(var app, point at)

    readonly property var options: Config.options?.nihil?.dash
    // Size and glass; the desktop dock passes its own block.
    property var look: root.options
    // The overview follows `dash.position`; the desktop dock sets its own edge.
    property string position: root.options?.position ?? "left"
    readonly property bool vertical: root.position === "left" || root.position === "right"
    readonly property string showApps: (Config.options?.nihil?.modules?.appGrid ?? true) ? (root.options?.showApps ?? "end") : "hidden"
    readonly property var activeWorkspace: NihilState.workspacesOn(root.output).find(ws => ws.is_active)
    readonly property var apps: (TaskbarApps.apps ?? []).filter(app => {
        if (app.appId === "SEPARATOR") return false
        if (!(root.options?.isolateWorkspace ?? false)) return true
        return NihilState.windowsOfApp(app.appId).some(win => win.workspace_id === root.activeWorkspace?.id)
    })
    readonly property int keys: root.apps.length + (root.showApps === "hidden" ? 0 : 1)
    readonly property real iconSize: {
        const asked = root.look?.iconSize ?? 48
        if (asked > 0) return NihilStyle.s(asked)
        return NihilStyle.clamp((root.room - NihilStyle.s(12)) / Math.max(1, root.keys) - NihilStyle.s(12), NihilStyle.s(24), NihilStyle.s(64))
    }
    // The room around each icon grows with it, so a small dash stays small.
    readonly property real inset: Math.round(NihilStyle.clamp(root.iconSize * 0.2, NihilStyle.s(5), NihilStyle.s(12)))
    readonly property real cell: root.iconSize + root.inset
    readonly property real along: root.keys * root.cell + root.inset
    readonly property real across: root.cell + root.inset
    readonly property string tone: root.look?.tone ?? "default"

    implicitWidth: root.vertical ? root.across : root.along
    implicitHeight: root.vertical ? root.along : root.across
    radius: Math.min(NihilStyle.s(root.look?.radius ?? 999), root.across / 2)
    // In the scheme's own tone the glass keeps the floor that holds its marks over the picture.
    tint: NihilStyle.panelTint(root.tone, root.look?.opacity ?? 0.74)
    readonly property color stripInk: NihilStyle.panelInk(root.tone)
    readonly property color stripAccent: NihilStyle.panelAccent(root.tone, root.tint)
    followPointer: true

    function windowsOf(app: var): var { return NihilState.windowsOfApp(app.appId) }
    function launch(app: var): void {
        const entry = AppSearch.lookupDesktopEntry(app.appId)
        if (entry) AppSearch.launchEntry(entry)
        NihilState.closeOverview()
    }
    function press(app: var): void {
        const windows = root.windowsOf(app)
        const mode = root.options?.click ?? "activate"
        if (windows.length === 0 || mode === "newWindow") { root.launch(app); return }
        const here = windows.filter(win => win.workspace_id === root.activeWorkspace?.id)
        if (mode === "workspaceFirst" && here.length === 0) {
            NiriService.switchToWorkspaceById(windows[0].workspace_id)
            return
        }
        const recent = NiriService.mruWindowIds ?? []
        const pool = mode === "preferCurrent" && here.length > 0 ? here : windows
        const best = pool.slice().sort((a, b) => {
            const rank = id => { const at = recent.indexOf(id); return at < 0 ? recent.length : at }
            return rank(a.id) - rank(b.id)
        })[0]
        NiriService.focusWindow(best.id)
        NihilState.closeOverview()
    }
    // The wheel over an icon walks through that app's windows.
    // One notch steps once; a touchpad's small steps add up to a notch first.
    property real wheelRest: 0
    function wheeled(app: var, wheel: var): void {
        const mode = root.options?.scroll ?? "cycleWindowsAll"
        if (mode !== "cycleWindows" && mode !== "cycleWindowsAll") {
            wheel.accepted = false
            return
        }
        root.wheelRest += wheel.angleDelta.y !== 0 ? wheel.angleDelta.y : wheel.angleDelta.x
        if (Math.abs(root.wheelRest) < 120)
            return
        const by = root.wheelRest > 0 ? -1 : 1
        root.wheelRest = 0
        root.cycle(app, by)
    }
    function cycle(app: var, by: int): void {
        const everywhere = (root.options?.scroll ?? "cycleWindowsAll") === "cycleWindowsAll"
        const windows = root.windowsOf(app).filter(win => everywhere || win.workspace_id === root.activeWorkspace?.id)
        if (windows.length === 0) return
        // Over the overview the sheet holds the keys and no window has the focus: the workspace's front column counts.
        const at = windows.findIndex(win => win.is_focused || win.id === root.activeWorkspace?.active_window_id)
        NiriService.focusWindow(windows[at < 0 ? (by < 0 ? windows.length - 1 : 0) : (at + by + windows.length) % windows.length].id)
    }

    Component {
        id: appsKey
        NButton {
            width: root.cell
            height: root.cell
            tone: "transparent"
            ink: root.stripInk
            hoverFill: Qt.alpha(root.stripInk, 0.11)
            hoverBorder: Qt.alpha(root.stripInk, 0.1)
            icon: "apps"
            iconSize: root.iconSize * 0.6
            Accessible.name: Translation.tr("Show apps")
            onClicked: {
                NihilState.askedOn = root.output
                NihilState.toggleOverview("apps")
            }
        }
    }

    WheelHandler {
        enabled: (root.options?.scroll ?? "cycleWindowsAll") === "workspace"
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        onWheel: event => {
            root.wheelRest += event.angleDelta.y !== 0 ? event.angleDelta.y : event.angleDelta.x
            if (Math.abs(root.wheelRest) < 120)
                return
            NihilState.stepWorkspace(root.output, root.wheelRest > 0 ? -1 : 1)
            root.wheelRest = 0
        }
    }

    Flow {
        anchors.centerIn: parent
        flow: root.vertical ? Flow.TopToBottom : Flow.LeftToRight
        width: root.vertical ? root.cell : root.keys * root.cell
        height: root.vertical ? root.keys * root.cell : root.cell

        Loader { active: root.showApps === "start"; visible: active; sourceComponent: appsKey }

        Repeater {
            model: root.apps
            NButton {
                id: key
                required property var modelData
                readonly property int running: root.windowsOf(key.modelData).length
                readonly property bool urgent: root.windowsOf(key.modelData).some(win => win.is_urgent)
                width: root.cell
                height: root.cell
                tone: key.urgent ? Qt.alpha(root.stripInk, 0.11) : "transparent"
                hoverFill: Qt.alpha(root.stripInk, 0.11)
                hoverBorder: Qt.alpha(root.stripInk, 0.1)
                Accessible.name: AppSearch.lookupDesktopEntry(key.modelData.appId)?.name ?? key.modelData.appId
                onClicked: mouse => {
                    if (mouse?.button === Qt.MiddleButton) root.launch(key.modelData)
                    else if (mouse?.button === Qt.RightButton) root.menuAsked(key.modelData, key.mapToItem(null, mouse.x, mouse.y))
                    else root.press(key.modelData)
                }
                onWheel: wheel => root.wheeled(key.modelData, wheel)
                NAppIcon {
                    anchors.centerIn: parent
                    appId: key.modelData.appId
                    size: root.iconSize
                    scale: key.containsMouse ? 1.1 : 1
                    Behavior on scale { NumberAnimation { duration: NihilStyle.durationMedium; easing.type: Easing.OutCubic } }
                }
                Row {
                    visible: (root.options?.runningDots ?? true) && key.running > 0
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: NihilStyle.s(1)
                    spacing: NihilStyle.s(3)
                    Repeater {
                        model: (root.options?.runningStyle ?? "dot") === "line" ? 1 : Math.min(key.running, 4)
                        Rectangle {
                            width: (root.options?.runningStyle ?? "dot") === "line" ? root.iconSize * 0.5 : NihilStyle.s(4)
                            height: NihilStyle.s((root.options?.runningStyle ?? "dot") === "line" ? 3 : 4)
                            radius: height / 2
                            color: root.stripAccent
                        }
                    }
                }
            }
        }

        Loader { active: root.showApps === "end"; visible: active; sourceComponent: appsKey }
    }
}
