import QtQuick
import Quickshell
import Quickshell.Io
import "../Components"
import "../Services"

Item {
    id: root

    property string widgetId: ""
    property Component sourceComponent
    property bool enabled: true
    property bool exclusive: true
    property bool _isInternalActive: false
    readonly property bool isBarOverlayHandled: AppState.isBarOverlayWidget(widgetId)
    readonly property bool isIslandHandled: !DisplayProfileService.gameModeActive && SettingsService.barIslandMode && isBarOverlayHandled
    readonly property bool isConvexHandled: !DisplayProfileService.gameModeActive && SettingsService.barConvexMode && isBarOverlayHandled
    readonly property bool isGamingHandled: DisplayProfileService.gameModeActive && SettingsService.barPresent && isBarOverlayHandled
    readonly property bool shouldLoadWindow: enabled && !isIslandHandled && !isConvexHandled && !isGamingHandled
    readonly property bool _isActive: shouldLoadWindow && (exclusive ? AppState.isWidgetOpen(widgetId) : _isInternalActive)
    property bool keepLoaded: false
    property bool _fullyClosed: true
    property bool _pendingOpen: false
    property alias item: loader.item

    function unloadIfClosed() {
        if (_fullyClosed && !keepLoaded)
            loader.active = false;

    }

    // keepLoaded can depend on loader.item, so release it after the binding settles.
    onKeepLoadedChanged: {
        if (!keepLoaded && _fullyClosed)
            Qt.callLater(unloadIfClosed);

    }
    on_IsActiveChanged: {
        if (widgetId === "")
            return ;

        if (_isActive) {
            _fullyClosed = false;
            loader.active = true;
            if (loader.status === Loader.Ready && loader.item)
                loader.item.isOpen = true;

        } else {
            if (loader.item)
                loader.item.isOpen = false;

        }
    }
    Connections {
        // Loading a heavy QML window while the island collapses makes
        // the close animation stutter. Open it once the animation ends.

        function onToggleWidget(id) {
            if (root.widgetId === "" || id !== root.widgetId)
                return ;

            if (root._pendingOpen) {
                root._pendingOpen = false;
                return ;
            }
            if (root._isInternalActive) {
                root._isInternalActive = false;
                return ;
            }
            if (AppState.islandClosing) {
                root._pendingOpen = true;
                return ;
            }
            root._isInternalActive = true;
        }

        function onOpenWidget(id) {
            // Loading a heavy QML window while the island collapses makes
            // the close animation stutter. Open it once the animation ends.

            if (root.widgetId === "" || id !== root.widgetId)
                return ;

            if (root._isInternalActive)
                return ;

            if (AppState.islandClosing)
                root._pendingOpen = true;
            else
                root._isInternalActive = true;
        }

        function onIslandClosingChanged() {
            if (AppState.islandClosing || !root._pendingOpen)
                return ;

            root._pendingOpen = false;
            root._isInternalActive = true;
        }

        target: AppState
        enabled: root.enabled && !root.exclusive && root.shouldLoadWindow
    }

    Loader {
        id: loader

        anchors.fill: parent
        active: false
        sourceComponent: root.sourceComponent
        onStatusChanged: {
            if (status === Loader.Ready && root._isActive && item)
                item.isOpen = true;

        }

        Connections {
            function onFullyClosed() {
                root._fullyClosed = true;
                root.unloadIfClosed();
                if (!root.exclusive)
                    root._isInternalActive = false;

                AppState.closeWidget(root.widgetId);
            }

            target: loader.item
            ignoreUnknownSignals: true
        }

    }

}
