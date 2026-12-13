pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import shell.services as Platform
import Quickshell.Wayland
import Ryoku.Ui.Singletons
import "../../.."
import "../.."
import "../../../island"
import "../../../tray"
import "../../../workspaces"
import "../../../control"
import "../../../search"
import "../../../settings"
import "../../../shared"

// The frame and the notches that belong to it. The power notch and the
// wallpaper filmstrip are separate parts (qml/components/powerMenu/ and
// qml/components/wallpaperPicker/), drawn while they are selected; the
// lumania-default preset selects them with this frame.
Scope {
  id: root

  property var modelData: null

  readonly property var screen: root.modelData
  readonly property string screenName: root.screen ? String(root.screen.name) : ""
  readonly property string fontFamily: Platform.Theme.designFont("Adwaita Sans, Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif")

  FrameScreen { id: facts; screenName: root.screenName }
  readonly property bool fullscreen: facts.fullscreen
  readonly property bool hasOpenApps: facts.hasOpenApps

  GlobalState { id: global }
  FrameConfig { id: cfg; settings: global.settings }

  property alias controlsPinned: controlCenter.isPinned
  property bool controlOpen: false
  property bool settingsOpen: false
  property bool searchOpen: false

  onFullscreenChanged: {
    if (root.fullscreen) {
      root.controlOpen = false
      root.settingsOpen = false
      root.searchOpen = false
    }
  }

  Loader {
    active: Quickshell.screens.length > 0 && root.modelData === Quickshell.screens[0]
    sourceComponent: IpcHandler {
      target: "lumania"
      function settings(): void { root.settingsOpen = !root.settingsOpen }
      function search(): void { searchGusset.toggle() }
      function controls(): void { root.controlsPinned = !root.controlOpen; root.controlOpen = !root.controlOpen }
      function controlsOpen(): void {
        controlCenter.open()
        root.controlsPinned = true
      }
      function controlsClose(): void { controlCenter.close() }
      function controlsStatus(tab: string): void {
        if (tab !== "wifi" && tab !== "bluetooth" && tab !== "dns") return
        controlCenter.open()
        root.controlsPinned = true
        controlCenter.showStatusTab(tab)
        controlCenter.statusPanel.isPinned = true
      }
      function timer(duration: string, label: string): void { TimerEngine.startTimer(duration, label) }
      function setTimer(duration: string): void { TimerEngine.startTimer(duration, "") }
      function timerPause(): void { TimerEngine.togglePause() }
      function timerCancel(): void { TimerEngine.cancel() }
      function timerAddMinute(): void { TimerEngine.addSeconds(60) }
    }
  }

  // The top edge: border line, both corners, and the island.
  PanelWindow {
    id: topWindow
    screen: root.screen

    visible: !root.fullscreen
    anchors {
      top: true
      left: true
      right: true
    }
    implicitHeight: 380
    color: "transparent"
    surfaceFormat.opaque: false
    WlrLayershell.namespace: "ryoku-lumania-top"
    WlrLayershell.layer: WlrLayer.Top
    exclusionMode: ExclusionMode.Normal
    exclusiveZone: cfg.borderThickness

    mask: Region {
      Region { item: topBarLine }
      Region { item: topLeftCorner }
      Region { item: topRightCorner }
      Region { item: island.islandMaskItem }
    }

    Rectangle {
      id: topBarLine
      anchors.top: parent.top
      anchors.left: parent.left
      anchors.right: parent.right
      height: cfg.borderThickness
      color: cfg.activeBorderColor
    }

    FrameCorner {
      id: topLeftCorner
      anchors.top: parent.top
      anchors.left: parent.left
      corner: "topLeft"
      thickness: cfg.borderThickness
      radius: cfg.topLeftRadius
      color: cfg.activeBorderColor
      style: cfg.cornerStyle
      squircleFactor: cfg.squircleFactor
    }

    FrameCorner {
      id: topRightCorner
      anchors.top: parent.top
      anchors.right: parent.right
      corner: "topRight"
      thickness: cfg.borderThickness
      radius: cfg.topRightRadius
      color: cfg.activeBorderColor
      style: cfg.cornerStyle
      squircleFactor: cfg.squircleFactor
    }

    Island {
      id: island
      anchors.fill: parent
      frameConfig: cfg
      borderThickness: cfg.borderThickness
      islandColor: cfg.activeBorderColor
      islandTextColor: cfg.activeTextColor
      islandMutedColor: cfg.mutedColor
      fontFamily: root.fontFamily
      hasOpenApps: root.hasOpenApps
      showNotifications: cfg.islandNotifications
    }
  }

  PanelWindow {
    id: trayWindow
    screen: root.screen

    visible: !root.fullscreen
    anchors {
      top: true
      left: true
      right: true
    }
    implicitHeight: Math.ceil(trayNotch.baseHeight + 8)
    color: "transparent"
    surfaceFormat.opaque: false
    WlrLayershell.namespace: "ryoku-lumania-tray"
    WlrLayershell.layer: WlrLayer.Overlay
    exclusionMode: ExclusionMode.Ignore

    mask: Region {
      Region { item: trayNotch.maskItem }
      Region { item: trayNotch.wakeItem }
    }

    TrayNotch {
      id: trayNotch
      anchors.top: parent.top
      anchors.right: parent.right
      anchors.rightMargin: cfg.borderThickness + cfg.topRightRadius
        + cfg.trayNotchRightMargin
      frameConfig: cfg
      borderThickness: cfg.borderThickness
      notchColor: cfg.activeBorderColor
      textColor: cfg.activeTextColor
      mutedColor: cfg.mutedColor
      fontFamily: root.fontFamily
      hasOpenApps: root.hasOpenApps
    }
  }

  PanelWindow {
    id: workspaceWindow
    screen: root.screen

    visible: !root.fullscreen
    anchors {
      left: true
      top: true
    }
    implicitWidth: cfg.workspaceWidth + 30
    implicitHeight: cfg.workspaceTopMargin + workspaceRail.targetHeight + 30
    color: "transparent"
    surfaceFormat.opaque: false
    WlrLayershell.namespace: "ryoku-lumania-workspaces"
    WlrLayershell.layer: WlrLayer.Overlay
    exclusionMode: ExclusionMode.Ignore

    mask: Region {
      Region { item: workspaceRail.maskItem }
    }

    WorkspaceRail {
      id: workspaceRail
      anchors.fill: parent
      frameConfig: cfg
      borderThickness: cfg.borderThickness
      notchColor: cfg.activeBorderColor
      textColor: cfg.activeTextColor
      mutedColor: cfg.mutedColor
      fontFamily: root.fontFamily
      hasOpenApps: root.hasOpenApps
      screenName: root.screenName
    }
  }

  // Bottom and side bezels.
  PanelWindow {
    id: bottomWindow
    screen: root.screen

    visible: !root.fullscreen
    anchors {
      bottom: true
      left: true
      right: true
    }
    implicitHeight: cfg.borderThickness
      + Math.max(cfg.bottomLeftRadius, cfg.bottomRightRadius)
    color: "transparent"
    surfaceFormat.opaque: false
    WlrLayershell.namespace: "ryoku-lumania-frame-bottom"
    WlrLayershell.layer: WlrLayer.Top
    exclusionMode: ExclusionMode.Normal
    exclusiveZone: cfg.borderThickness

    mask: Region {
      Region { item: bottomBarLine }
      Region { item: bottomLeftCorner }
      Region { item: bottomRightCorner }
    }

    Rectangle {
      id: bottomBarLine
      anchors.bottom: parent.bottom
      anchors.left: parent.left
      anchors.right: parent.right
      height: cfg.borderThickness
      color: cfg.activeBorderColor
    }

    FrameCorner {
      id: bottomLeftCorner
      anchors.bottom: parent.bottom
      anchors.left: parent.left
      corner: "bottomLeft"
      thickness: cfg.borderThickness
      radius: cfg.bottomLeftRadius
      color: cfg.activeBorderColor
      style: cfg.cornerStyle
      squircleFactor: cfg.squircleFactor
    }

    FrameCorner {
      id: bottomRightCorner
      anchors.bottom: parent.bottom
      anchors.right: parent.right
      corner: "bottomRight"
      thickness: cfg.borderThickness
      radius: cfg.bottomRightRadius
      color: cfg.activeBorderColor
      style: cfg.cornerStyle
      squircleFactor: cfg.squircleFactor
    }
  }

  PanelWindow {
    id: leftWindow
    screen: root.screen

    visible: !root.fullscreen
    anchors {
      left: true
      top: true
      bottom: true
    }
    implicitWidth: cfg.borderThickness
    color: cfg.activeBorderColor
    surfaceFormat.opaque: true
    WlrLayershell.namespace: "ryoku-lumania-frame-left"
    WlrLayershell.layer: WlrLayer.Top
    exclusionMode: ExclusionMode.Normal
    exclusiveZone: cfg.borderThickness
  }

  PanelWindow {
    id: rightWindow
    screen: root.screen

    visible: !root.fullscreen
    anchors {
      right: true
      top: true
      bottom: true
    }
    implicitWidth: cfg.borderThickness
    color: cfg.activeBorderColor
    surfaceFormat.opaque: true
    WlrLayershell.namespace: "ryoku-lumania-frame-right"
    WlrLayershell.layer: WlrLayer.Top
    exclusionMode: ExclusionMode.Normal
    exclusiveZone: cfg.borderThickness
  }

  PanelWindow {
    id: controlWindow
    screen: root.screen

    visible: !root.fullscreen
    anchors {
      top: true
      bottom: true
      left: true
      right: true
    }
    color: "transparent"
    surfaceFormat.opaque: false
    WlrLayershell.namespace: "ryoku-lumania-control"
    WlrLayershell.layer: WlrLayer.Overlay
    exclusionMode: ExclusionMode.Ignore

    mask: Region {
      Region { item: controlCenter.maskItem }
      Region { item: controlCenter.wakeItem }
      Region { item: controlCenter.backdropItem }
      Region { item: controlCenter.subpanelMaskItem }
    }

    ControlCenter {
      id: controlCenter
      anchors.fill: parent
      frameConfig: cfg
      borderThickness: cfg.borderThickness
      notchColor: cfg.activeBorderColor
      fontFamily: root.fontFamily
      hasOpenApps: root.hasOpenApps
      isOpen: root.controlOpen
      onOpenRequested: root.controlOpen = true
      onCloseRequested: root.controlOpen = false
    }
  }

  PanelWindow {
    id: searchWindow
    screen: root.screen

    visible: !root.fullscreen
    anchors {
      top: true
      bottom: true
      left: true
      right: true
    }
    color: "transparent"
    surfaceFormat.opaque: false
    WlrLayershell.namespace: "ryoku-lumania-search"
    WlrLayershell.layer: WlrLayer.Overlay
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.keyboardFocus: searchGusset.isOpenEffective
      ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    mask: Region {
      Region { item: searchGusset.maskItem }
      Region { item: searchGusset.wakeItem }
      Region { item: searchGusset.backdropItem }
    }

    BottomSearchNotch {
      id: searchGusset
      anchors.fill: parent
      frameConfig: cfg
      borderThickness: cfg.borderThickness
      notchColor: cfg.activeBorderColor
      fontFamily: root.fontFamily
      hasOpenApps: root.hasOpenApps
      isOpen: root.searchOpen
      onOpenRequested: root.searchOpen = true
      onCloseRequested: root.searchOpen = false
      onTimerRequested: (duration, label) => TimerEngine.startTimer(duration, label)
    }
  }

  PanelWindow {
    id: settingsWindow
    screen: root.screen

    visible: root.settingsOpen
    anchors {
      bottom: true
      left: true
    }
    implicitWidth: settingsPanel.implicitWidth + 36
    implicitHeight: settingsPanel.implicitHeight + 36
    color: "transparent"
    surfaceFormat.opaque: false
    WlrLayershell.namespace: "ryoku-lumania-settings"
    WlrLayershell.layer: WlrLayer.Overlay
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.keyboardFocus: root.settingsOpen
      ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    mask: Region {
      Region { item: settingsPanel.cardItem }
    }

    SettingsPanel {
      id: settingsPanel
      anchors.fill: parent
      anchors.margins: 18
      settings: global
      frameConfig: cfg
      fontFamily: root.fontFamily
      onCloseRequested: root.settingsOpen = false
    }
  }
}
