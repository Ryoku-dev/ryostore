import QtQuick
import "../../tablet/appDrawer"

TabletAppDrawer {
    toolHostComponent: appDrawerToolHost
    showTabletSystemApps: false
    allowHomeScreenPlacement: false
    allowDragToLaunch: false

    Component {
        id: appDrawerToolHost
        SearchPanelHost {}
    }
}
