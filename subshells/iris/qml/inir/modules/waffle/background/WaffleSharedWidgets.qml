pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import inir
import inir.services
import inir.modules.common
import inir.modules.shared.background.widgets

Item {
    id: root
    required property var desktop
    required property string outputName
    required property bool active
    readonly property var room: {
        const area = ShellLayoutController.desktopZoneWorkArea(root.outputName, root.width, root.height)
        return { w: root.width, h: root.height, left: area.left, top: area.top, right: area.right, bottom: area.bottom }
    }
    readonly property string stackHint: ""
    function syncRoom(): void {
        if (root.active && root.outputName.length && root.width > 0 && root.height > 0)
            DesktopArrange.setRoom(root.outputName, root.room)
    }
    onRoomChanged: syncRoom()
    onActiveChanged: syncRoom()
    Component.onCompleted: syncRoom()

    function legacyKey(key: string): string {
        return ({clock: "waffle.clock", monthCalendar: "waffle.calendar", weather: "waffle.weather"})[key] ?? ""
    }
    function shown(key: string, fallback: bool): bool {
        const prior = root.legacyKey(key)
        return root.active && (!prior || !DesktopWidgetLayout.enabled(root.outputName, prior))
            && DesktopWidgetLayout.enabled(root.outputName, key, fallback)
    }
    function setShown(key: string, show: bool): void {
        const prior = root.legacyKey(key)
        if (prior && DesktopWidgetLayout.enabled(root.outputName, prior))
            DesktopWidgetLayout.setEnabled(root.outputName, prior, false)
        if (show && !DesktopWidgetLayout.enabled(root.outputName, key, DesktopWidgetRegistry.defaultOn(key))) {
            const size = DesktopWidgetRegistry.footprint(DesktopWidgetRegistry.sizesOf(key)[0] ?? "small")
            const place = DesktopArrange.plan(root.outputName, root.outputName + "::" + key,
                root.room.left + 20, root.room.top + 20, size.width, size.height, "")
            DesktopWidgetLayout.setValues(root.outputName, key, { x: place.x, y: place.y, placementStrategy: "free", enable: true })
        } else {
            DesktopWidgetLayout.setEnabledOn(root.outputName, key, show)
        }
    }

    Repeater {
        model: root.active ? DesktopWidgetRegistry.entriesFor("waffle") : []
        DesktopWidgetSlot {
            required property var modelData
            required property int index
            desktop: root.desktop
            file: modelData.file
            order: index
            shown: root.shown(modelData.key, modelData.defaultOn ?? false)
        }
    }
    Repeater {
        model: {
            void Config.revision
            return root.active ? Object.keys(Config.getNestedValue("background.widgets.mascotInstances", {}) ?? {}).sort() : []
        }
        DesktopWidgetSlot {
            required property string modelData
            required property int index
            readonly property string key: "mascotInstances." + modelData
            desktop: root.desktop
            file: DesktopWidgetRegistry.entry("mascot")?.file ?? ""
            order: 100 + index
            props: ({ configEntryName: key })
            shown: root.shown(key, false)
        }
    }
    Repeater {
        model: ScriptModel { objectProp: "qmlPath"; values: root.active && CustomWidgets.ready ? CustomWidgets.widgets : [] }
        DesktopWidgetSlot {
            required property var modelData
            required property int index
            readonly property string key: "custom." + modelData.id
            desktop: root.desktop
            file: modelData.qmlPath
            order: 200 + index
            props: ({ configEntryName: key })
            shown: root.shown(key, false)
        }
    }
}
