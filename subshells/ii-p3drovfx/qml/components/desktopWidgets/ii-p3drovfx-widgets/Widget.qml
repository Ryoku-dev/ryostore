pragma ComponentBehavior: Bound
import QtQuick
import shell.services as Services
import "../../.."
import "../../../ryoku"
import "../../../modules/common"
import "../../../services"
import "../../../modules/ii/background/widgets"

// The ii-p3drovfx desktopWidgets entry: one instance per roster record. Ryoku's
// WidgetSlot owns placement, lock, scale, the plate and the right-click menu;
// this resolves the record's face through the upstream WidgetsRegistry and
// creates it as `hosted`: a working widget that never places, drags, persists
// or menus itself. The face keeps its own look and reads its own options from the
// item's Config (background.widgets.<faceId>), which the shared options page
// edits.
Item {
    id: adapter

    // Ryoku's widget contract (docs/shells.md, Desktop widgets).
    property string faceId: ""
    property string kind: "canvas"
    property string prefix: ""
    property var screen: null
    property real hostX: 0
    property real hostY: 0
    property real scaleCfg: 1
    property string sizeCfg: ""
    property string inkColorA: ""
    property bool ryokuStyle: false
    property real radiusCfg: -1
    property var optionOverrides: ({})

    // A face draws its own cards and effects; the slot must not flatten it
    // into its generic layer, which would clip them to the face's box.
    readonly property bool managesOwnEffects: true

    // One of ii's text fields on this screen has the keys (WidgetTextEntry).
    // ponytail: every ii widget on the screen reports it, and the desktop
    // counts them all in and out again.
    readonly property bool editing: adapter.ready && adapter.screen !== null
        && GlobalStates.widgetTypingOwner.startsWith(adapter.screen.name + "|")

    // A click on the widget that none of its controls took.
    function tapped(x, y) {
        const face = adapter.faceItem;
        if (typeof face?.tapAt === "function")
            face.tapAt(x / adapter._scale, y / adapter._scale);
    }

    // ii's singletons (DateTime, Appearance, the registry) build each other in
    // chains near QML's limit of ten nested creations; one first touched from
    // inside this slot's creation fails for good and the clocks read nothing.
    // PanelHost.boot() builds them on an event-loop turn of its own first.
    readonly property bool ready: PanelHost.booted
    // Slot n shows the n-th widget made by others that is installed and on (ii settings, Widgets).
    readonly property int communitySlot: adapter.faceId.startsWith("community_") ? Number(adapter.faceId.slice(10)) : 0
    readonly property var community: adapter.ready && adapter.communitySlot > 0
        ? (WidgetExtensionManager.getRegistryEntries()[adapter.communitySlot - 1] ?? null) : null
    readonly property url faceUrl: adapter.community?.qmlPath
        ?? (adapter.ready && adapter.faceId.length > 0 ? WidgetsRegistry.getQmlPath(adapter.faceId) : "")
    // Compiled off the main thread: a face pulls in a deep tree of its own.
    readonly property Component faceComp: adapter.faceUrl.toString().length > 0
        ? Qt.createComponent(adapter.faceUrl, Component.Asynchronous) : null
    property Item faceItem: null

    // The face never reads the slot's scale, so the host applies it.
    readonly property real _scale: adapter.scaleCfg > 0 ? adapter.scaleCfg : 1
    implicitWidth: (adapter.faceItem ? adapter.faceItem.implicitWidth : 240) * adapter._scale
    implicitHeight: (adapter.faceItem ? adapter.faceItem.implicitHeight : 240) * adapter._scale

    Item {
        id: faceHost
        width: adapter.faceItem ? adapter.faceItem.implicitWidth : 0
        height: adapter.faceItem ? adapter.faceItem.implicitHeight : 0
        transform: Scale {
            origin.x: 0
            origin.y: 0
            xScale: adapter._scale
            yScale: adapter._scale
        }
    }

    readonly property int _screenW: adapter.screen ? adapter.screen.width : 1920
    readonly property int _screenH: adapter.screen ? adapter.screen.height : 1080

    // hosted is an initial value, so the face never runs a frame in its own
    // placement mode. Its root takes no buttons, so a press falls through to
    // WidgetSlot's grip while the face's own controls keep their clicks.
    function create() {
        const comp = adapter.faceComp;
        if (comp === null || comp.status === Component.Loading || comp.status === Component.Null)
            return;
        if (comp.status === Component.Error) {
            console.warn("ii face", adapter.faceId, "failed to load:", comp.errorString());
            return;
        }
        if (adapter.faceItem !== null)
            adapter.faceItem.destroy();
        adapter.faceItem = comp.createObject(faceHost, {
            "hosted": true,
            "draggable": false,
            "acceptedButtons": Qt.NoButton,
            "visible": true,
            "screenWidth": adapter._screenW,
            "screenHeight": adapter._screenH,
            "scaledScreenWidth": adapter._screenW,
            "scaledScreenHeight": adapter._screenH
        });
        if (adapter.faceItem !== null && adapter.community !== null) {
            // upstream's two inputs, for a widget that declares them
            if ("widgetExtensionId" in adapter.faceItem)
                adapter.faceItem.widgetExtensionId = adapter.community.extId;
            if ("widgetConfig" in adapter.faceItem)
                adapter.faceItem.widgetConfig = Qt.binding(() => WidgetExtensionManager.widgetConfigs[adapter.community?.extId] ?? ({}));
        }
        if (adapter.faceItem === null)
            console.warn("ii face", adapter.faceId, "could not be created:", comp.errorString());
        else
            adapter._countAs(adapter.faceId);
    }

    // ii's settings pages and services ask its Config which widgets are out.
    property string _countedAs: ""
    function _countAs(id) {
        if (adapter._countedAs === id)
            return;
        if (adapter._countedAs !== "")
            Config.hostFace(adapter._countedAs, -1);
        adapter._countedAs = id;
        if (id !== "")
            Config.hostFace(id, 1);
    }
    Component.onDestruction: adapter._countAs("")

    onFaceCompChanged: adapter.create()
    Component.onCompleted: {
        if (!adapter.ready)
            Qt.callLater(() => PanelHost.boot());
        // Without ii's desktop extras nothing else runs the start check that lets others' widgets load.
        if (adapter.faceId.startsWith("community_") && !ExtensionManager.startAsked)
            Qt.callLater(() => ExtensionManager.load());
        adapter.create();
    }

    Connections {
        target: adapter.faceComp
        enabled: adapter.faceComp !== null
        function onStatusChanged() { adapter.create(); }
    }

    // A locked session or blanked display shows nothing, so the face parks its
    // clocks and refresh timers until someone can see it again.
    Binding {
        target: adapter.faceItem
        property: "paused"
        value: Services.Presence.dark
        when: adapter.faceItem !== null
    }
}
