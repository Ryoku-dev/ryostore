/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import Quickshell
import "../../../ryoku"
import "../../../modules/recording"

Item {
    id: root
    property var screen: null

    RyokuAdapter {}

    Loader {
        active: !!root.screen && Quickshell.screens.length > 0
            && root.screen.name === Quickshell.screens[0].name
        sourceComponent: RecordingBadge {}
    }
}
