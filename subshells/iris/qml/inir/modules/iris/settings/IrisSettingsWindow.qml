pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import inir
import inir.services
import inir.modules.iris.style
import inir.modules.iris.field as Field

FloatingWindow {
    id: root
    // Untranslated, like Material's and Waffle's: a window rule that sizes it matches this title, and a translated one
    // opened it at half the screen, where every layout falls back to Classic's page.
    title: "Shima Settings"
    // A Binding, not `visible:`: closed from outside (Niri's close-window) the window turns its own `visible` false,
    // which would cut a plain binding and leave Settings unable to open again.
    Binding { target: root; property: "visible"; value: GlobalStates.settingsOverlayOpen }
    // Blur turns this window see-through while it is open. Quickshell keeps the alpha it was shown with (an opaque
    // window stays opaque, black where the body leaves it clear), so it is always made with alpha.
    surfaceFormat: ({ opaque: false })
    color: body.frame.material === "compositor" || body.windowField ? "transparent" : IrisStyle.surface
    implicitWidth: Math.round(1180 * IrisStyle.density)
    implicitHeight: Math.round(820 * IrisStyle.density)
    minimumSize: Qt.size(Math.round(560 * IrisStyle.density), Math.round(420 * IrisStyle.density))
    onClosed: GlobalStates.settingsOverlayOpen = false

    readonly property var settingsWindow: {
        const list = WorkspaceService.windows ?? []
        return list.find(window => window.title === root.title) ?? null
    }

    Binding {
        target: GlobalStates
        property: "settingsWindowBehind"
        value: root.visible && root.settingsWindow !== null && !root.settingsWindow.is_active
    }

    // IPC opens have no compositor activation token, so ask the neutral window-manager seam once the window appears.
    property bool focusedOnce: false
    onSettingsWindowChanged: if (root.settingsWindow && !root.focusedOnce) {
        root.focusedOnce = true
        WorkspaceService.focusWindow(root.settingsWindow.id)
    }
    onVisibleChanged: if (!root.visible) root.focusedOnce = false
    Component.onDestruction: GlobalStates.settingsWindowBehind = false

    Connections {
        target: GlobalStates
        function onSettingsRaiseRequestChanged(): void {
            // The neutral window-manager seam (WorkspaceService), as the first open does, not Niri's own IPC.
            if (!root.settingsWindow) return
            if (MinimizedWindows.isMinimized(root.settingsWindow.id)) MinimizedWindows.restore(root.settingsWindow.id)
            WorkspaceService.focusWindow(root.settingsWindow.id)
        }
    }

    Field.IrisBlurRegion {
        window: root
        shapes: body.frame.blurShapes
        windowWidth: root.width
        windowHeight: root.height
    }

    IrisSettings {
        id: body
        anchors.fill: parent
        windowed: true
    }
}
