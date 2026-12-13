import QtQuick
import Quickshell
import ".."
import "../services/aiCore"

// The desktop/bar owns this route, but the AI singleton is created only when asked.
Scope {
    id: root
    function instance() { return Ai; }
    Component.onCompleted: GlobalStates.aiBridge = root
    Component.onDestruction: {
        if (GlobalStates.aiBridge === root)
            GlobalStates.aiBridge = null;
    }
}
