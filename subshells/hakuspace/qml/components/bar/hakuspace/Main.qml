import QtQuick
import Quickshell
import shell.services as Ryoku
import "../../../hakuspace/services"
import "../../../hakuspace/components" as Components
import "../../../hakuspace/components/agent" as Agent
import "../../../hakuspace/components/imageeditor" as ImageEditing
import "../../../hakuspace/components/base" as Base
import "../../shared" as Shared

// Ryoku entry, not upstream code: HakuSpace's status chrome for one output, as
// upstream shell.qml lays it out (top bar, left bar or taskbar by the item's
// layout setting, plus the rounded screen frame). Ryoku creates one per screen.
Item {
    id: root
    required property var modelData
    readonly property bool editing: UiState.activePanel === "imageEditor" && UiState.imageEditorScreenName === modelData.name

    Component.onCompleted: BarTransitionState.hostActive = true
    Component.onDestruction: BarTransitionState.hostActive = false

    LazyLoader {
        active: BarTransitionState.topWindowMapped
        Components.TopBar { modelData: root.modelData }
    }
    LazyLoader {
        active: BarTransitionState.keepLeftBarMounted || BarTransitionState.leftWindowMapped
        Components.LeftBar { modelData: root.modelData }
    }
    LazyLoader {
        active: BarTransitionState.bottomWindowMapped
        Components.Taskbar { modelData: root.modelData }
    }
    Components.RoundedScreen { modelData: root.modelData }
    // The logo's navigation panel (dashboard and tool rail) belongs to the bar.
    Base.LifecycleLoader {
        requested: UiState.activePanel === "navigation" && UiState.navigationScreenName === root.modelData.name
        Components.NavigationPanel { modelData: root.modelData }
    }
    // HakuSpace's settings window (Super+. and the bar's own buttons).
    Base.LifecycleLoader {
        requested: UiState.settingsOpen && UiState.settingsScreenName === root.modelData.name
        Components.SettingsPanel { modelData: root.modelData }
    }
    // Tensey Agent: the bottom-edge trigger and its panel. Nothing runs until the person starts it there.
    Agent.AgentTrigger { modelData: root.modelData }
    Base.LifecycleLoader {
        requested: UiState.agentOpen && UiState.agentScreenName === root.modelData.name
        Components.AgentPanel { modelData: root.modelData }
    }
    // The image editor, for a wallpaper, the avatar or any other picture.
    Base.LifecycleLoader {
        requested: root.editing && ImageEditor.mode !== "avatar" && ImageEditor.mode !== "wallpaper"
        ImageEditing.ImageEditorOverlay { modelData: root.modelData }
    }
    Base.LifecycleLoader {
        requested: root.editing && ImageEditor.mode === "avatar"
        ImageEditing.AvatarEditorOverlay { modelData: root.modelData }
    }
    Base.LifecycleLoader {
        requested: root.editing && ImageEditor.mode === "wallpaper"
        ImageEditing.WallpaperEditorOverlay { modelData: root.modelData }
    }
    // The audio wave along a screen edge, upstream's Cava underbar.
    Base.LifecycleLoader {
        requested: CavaService.enabled
        Components.CavaUnderbarWindow { modelData: root.modelData }
    }
    // The maker's wallpaper change, on an older Ryoku without the hand-off nothing.
    LazyLoader {
        active: root.modelData === Quickshell.screens[0] && Ryoku.Shells.wallpaperOverlay !== undefined
        WallpaperTransitions {}
    }
    Shared.Utilities {}
    LazyLoader {
        active: BarTransitionState.active || BarTransitionState.overlayVisible
        Components.BarTransitionOverlay { modelData: root.modelData }
    }
}
