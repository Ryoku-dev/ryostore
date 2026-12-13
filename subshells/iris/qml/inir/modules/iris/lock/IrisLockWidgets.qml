pragma ComponentBehavior: Bound

import QtQuick
import inir
import inir.services
import inir.modules.common
import inir.modules.background.widgets
import inir.modules.background.widgets.clock
import inir.modules.background.widgets.mediaControls
import inir.modules.background.widgets.weather
import inir.modules.background.widgets.systemMonitor
import inir.modules.background.widgets.battery
import inir.modules.background.widgets.notes
import inir.modules.background.widgets.calendar
import inir.modules.background.widgets.todo
import inir.modules.background.widgets.timers
import inir.modules.background.widgets.dateBadge
import inir.modules.background.widgets.uptime
import inir.modules.background.widgets.controls
import inir.modules.background.widgets.screenTime
import inir.modules.background.widgets.palette
import inir.modules.background.widgets.lyrics
import inir.modules.background.widgets.dayProgress
import inir.modules.background.widgets.worldClock
import inir.modules.background.widgets.userCard
import inir.modules.background.widgets.newsTicker
import inir.modules.iris.widgets
import inir.modules.iris.style
import inir.modules.iris.components
import inir.modules.iris.state

Item {
    id: root

    property string screenName: ""
    readonly property string scope: DesktopWidgetLayout.lockScope(root.screenName)
    readonly property var shown: {
        Config.revision
        if (root.screenName.length === 0) return []
        return IrisFaceData.galleryEntries.map(entry => entry.key)
            .filter(key => DesktopWidgetLayout.enabled(root.scope, key, false))
    }

    // While the lock is being designed, a tapped widget becomes the selection ("widget:<key>") and the
    // inspector opens its own Look on this scope, so the lock keeps shapes and materials of its own.
    readonly property string selectedKey: IrisState.lockEdit && IrisState.lockSelection.startsWith("widget:")
        ? IrisState.lockSelection.slice(7) : ""
    readonly property var selectedItem: root.selectedKey.length > 0 ? root.item(root.selectedKey) : null
    function showTab(): void {
        if (root.selectedItem && IrisState.lockWidgetTab.length > 0) root.selectedItem._quickTab = IrisState.lockWidgetTab
    }
    onSelectedItemChanged: root.showTab()
    Connections {
        target: IrisState
        function onLockWidgetTabChanged(): void { root.showTab() }
    }
    function item(key: string): var {
        for (let i = 0; i < slots.count; i++) {
            const slot = slots.itemAt(i)
            if (slot?.modelData === key) return slot.item ?? null
        }
        return null
    }

    Rectangle {
        readonly property real d: IrisStyle.density
        readonly property real pad: Math.round(8 * d)
        visible: root.selectedItem !== null
        z: 1
        x: (root.selectedItem?.x ?? 0) - pad
        y: (root.selectedItem?.y ?? 0) - pad
        width: (root.selectedItem?.width ?? 0) + pad * 2
        height: (root.selectedItem?.height ?? 0) + pad * 2
        // Round the widget it rings, grown by the gap (IrisWidgetFace's corner), so the two stay parallel.
        readonly property real faceRadius: (root.selectedItem?.cornerRadiusOverride ?? -1) >= 0 ? root.selectedItem.cornerRadiusOverride
            : Math.round((root.selectedItem?.widgetCardRadius ?? IrisStyle.radiusPlate) * (root.selectedItem?.scaleFactor ?? 1))
        radius: faceRadius + pad
        color: "transparent"
        border.width: Math.max(1, Math.round(1.5 * d))
        border.color: IrisStyle.accentOnMedia
        // Under Kiri the ring is the widget's own die grown by the gap, its cut parallel to the widget's.
    }

    Repeater {
        id: slots
        model: IrisFaceData.galleryEntries.map(entry => entry.key)
        delegate: Loader {
            id: slot
            required property string modelData
            active: root.shown.includes(slot.modelData)
            Connections {
                target: slot.item
                enabled: IrisState.lockEdit
                function onPressed(): void { IrisState.lockSelection = "widget:" + slot.modelData }
            }
            sourceComponent: ({
                clock: clockWidget, weather: weatherWidget, mediaControls: mediaWidget, controls: controlsWidget,
                monthCalendar: monthWidget, calendarUpcoming: upcomingWidget, todo: todoWidget, notes: notesWidget,
                timers: timersWidget, screenTime: screenTimeWidget, systemMonitor: vitalsWidget, battery: batteryWidget,
                worldClock: worldClockWidget, dayProgress: dayWidget, dateBadge: dateWidget, userCard: profileWidget,
                uptime: uptimeWidget, newsTicker: newsWidget, palette: paletteWidget, lyrics: lyricsWidget
            })[slot.modelData] ?? null
        }
    }

    Component { id: clockWidget; ClockWidget { visibleWhenLocked: true; outputName: root.scope; screenWidth: root.width; screenHeight: root.height; scaledScreenWidth: root.width; scaledScreenHeight: root.height; wallpaperScale: 1 } }
    Component { id: weatherWidget; WeatherWidget { visibleWhenLocked: true; outputName: root.scope; screenWidth: root.width; screenHeight: root.height; scaledScreenWidth: root.width; scaledScreenHeight: root.height; wallpaperScale: 1 } }
    Component { id: mediaWidget; MediaControlsWidget { visibleWhenLocked: true; outputName: root.scope; screenWidth: root.width; screenHeight: root.height; scaledScreenWidth: root.width; scaledScreenHeight: root.height; wallpaperScale: 1 } }
    Component { id: controlsWidget; ControlsWidget { visibleWhenLocked: true; outputName: root.scope; screenWidth: root.width; screenHeight: root.height; scaledScreenWidth: root.width; scaledScreenHeight: root.height; wallpaperScale: 1 } }
    Component { id: monthWidget; MonthCalendarWidget { visibleWhenLocked: true; outputName: root.scope; screenWidth: root.width; screenHeight: root.height; scaledScreenWidth: root.width; scaledScreenHeight: root.height; wallpaperScale: 1 } }
    Component { id: upcomingWidget; CalendarUpcomingWidget { visibleWhenLocked: true; outputName: root.scope; screenWidth: root.width; screenHeight: root.height; scaledScreenWidth: root.width; scaledScreenHeight: root.height; wallpaperScale: 1 } }
    Component { id: todoWidget; TodoWidget { visibleWhenLocked: true; outputName: root.scope; screenWidth: root.width; screenHeight: root.height; scaledScreenWidth: root.width; scaledScreenHeight: root.height; wallpaperScale: 1 } }
    Component { id: notesWidget; NotesWidget { visibleWhenLocked: true; outputName: root.scope; screenWidth: root.width; screenHeight: root.height; scaledScreenWidth: root.width; scaledScreenHeight: root.height; wallpaperScale: 1 } }
    Component { id: timersWidget; TimerWidget { visibleWhenLocked: true; outputName: root.scope; screenWidth: root.width; screenHeight: root.height; scaledScreenWidth: root.width; scaledScreenHeight: root.height; wallpaperScale: 1 } }
    Component { id: screenTimeWidget; ScreenTimeWidget { visibleWhenLocked: true; outputName: root.scope; screenWidth: root.width; screenHeight: root.height; scaledScreenWidth: root.width; scaledScreenHeight: root.height; wallpaperScale: 1 } }
    Component { id: lyricsWidget; LyricsWidget { visibleWhenLocked: true; outputName: root.scope; screenWidth: root.width; screenHeight: root.height; scaledScreenWidth: root.width; scaledScreenHeight: root.height; wallpaperScale: 1 } }
    Component { id: paletteWidget; PaletteWidget { visibleWhenLocked: true; outputName: root.scope; screenWidth: root.width; screenHeight: root.height; scaledScreenWidth: root.width; scaledScreenHeight: root.height; wallpaperScale: 1 } }
    Component { id: vitalsWidget; SystemMonitorWidget { visibleWhenLocked: true; outputName: root.scope; screenWidth: root.width; screenHeight: root.height; scaledScreenWidth: root.width; scaledScreenHeight: root.height; wallpaperScale: 1 } }
    Component { id: batteryWidget; BatteryWidget { visibleWhenLocked: true; outputName: root.scope; screenWidth: root.width; screenHeight: root.height; scaledScreenWidth: root.width; scaledScreenHeight: root.height; wallpaperScale: 1 } }
    Component { id: worldClockWidget; WorldClockWidget { visibleWhenLocked: true; outputName: root.scope; screenWidth: root.width; screenHeight: root.height; scaledScreenWidth: root.width; scaledScreenHeight: root.height; wallpaperScale: 1 } }
    Component { id: dayWidget; DayProgressWidget { visibleWhenLocked: true; outputName: root.scope; screenWidth: root.width; screenHeight: root.height; scaledScreenWidth: root.width; scaledScreenHeight: root.height; wallpaperScale: 1 } }
    Component { id: dateWidget; DateBadgeWidget { visibleWhenLocked: true; outputName: root.scope; screenWidth: root.width; screenHeight: root.height; scaledScreenWidth: root.width; scaledScreenHeight: root.height; wallpaperScale: 1 } }
    Component { id: profileWidget; UserCardWidget { visibleWhenLocked: true; outputName: root.scope; screenWidth: root.width; screenHeight: root.height; scaledScreenWidth: root.width; scaledScreenHeight: root.height; wallpaperScale: 1 } }
    Component { id: uptimeWidget; UptimeWidget { visibleWhenLocked: true; outputName: root.scope; screenWidth: root.width; screenHeight: root.height; scaledScreenWidth: root.width; scaledScreenHeight: root.height; wallpaperScale: 1 } }
    Component { id: newsWidget; NewsTickerWidget { visibleWhenLocked: true; outputName: root.scope; screenWidth: root.width; screenHeight: root.height; scaledScreenWidth: root.width; scaledScreenHeight: root.height; wallpaperScale: 1 } }
}
