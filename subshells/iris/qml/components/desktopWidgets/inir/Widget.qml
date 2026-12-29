pragma ComponentBehavior: Bound
import QtQuick
import Qt5Compat.GraphicalEffects
import shell.services as Ryoku
import inir.modules.common
import inir.modules.shared.background.widgets

// Every entry of the roster on Ryoku's stage: upstream's widget itself, drawn at the slot's origin. Ryoku's slot owns
// place, size, backing and menu, and hostValues answers the widget's own reads with them. Off the "ryoku" style the
// widget draws as upstream. A widget's other options are its stored ones, which options/Options.qml writes.
Item {
    id: adapter

    property string faceId: ""
    property string prefix: ""
    property string kind: ""
    property var screen: null
    property real hostX: 0
    property real hostY: 0
    property real scaleCfg: 1
    property string sizeCfg: ""
    property string inkColorA: ""
    property bool ryokuStyle: true
    property real radiusCfg: -1

    readonly property Item widget: host.item
    readonly property var hostValues: {
        const values = { enable: true, locked: true, placementStrategy: "free",
            x: Math.round(adapter.hostX), y: Math.round(adapter.hostY), widgetScale: Math.round(adapter.scaleCfg * 100) }
        if (adapter.sizeCfg.length > 0) values.sizeClass = adapter.sizeCfg
        if (adapter.ryokuStyle) {
            values.showBackground = false
            values.showBorder = false
        }
        if (adapter.radiusCfg >= 0 || adapter.ryokuStyle)
            values.cornerRadius = adapter.radiusCfg >= 0 ? adapter.radiusCfg
                : Ryoku.Theme.designRadius(-1, Ryoku.Theme.cornerRadius(Ryoku.Theme.cuts.mid, adapter.width, adapter.height))
        return values
    }

    implicitWidth: adapter.widget?.implicitWidth || 176
    implicitHeight: adapter.widget?.implicitHeight || 176

    // A fixed ink on a widget with no backing: the whole drawing takes it, as the slot does for its gradients.
    layer.enabled: adapter.inkColorA.length > 0
    layer.effect: ColorOverlay { color: adapter.inkColorA }

    // The widget keeps its real place on screen (it reads the wallpaper under it); this takes it back to the slot.
    Item {
        x: -(adapter.widget?.x ?? 0)
        y: -(adapter.widget?.y ?? 0)
        Loader {
            id: host
        }
    }

    readonly property string file: Config.ready && Directories.ready && adapter.screen
        ? DesktopWidgetRegistry.byKey[adapter.faceId]?.file ?? "" : ""
    onFileChanged: Qt.callLater(adapter.load)
    Component.onCompleted: Qt.callLater(adapter.load)
    function load(): void {
        if (adapter.file.length === 0) return
        host.setSource(adapter.file, { hostValues: adapter.hostValues, outputName: adapter.screen.name,
            screenWidth: adapter.screen.width, screenHeight: adapter.screen.height })
    }
    // Locked, it takes no drag, and outside edit mode no right click: the slot has both.
    Binding { target: adapter.widget; property: "hostValues"; value: adapter.hostValues; when: adapter.widget !== null }
}
