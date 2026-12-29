pragma ComponentBehavior: Bound

import inir.modules.common
import inir.modules.ii.sidebar
import Quickshell

Scope {
    id: root

    readonly property var targetScreens: {
        const list = Config.options?.material?.sidebar?.screenList ?? []
        const screens = Quickshell.screens
        if (!list || list.length === 0)
            return screens
        const matched = screens.filter(screen => {
            const screenName = screen?.name ?? ""
            return screenName.length > 0 && list.includes(screenName)
        })
        return matched.length > 0 ? matched : screens
    }

    Variants {
        model: root.targetScreens

        SidebarHost {
            required property var modelData
            edge: "right"
            screen: modelData
        }
    }
}
