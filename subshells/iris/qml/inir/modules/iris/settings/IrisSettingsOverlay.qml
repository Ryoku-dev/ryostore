pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Wayland
import inir
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.iris.frame
import inir.modules.iris.components
import inir.modules.iris.field as Field
import inir.modules.iris.state
import inir.services

PanelWindow {
    id: root
    // Kept built after closing: switched to a window it stood on screen beside it, still open.
    readonly property bool hosting: (Config.options?.iris?.appearance?.settingsHost ?? "overlay") !== "window"
    visible: root.hosting && (GlobalStates.settingsOverlayOpen || body.frame.progress > 0)
    IrisOutputHold {
        id: outputHold
        wanted: GlobalStates.focusedScreen
        live: root.visible
    }
    screen: outputHold.output
    color: "transparent"
    anchors { left: true; right: true; top: true; bottom: true }
    margins {
        left: IrisFrame.band
        right: IrisFrame.band
        top: IrisFrame.band
        bottom: IrisFrame.band
    }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "quickshell:iris-settings"
    WlrLayershell.layer: GlobalStates.settingsNativeDialogOpen ? WlrLayer.Bottom : WlrLayer.Overlay
    // iris-overlay-place: IrisSettings' frame (an IrisMorphSurface with overlay: true) stands over the chassis.
    WlrLayershell.keyboardFocus: PolkitService.active || GlobalStates.filePickerOpen || IrisState.menusUp > 0 ? WlrKeyboardFocus.None : GlobalStates.settingsNativeDialogOpen ? WlrKeyboardFocus.None : WlrKeyboardFocus.Exclusive
    mask: GlobalStates.settingsOverlayOpen && body.frame.armed ? null : frameRegion
    Region { id: frameRegion; item: body.frame }
    Field.IrisBlurRegion {
        window: root
        shapes: body.frame.blurShapes
        windowWidth: root.width
        windowHeight: root.height
    }

    IrisSettings {
        id: body
        anchors.fill: parent
    }
}
