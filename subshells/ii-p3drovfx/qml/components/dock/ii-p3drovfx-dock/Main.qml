import QtQuick
import Quickshell
import "../../../ryoku"

// ii's dock as a Ryoku dock design. Upstream's Dock makes its window on the
// outputs its settings choose (dock.monitor, else the first screen), so every
// per-screen host shares that one Dock and exposes the window on its screen.
Scope {
    id: root

    required property var screen
    property bool surfaceVisible: true
    property bool stageEditing: false

    readonly property var surface: {
        const dock = claim.instance;
        if (!dock)
            return null;
        const kids = dock.children ?? [];
        for (let i = 0; i < kids.length; i++) {
            const instances = kids[i]?.instances;
            if (!instances)
                continue;
            for (let j = 0; j < instances.length; j++) {
                if (instances[j] && instances[j].screen === root.screen)
                    return instances[j];
            }
        }
        return null;
    }

    PanelClaim {
        id: claim
        name: "dock"
        path: "modules/ii/dock/Dock.qml"
        active: root.surfaceVisible || root.stageEditing
    }
}
