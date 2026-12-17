/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import "../../theme"
import "../../primitives"
import "../../services"

Item {
    id: root
    implicitWidth: 210
    implicitHeight: 224

    CrtTv {
        anchors.centerIn: parent
        width: 196
        height: 204
        screenSource: MediaService.hasPlayer && String(MediaService.artUrl).length > 0
            ? MediaService.artUrl
            : (Settings.userAvatar.length > 0 ? ("file://" + Settings.userAvatar) : "")
        channelBadge: ""
        fallbackText: Settings.userName.length > 0 ? Settings.userName.charAt(0).toUpperCase() : "V"
        sway: root.visible
        tubeFlashOnMount: true
        onClicked: triggerStatic()
    }
}
