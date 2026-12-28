pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import inir
import inir.modules.common
import inir.services

Singleton {
    id: root

    readonly property bool worn: Plugins.active === "waffle"
    readonly property bool stacks: Config.options?.waffles?.behavior?.allowMultiplePanels ?? false
    readonly property var names: ["quick", "notices", "board", "clip", "tasks", "switcher"]
    readonly property var lone: ["switcher"]

    property var up: []
    property string output: ""

    readonly property bool start: GlobalStates.searchOpen
    readonly property bool quick: root.up.includes("quick")
    readonly property bool notices: root.up.includes("notices")
    readonly property bool board: root.up.includes("board")
    readonly property bool clip: root.up.includes("clip")
    readonly property bool tasks: root.up.includes("tasks")
    readonly property bool switcher: root.up.includes("switcher")
    readonly property bool any: root.start || root.up.some(name => !root.lone.includes(name))

    function here(screen: var): bool {
        const name = screen?.name ?? ""
        const asked = root.output.length > 0 ? root.output : (GlobalStates.focusedScreen?.name ?? Quickshell.screens[0]?.name ?? "")
        return name === asked
    }

    function isUp(name: string): bool {
        return name === "start" ? GlobalStates.searchOpen : root.up.includes(name)
    }

    function open(name: string, output = ""): void {
        root.output = String(output ?? "")
        const alone = !root.stacks && !root.lone.includes(name)
        if (name === "start") {
            if (alone) root.up = root.up.filter(other => root.lone.includes(other))
            GlobalStates.searchOpen = true
            return
        }
        if (!root.names.includes(name)) return
        if (alone) {
            GlobalStates.searchOpen = false
            root.up = root.up.filter(other => root.lone.includes(other)).concat([name])
        } else if (!root.up.includes(name)) {
            root.up = root.up.concat([name])
        }
        if (name === "notices") {
            Notifications.timeoutAll()
            Notifications.markAllRead()
        }
    }

    function close(name: string): void {
        if (name === "start") {
            GlobalStates.searchOpen = false
            return
        }
        if (root.up.includes(name)) root.up = root.up.filter(other => other !== name)
    }

    function toggle(name: string, output = ""): void {
        const elsewhere = String(output ?? "").length > 0 && root.output.length > 0 && output !== root.output
        if (root.isUp(name) && !elsewhere) root.close(name)
        else root.open(name, output)
    }

    function closeAll(): void {
        root.up = []
        if (root.worn) GlobalStates.searchOpen = false
    }

    Connections {
        target: GlobalStates
        enabled: root.worn
        function onSearchOpenChanged(): void {
            if (GlobalStates.searchOpen && !root.stacks)
                root.up = root.up.filter(other => root.lone.includes(other))
        }
    }

    Binding {
        target: GlobalStates
        property: "familyPanelsOpen"
        when: root.worn
        value: (root.quick ? 1 : 0) | (root.notices ? 2 : 0) | (root.board ? 4 : 0) | (root.clip ? 8 : 0)
            | (root.tasks ? 16 : 0) | (root.switcher ? 32 : 0)
    }
    Binding {
        target: GlobalStates
        property: "familyQuickSettingsOpen"
        when: root.worn
        value: root.quick
    }
    Binding {
        target: GlobalStates
        property: "familyNotificationsOpen"
        when: root.worn
        value: root.notices
    }
}
