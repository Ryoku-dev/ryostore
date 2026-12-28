pragma Singleton

import QtQuick
import inir.services
import inir.modules.common

// The dashboard and both editors share the same catalog and saved arrangement.
QtObject {
    id: root
    readonly property var zones: ["left", "center", "right"]
    property var cardHeights: ({})
    readonly property var catalog: ({
        welcome: { icon: "waving_hand", label: Translation.tr("Welcome") },
        clock: { icon: "schedule", label: Translation.tr("Clock") },
        system: { icon: "monitoring", label: Translation.tr("System usage") },
        github: { icon: "deployed_code", label: Translation.tr("GitHub activity") },
        notifications: { icon: "notifications", label: Translation.tr("Notifications") },
        todo: { icon: "checklist", label: Translation.tr("To Do") },
        media: { icon: "music_note", label: Translation.tr("Media player") },
        weather: { icon: "partly_cloudy_day", label: Translation.tr("Weather") },
        calendar: { icon: "calendar_month", label: Translation.tr("Calendar") },
        agenda: { icon: "event_upcoming", label: Translation.tr("Agenda") },
        notes: { icon: "edit_note", label: Translation.tr("Notes") },
        focus: { icon: "timer", label: Translation.tr("Focus") }
    })
    readonly property var defaults: ({
        left: ["welcome", "calendar", "github"],
        center: ["notifications", "media", "todo"],
        right: ["clock", "weather", "system"]
    })
    readonly property var presets: ({
        overview: root.defaults,
        focus: { left: ["clock", "focus"], center: ["todo", "notes"], right: ["agenda", "calendar"] },
        media: { left: ["welcome", "weather"], center: ["media"], right: ["system", "notifications"] },
        minimal: { left: [], center: ["clock", "media", "todo"], right: [] }
    })
    readonly property var current: ({
        left: (Config.options?.material?.dashboard?.layout?.left ?? root.defaults.left).slice(),
        center: (Config.options?.material?.dashboard?.layout?.center ?? root.defaults.center).slice(),
        right: (Config.options?.material?.dashboard?.layout?.right ?? root.defaults.right).slice()
    })
    readonly property string currentPreset: {
        for (const id of Object.keys(root.presets)) {
            if (root.zones.every(zone => JSON.stringify(root.current[zone]) === JSON.stringify(root.presets[id][zone])))
                return id
        }
        return "custom"
    }
    readonly property var saved: {
        try {
            const value = JSON.parse(Config.options?.material?.dashboard?.savedLayout ?? "")
            return value && root.zones.every(zone => Array.isArray(value[zone])
                && value[zone].every(id => typeof id === "string" && !!root.catalog[id])) ? value : null
        } catch (_) { return null }
    }
    function applyPreset(id: string): void {
        const layout = root.presets[id]
        if (!layout) return
        const changes = {}
        if (root.currentPreset === "custom" || !root.saved)
            changes["material.dashboard.savedLayout"] = JSON.stringify(root.current)
        for (const zone of root.zones)
            changes["material.dashboard.layout." + zone] = layout[zone].slice()
        Config.setNestedValues(changes)
    }
    function restore(): void {
        if (!root.saved) return
        const changes = {}
        for (const zone of root.zones)
            changes["material.dashboard.layout." + zone] = root.saved[zone].slice()
        Config.setNestedValues(changes)
    }
}
