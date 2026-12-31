import QtQuick
import inir.services
import inir.modules.common
import inir.modules.common.functions

// What the desktop's page tells, whoever draws it (the engine's page, a Design's): the workspaces and the app in front on
// this screen, the hours ahead, what comes next and what each block has to show.
QtObject {
    id: page
    required property var island
    readonly property var workspaces: CompositorService.isJay
        ? CompositorService.jayWorkspacesOnOutput(page.island.targetScreen?.name ?? "")
        : CompositorService.isNiri
        ? (NiriService.allWorkspaces ?? []).filter(ws => ws.output === page.island.targetScreen?.name
            && !MinimizedWindows.isStashWorkspace(ws.id)) : []
    readonly property var activeWorkspace: page.workspaces.find(ws => ws.is_active) ?? null
    readonly property var focusedWindow: {
        if (CompositorService.isJay) return CompositorService.activeWindowOnOutput(page.island.targetScreen?.name ?? "")
        const ws = page.activeWorkspace
        if (!ws) return null
        const onWorkspace = (NiriService.windows ?? []).filter(w => w.workspace_id === ws.id)
        const stamp = w => (w.focus_timestamp?.secs ?? 0) * 1e9 + (w.focus_timestamp?.nanos ?? 0)
        return onWorkspace.find(w => w.id === ws.active_window_id)
            ?? onWorkspace.slice().sort((a, b) => stamp(b) - stamp(a))[0] ?? null
    }
    readonly property var customModules: ["left", "center", "right"]
        .reduce((all, slot) => all.concat(page.island.options?.[slot + "Modules"] ?? []), [])
        .filter(id => String(id).startsWith("custom:") && CustomWidgets.ready
            && CustomWidgets.widgets.some(w => "custom:" + w.id === id && String(w.faces?.iris?.path ?? "").length > 0))
    readonly property bool weatherReady: Weather.enabled && !String(Weather.data?.temp ?? "--").startsWith("--")
    readonly property var hours: Array.from(Weather.data?.hourly ?? []).slice(0, 6)
    readonly property var nextEvent: {
        void DateTime.clock.date
        return Events.getUpcomingEvents(7)[0] ?? null
    }
    readonly property int pendingTasks: Todo.list.filter(task => !task.done).length
    function blockAvailable(kind: string): bool {
        if (kind === "context") return page.focusedWindow !== null || page.workspaces.length > 1
        if (kind === "workspaces") return page.workspaces.length > 0
        if (kind === "modules") return page.customModules.length > 0
        if (kind === "forecast") return page.weatherReady && page.hours.length > 1
        if (kind === "agenda") return page.nextEvent !== null || page.pendingTasks > 0
        return page.island.desktopBlockKinds.includes(kind)
    }
    readonly property date nextWhen: page.nextEvent ? new Date(page.nextEvent.dateTime) : DateTime.clock.date
    readonly property string nextText: {
        if (!page.nextEvent) return ""
        const now = DateTime.clock.date
        const minutes = Math.round((page.nextWhen.getTime() - now.getTime()) / 60000)
        const time = Qt.locale().toString(page.nextWhen, Qt.locale().timeFormat(Locale.ShortFormat))
        if (minutes < 1) return Translation.tr("Now")
        if (minutes < 60) return Translation.tr("In %1 min").arg(minutes)
        const today = new Date(now); today.setHours(0, 0, 0, 0)
        const day = new Date(page.nextWhen); day.setHours(0, 0, 0, 0)
        const days = Math.round((day.getTime() - today.getTime()) / 86400000)
        if (days === 0) return Translation.tr("Today · %1").arg(time)
        if (days === 1) return Translation.tr("Tomorrow · %1").arg(time)
        return Translation.locale.toString(page.nextWhen, "dddd") + " · " + time
    }
}
