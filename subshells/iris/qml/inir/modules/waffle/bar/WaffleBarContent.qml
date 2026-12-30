pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Qt5Compat.GraphicalEffects as GE
import Quickshell
import inir
import inir.services
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.common.functions
import inir.modules.waffle.looks
import inir.modules.waffle.bar.tasks
import inir.modules.waffle.bar.tray

Rectangle {
    id: root

    property bool nativeBlurAllowed: true
    readonly property var panelScreen: root.QsWindow?.window?.screen ?? null
    readonly property real panelScale: Looks.barScale(panelScreen)
    readonly property bool glassActive: Looks.glassActive
    readonly property string nativeBlurTopology: Appearance.blurTopology.rectangle
    readonly property bool nativeBlurActive: nativeBlurAllowed && glassActive
        && Lattice.barBackdrop === "compositor"
    readonly property bool barAtBottom: Config.options?.waffles?.bar?.bottom ?? false
    readonly property bool floating: Looks.barFloating
    // floating, the end groups keep off the rounded corners
    readonly property real endPad: root.floating ? Looks.dp(6) : 0
    readonly property real _screenW: panelScreen?.width ?? Quickshell.screens[0]?.width ?? 1920
    readonly property real _screenH: panelScreen?.height ?? Quickshell.screens[0]?.height ?? 1080
    color: root.glassActive ? "transparent" : Lattice.taskbar
    clip: true
    radius: root.floating ? Looks.radius.large : 0
    implicitHeight: Looks.scaledBar(48, panelScreen)

    // Animate the material, not a frozen copy of live tasks and status text.
    Behavior on color {
        enabled: Appearance.colourFades && Looks.transition.enabled
        ColorAnimation { duration: Appearance.animation.elementMoveFast.duration }
    }

    // Right-click context menu anchor (invisible, positioned at click)
    Item {
        id: contextMenuAnchor
        width: 1
        height: 1
    }

    // Right-click context menu
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.RightButton
        z: -1  // Below other elements so they can handle their own right-clicks
        onClicked: (mouse) => {
            contextMenuAnchor.x = mouse.x
            contextMenuAnchor.y = 0
            taskbarContextMenu.active = true
        }
    }
    // The pointer still on the bar keeps its menu open (it closed 500 ms after the right click).
    HoverHandler {
        id: barHover
    }

    BarMenu {
        id: taskbarContextMenu
        anchorItem: contextMenuAnchor
        anchorHovered: barHover.hovered
        closeOnHoverLostDelay: 500  // Slower close to give time to click

        model: [
            {
                iconName: "pulse",
                text: Translation.tr("Task Manager"),
                action: () => {
                    Session.launchTaskManager()
                }
            },
            { type: "separator" },
            {
                iconName: "settings",
                text: Translation.tr("Taskbar settings"),
                action: () => {
                    GlobalStates.toggleSettings()
                }
            }
        ]
    }

    // Glass background for aurora/angel styles
    GlassBackground {
        liquid: Lattice.liquid
        forceNeutralMaterial: !Lattice.inheritedGlass
        anchors.fill: parent
        visible: root.glassActive && !Looks.gameModeMinimal
        compositorBacked: root.nativeBlurActive
        blurArea: "bar"
        forceBackdrop: !root.nativeBlurActive && Lattice.barBackdrop !== "off"
        wallpaperBackdropEnabled: Lattice.barBackdrop !== "off"
        radius: root.radius
        fallbackColor: Lattice.taskbar
        overlayColor: Lattice.taskbar
        screenX: Looks.barGap
        screenY: root.barAtBottom ? (root._screenH - root.height - Looks.barGap) : Looks.barGap
        screenWidth: root._screenW
        screenHeight: root._screenH
        auroraTransparency: Lattice.inheritedGlass ? Appearance.aurora.overlayTransparentize : Lattice.veilStrength
    }

    Rectangle {
        id: border
        visible: !root.floating
        anchors {
            left: parent.left
            right: parent.right
            top: root.barAtBottom ? parent.top : undefined
            bottom: root.barAtBottom ? undefined : parent.bottom
        }
        color: root.glassActive
            ? (Looks.angelEverywhere ? Appearance.angel.colPanelBorder : Appearance.aurora.colTooltipBorder)
            : Lattice.strokeSurface
        implicitHeight: 1
    }

    BarGroupRow {
        id: bloatRow
        anchors.left: parent.left
        anchors.leftMargin: root.endPad
        opacity: (Config.options?.waffles?.bar?.leftAlignApps ?? false) ? 0 : 1
        visible: opacity > 0
        Behavior on opacity {
            animation: NumberAnimation { duration: Looks.transition.enabled ? Looks.transition.duration.normal : 0; easing.type: Easing.BezierSpline; easing.bezierCurve: Looks.transition.easing.bezierCurve.standard }
        }

        WeatherButton {}
    }

    BarGroupRow {
        id: appsRow
        spacing: Lattice.space2
        readonly property bool leftAligned: Lattice.bar.leftAlignApps ?? false
        readonly property real leftEdge: leftAligned ? root.endPad : bloatRow.x + bloatRow.width + Lattice.space3
        readonly property real rightEdge: systemRow.x - Lattice.space3
        x: leftAligned ? leftEdge : Math.max(leftEdge, Math.min(Math.round((root.width - width) / 2), rightEdge - width))
        Behavior on x {
            NumberAnimation { duration: Lattice.brisk; easing.type: Easing.BezierSpline; easing.bezierCurve: Lattice.glide }
        }

        width: Math.min(implicitWidth, Math.max(0, rightEdge - leftEdge))

        StartButton {}
        SearchButton {}
        TaskViewButton { outputName: root.panelScreen?.name ?? "" }
        Tasks { Layout.fillWidth: true; Layout.minimumWidth: 0 }
    }

    BarGroupRow {
        id: systemRow
        anchors.right: parent.right
        anchors.rightMargin: root.endPad
        FadeLoader {
            Layout.fillHeight: true
            shown: Config.options?.waffles?.bar?.leftAlignApps ?? false
            sourceComponent: WeatherButton {}
        }
        Tray {}
        TimerButton {}
        UpdatesButton {}
        ShellUpdateButton {}
        SystemButton {}
        TimeButton {}
        DesktopPeekButton {}
    }

    Rectangle {
        visible: root.floating
        z: 10
        anchors.fill: parent
        radius: root.radius
        color: "transparent"
        border.width: 1
        border.color: Lattice.strokeSurface
    }

    component BarGroupRow: RowLayout {
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        spacing: 0
    }
}
