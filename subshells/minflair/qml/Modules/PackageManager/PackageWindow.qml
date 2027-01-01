import QtQuick
import "../../Core/Services"
import "../../Core/Windows"
import "Components"

// The package window for whichever minflair piece stays loaded. The subshell and the bar
// each declare this, and the first one alive hosts the window.
Item {
    id: root

    Component.onCompleted: AppState.packageHosts = AppState.packageHosts.concat([root])
    Component.onDestruction: AppState.packageHosts = AppState.packageHosts.filter(host => host !== root)

    WidgetLoader {
        id: packageManagerLoader

        widgetId: "packagemanager"
        exclusive: false
        enabled: AppState.packageHosts[0] === root

        PackageInstallSession {
            id: packageInstallSession

            windowOpen: packageManagerLoader.item ? packageManagerLoader.item.isOpen : false
            // The package window floats over the terminal and would hide its password prompt:
            // it closes while the terminal is up and comes back when the terminal closes.
            onRunningChanged: {
                if (!running)
                    AppState.openWidget("packagemanager");
                else if (packageManagerLoader.item)
                    packageManagerLoader.item.isOpen = false;
            }
        }

        sourceComponent: Component {
            PackageManager {
                installSession: packageInstallSession
            }

        }

    }

}
