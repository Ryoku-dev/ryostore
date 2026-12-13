import QtQuick
import Quickshell
import "../../../modules/common"
import "../../../modules/ii/overview"
import "../../../modules/tablet/appDrawer"
import "../../../modules/tablet/homeScreen"

// The tablet app drawer as upstream's families mount it, shared under one panel
// name so a family and a part never build two drawers on the same appDrawerOpen
// flag. TabletFamily mounts it whole (tablet system apps, home-screen placement,
// drag to launch, long press puts the app on the home screen); the ii family
// borrows it with those tablet-only actions off. Both inject ii's search panels
// as the drawer's tools.
TabletAppDrawer {
    id: drawer

    readonly property bool tabletActions: PanelFamily.isTablet

    toolHostComponent: toolHost
    showTabletSystemApps: drawer.tabletActions
    allowHomeScreenPlacement: drawer.tabletActions
    allowDragToLaunch: drawer.tabletActions

    // Long-pressing an app in the drawer puts it on the home screen the drawer was
    // opened for (upstream TabletFamily's onAppHeld).
    onAppHeld: appId => {
        if (!drawer.tabletActions)
            return;
        const workspace = TabletHomeIcons.addTargetWorkspace;
        const slot = TabletHomeIcons.nextFreeSlot(workspace, 8);
        TabletHomeIcons.add(workspace, appId, slot.x, slot.y);
    }

    Component {
        id: toolHost
        SearchPanelHost {}
    }
}
