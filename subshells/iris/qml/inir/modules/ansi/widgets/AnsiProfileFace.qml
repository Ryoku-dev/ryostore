pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import inir
import inir.services
import inir.modules.common
import inir.modules.ansi.style

// Who is here: their picture in cells, the machine they sit at, and the keys to lock it, set it up or leave.
AnsiFace {
    id: root
    readonly property string name: SystemInfo.displayName || SystemInfo.username || ""
    readonly property bool pictured: root.widget.showAvatar ?? true
    readonly property bool wide: root.cols >= 30
    readonly property int pictureRows: !root.pictured ? 0 : root.large ? 9 : root.wide ? root.rows : Math.max(3, root.rows - 3)
    property int at: 0
    title: DateTime.greeting
    readonly property bool sky: (root.widget.showWeather ?? true) && Weather.enabled && !String(Weather.data?.temp ?? "--").startsWith("--")
    readonly property var facts: [
        ["os", SystemInfo.distroName], ["up", String(DateTime.uptimeDisplay ?? "")],
        ["sh", String(Quickshell.env("SHELL") ?? "").split("/").pop()], ["wm", String(SystemInfo.desktopEnvironment || SystemInfo.windowingSystem)],
        ["sky", root.large && root.sky ? Weather.withRain(Weather.data?.temp, true) : ""]
    ].filter(fact => String(fact[1] ?? "").length > 0)

    Timer { id: next; interval: 0; onTriggered: root.at++ }
    TPicture {
        id: picture
        visible: root.pictured && picture.ready
        x: root.wide ? 0 : Math.round((root.cols - Tui.cols(width)) / 2) * Tui.cw
        height: root.pictureRows * Tui.ch
        width: Math.round(height / Tui.cw) * Tui.cw
        source: Directories.avatarSourceAt(root.at)
        grain: 0.5
        onFailedChanged: if (picture.failed && root.at + 1 < Directories.userAvatarPaths.length) next.restart()
    }
    TBig {
        visible: root.pictured && !picture.ready
        x: picture.x + Math.round((picture.width - width) / 2)
        y: Math.round((picture.height - height) / 2)
        text: root.name.charAt(0)
        size: fit(picture.width, picture.height)
    }
    Column {
        x: root.wide && root.pictured ? picture.width + Tui.cw * 2 : 0
        y: root.wide ? 0 : picture.height
        width: root.cols * Tui.cw - x
        TText { width: parent.width; say: root.name; font.bold: true; color: Tui.accent; horizontalAlignment: root.wide ? Text.AlignLeft : Text.AlignHCenter }
        TText {
            width: parent.width
            visible: root.widget.showHostname ?? true
            say: SystemInfo.username + "@" + SystemInfo.hostname
            color: Tui.soft
            horizontalAlignment: root.wide ? Text.AlignLeft : Text.AlignHCenter
        }
        Item { width: 1; height: Tui.ch; visible: root.large }
        Repeater {
            model: root.wide ? root.facts.slice(0, root.large ? 5 : Math.max(0, root.rows - 4)) : []
            Item {
                id: fact
                required property var modelData
                width: parent.width
                height: Tui.ch
                TText { label: true; say: fact.modelData[0]; color: Tui.accent }
                TText { x: Tui.cw * 4; width: parent.width - x; say: String(fact.modelData[1]) }
            }
        }
    }
    Row {
        id: keys
        readonly property int from: root.wide && root.pictured && !root.large ? Tui.cols(picture.width) + 2 : 0
        // As many as fit whole, the first ones first.
        readonly property var fits: {
            let room = root.cols - keys.from
            return [
                { name: Translation.tr("Lock"), run: () => root.widget.lockScreen() },
                { name: Translation.tr("Session"), run: () => GlobalStates.sessionOpen = true },
                { name: Translation.tr("Settings"), run: () => GlobalStates.openSettings() }
            ].filter(entry => (room -= entry.name.length + 4) >= 0)
        }
        x: (root.wide ? keys.from : Math.max(0, Math.floor((root.cols - keys.fits.reduce((sum, entry) => sum + entry.name.length + 4, 0)) / 2))) * Tui.cw
        y: (root.rows - 1) * Tui.ch
        Repeater {
            model: keys.fits
            TButton {
                required property var modelData
                focusable: false
                label: modelData.name
                onClicked: modelData.run()
            }
        }
    }
}
