/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import Quickshell
import "../../../ryoku"
import "../../../services"
import "../../../modules/dock"

Item {
    id: root

    required property var screen
    property bool surfaceVisible: true
    property bool stageEditing: false
    readonly property var surface: dockLoader.item

    RyokuAdapter {}

    Component.onCompleted: Runtime.dockHostedExternally = true
    Component.onDestruction: Runtime.dockHostedExternally = false

    Loader {
        id: dockLoader
        active: (root.surfaceVisible || root.stageEditing) && !!root.screen
        sourceComponent: WindoseDock {
            targetScreen: root.screen
            hostManaged: true
            hostVisible: root.surfaceVisible || root.stageEditing
            forceReveal: root.stageEditing || Runtime.dockForceReveal
        }
    }
}
