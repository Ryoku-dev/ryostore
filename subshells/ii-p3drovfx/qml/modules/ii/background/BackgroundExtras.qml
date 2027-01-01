pragma ComponentBehavior: Bound

import "../../.."
import QtQuick
import Quickshell
import "widgets"
import "compositor"

Scope {
    id: backgroundScope

    /// Passed to every screen's widget surface; see BackgroundWidgetsWindow.canvasOverlay.
    property Component widgetCanvasOverlay: null

    WidgetStateManager {
        id: widgetState
    }

    readonly property alias widgetStateManager: widgetState

    Variants {
        id: widgetsVariant
        model: Quickshell.screens

        BackgroundWidgetsWindow {
            widgetStateManager: widgetState
            canvasOverlay: backgroundScope.widgetCanvasOverlay
        }
    }

    Variants {
        id: blurOverlayVariant
        model: Quickshell.screens

        BlurOverlayWindow {}
    }
}
