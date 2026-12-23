/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import Quickshell
import Quickshell.Wayland
import "../../theme"
import "../../services"

// Floating layer-shell popout host for Webcam / JINE / Task Manager / Calendar toggled from Taskbar
PanelWindow {
    id: host

    property var targetScreen: null
    property string widgetKind: "webcam" // "webcam" | "jine" | "taskManager" | "calendar"
    property int offsetRight: 16
    property int offsetBottom: 14

    signal closeRequested()

    screen: targetScreen || (Quickshell.screens.length > 0 ? Quickshell.screens[0] : null)
    anchors {
        right: true
        bottom: Settings.barEdge !== "top"
        top: Settings.barEdge === "top"
    }
    exclusionMode: ExclusionMode.Normal
    exclusiveZone: 0
    margins {
        right: host.offsetRight
        bottom: Settings.barEdge !== "top" ? host.offsetBottom : 0
        top: Settings.barEdge === "top" ? host.offsetBottom : 0
    }
    implicitWidth: loader.item ? loader.item.implicitWidth : 340
    implicitHeight: loader.item ? loader.item.implicitHeight : 280
    color: "transparent"

    WlrLayershell.namespace: "internet-angel-popout-" + host.widgetKind
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.keyboardFocus: host.widgetKind === "jine" ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

    Loader {
        id: loader
        anchors.fill: parent
        sourceComponent: {
            if (host.widgetKind === "jine") return jineComp;
            if (host.widgetKind === "taskManager") return tmComp;
            if (host.widgetKind === "calendar") return calComp;
            return camComp;
        }
    }

    Component {
        id: camComp
        WebcamWidget {
            closable: true
            onCloseWindowRequested: host.closeRequested()
        }
    }

    Component {
        id: jineComp
        JineWidget {
            closable: true
            onCloseWindowRequested: host.closeRequested()
        }
    }

    Component {
        id: tmComp
        TaskManagerWidget {
            closable: true
            onCloseWindowRequested: host.closeRequested()
        }
    }

    Component {
        id: calComp
        CalendarWidget {
            closable: true
            onCloseWindowRequested: host.closeRequested()
        }
    }
}
