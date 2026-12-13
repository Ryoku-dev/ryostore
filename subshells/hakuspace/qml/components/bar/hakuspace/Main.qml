import QtQuick
import Quickshell
import "../../../hakuspace/services"
import "../../../hakuspace/components" as Components
import "../../../hakuspace/components/base" as Base
import "../../shared" as Shared

// Ryoku entry, not upstream code: HakuSpace's status chrome for one output, as
// upstream shell.qml lays it out (top bar, left bar or taskbar by the item's
// layout setting, plus the rounded screen frame). Ryoku creates one per screen.
Item {
    id: root
    required property var modelData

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
    Shared.Utilities {}
    LazyLoader {
        active: BarTransitionState.active || BarTransitionState.overlayVisible
        Components.BarTransitionOverlay { modelData: root.modelData }
    }
}
