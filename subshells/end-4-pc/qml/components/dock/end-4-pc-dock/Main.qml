import QtQuick
import "../../../ryoku"

// end-4-PC's dock. Upstream's Dock draws one window per output itself, so every
// per-screen host shares the one panel instance; it shows while any host is
// loaded and follows the upstream dock settings (position, style, pins).
Item {
    id: root
    required property var screen
    property bool surfaceVisible: true
    property bool stageEditing: false
    // Upstream owns its per-output windows, so there is no single surface to hand over.
    readonly property var surface: null

    Component.onCompleted: Panels.acquire("dock", { dock: Qt.resolvedUrl("../../../end4pc/modules/ii/dock/Dock.qml") })
    Component.onDestruction: Panels.release("dock")
}
