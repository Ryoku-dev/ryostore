import QtQuick
import Ryoku.Ui.Singletons
import shell.services as Ryoku
import "../../../kit"

// Six switches as cells of a printed table, the levels under them, the power profile at the foot.
Flickable {
    id: root
    required property var page
    signal detailAsked(string kind)
    property string list: ""                  // "out" or "in" while the devices are listed
    contentHeight: all.height + Look.px(8); boundsBehavior: Flickable.StopAtBounds; interactive: contentHeight > height; clip: true
    readonly property var linked: Ryoku.BluetoothPower.devices.find(v => v?.connected) ?? null
    readonly property var slots: [
        { id: "wifi", name: I18n.tr("Wi-Fi"), icon: "wifi", off: "wifi_off", on: Ryoku.Toggles.wifiOn, note: Ryoku.Toggles.wifiOn ? Ryoku.Network.activeSsid || I18n.tr("Not joined") : I18n.tr("Off"), more: true, go: () => Ryoku.Toggles.toggleWifi() },
        { id: "bt", name: I18n.tr("Bluetooth"), icon: "bluetooth", off: "bluetooth_disabled", on: Ryoku.Toggles.btOn, note: !Ryoku.Toggles.btOn ? I18n.tr("Off") : root.linked ? Ryoku.BtLink.label(root.linked) : I18n.tr("Nothing linked"), more: true, go: () => Ryoku.Toggles.toggleBt() },
        { id: "dnd", name: I18n.tr("Quiet"), icon: "do_not_disturb_on", off: "notifications", on: Ryoku.Toggles.dnd, note: Ryoku.Toggles.dnd ? I18n.tr("Notes wait in the inbox") : I18n.tr("Notes come in"), go: () => Ryoku.Toggles.toggleDnd() },
        { id: "night", name: I18n.tr("Night light"), icon: "bedtime", off: "light_mode", on: Ryoku.Toggles.nightOn, note: Ryoku.Toggles.nightOn ? I18n.tr("Warm") : I18n.tr("Neutral"), go: () => Ryoku.Toggles.toggleNight() },
        { id: "awake", name: I18n.tr("Stay awake"), icon: "visibility", off: "visibility_off", on: Ryoku.Toggles.keepAwake, note: Ryoku.Toggles.keepAwake ? I18n.tr("Never sleeps") : I18n.tr("Sleeps when idle"), go: () => Ryoku.Toggles.toggleCaffeine() },
        { id: "game", name: I18n.tr("Game mode"), icon: "sports_esports", off: "sports_esports", on: Ryoku.Toggles.gameMode, note: Ryoku.Toggles.gameMode ? I18n.tr("Effects off") : I18n.tr("Effects on"), go: () => Ryoku.Toggles.toggleGame() }]

    readonly property real rest: height - all.height
    Etching { visible: root.rest > Look.px(170); opacity: root.page.step(6); y: all.height + Look.px(20); width: root.width; height: root.rest - Look.px(20); source: Look.art("clytie"); how: "lines"; cy: 0.1 }
    Column {
        id: all
        width: root.width; spacing: Look.px(22)
        Grid {
            width: parent.width; columns: 2
            Repeater {
                model: root.slots.length
                Item {
                    id: cell
                    required property int index
                    readonly property var s: root.slots[index]
                    readonly property color ink: s.on ? Look.ground : Look.paper
                    width: all.width / 2; height: Look.px(94); opacity: root.page.step(1 + index * 0.4)
                    activeFocusOnTab: true
                    Accessible.role: Accessible.CheckBox; Accessible.name: s.name + ", " + s.note; Accessible.checked: !!s.on; Accessible.onToggleAction: s.go()
                    Keys.onReturnPressed: e => e.modifiers & Qt.ShiftModifier && s.more ? root.detailAsked(s.id) : press.fire()
                    Keys.onSpacePressed: press.fire()
                    Keys.onMenuPressed: if (s.more) root.detailAsked(s.id)
                    Rectangle { anchors.fill: parent; anchors.rightMargin: -1; anchors.bottomMargin: -1; color: "transparent"; border.width: 1; border.color: Look.line }
                    // switched on, the paper is pulled over the cell
                    Rectangle { clip: true; height: parent.height; width: parent.width * run; color: Look.paper; property real run: cell.s.on ? 1 : 0; Behavior on run { NumberAnimation { duration: Look.swift; easing.type: Easing.BezierSpline; easing.bezierCurve: Look.enter } } }
                    Rectangle { anchors.fill: parent; visible: press.containsMouse && !cell.s.on; color: Look.alpha(Look.paper, 0.07) }
                    Icon { x: Look.px(12); y: Look.px(12); name: cell.s.on ? cell.s.icon : cell.s.off; size: 25; color: cell.ink }
                    Say { x: Look.px(12); anchors.bottom: note.top; width: parent.width - 2 * x; voice: "narrow"; size: 21; color: cell.ink; text: cell.s.name }
                    Say { id: note; x: Look.px(12); anchors { bottom: parent.bottom; bottomMargin: Look.px(8) } width: parent.width - 2 * x; size: 11.5; color: cell.s.on ? Look.ground : Look.ash; text: cell.s.note }
                    Rectangle { visible: cell.activeFocus; anchors.fill: parent; anchors.margins: Look.px(3); color: "transparent"; border.width: 2; border.color: cell.ink }
                    Press { id: press; anchors.fill: parent; acceptedButtons: Qt.LeftButton | Qt.RightButton; onActed: m => m && m.button === Qt.RightButton && cell.s.more ? root.detailAsked(cell.s.id) : cell.s.go() }
                    Item {
                        visible: !!cell.s.more; anchors { right: parent.right; top: parent.top } width: Look.px(44); height: Look.px(40)
                        Accessible.role: Accessible.Button; Accessible.name: I18n.tr("%1 details").arg(cell.s.name); Accessible.onPressAction: root.detailAsked(cell.s.id)
                        Scrawl { kind: "arrow"; anchors.centerIn: parent; width: Look.px(24); height: Look.px(14); ink: cell.ink; thick: Look.px(2); hot: mp.containsMouse; seed: cell.index + 2 }
                        Press { id: mp; anchors.fill: parent; onActed: root.detailAsked(cell.s.id) }
                    }
                }
            }
        }
        // ---- levels
        component Level: Column {
            id: lv
            property string kind: ""
            property string name: ""
            property real value: 0
            property bool mute: false
            property bool canMute: false
            property var devices: []
            property var node: null
            property real step: 0.01
            signal moved(real v)
            signal done(real v)
            signal muted()
            width: all.width; spacing: Look.px(5); opacity: root.page.step(4)
            Item {
                width: parent.width; height: Look.px(22)
                Say { id: nm; anchors.verticalCenter: parent.verticalCenter; voice: "narrow"; size: 18; text: lv.name; color: lv.mute ? Look.dim : Look.paper; Scrawl { kind: "strike"; on: lv.mute; anchors.fill: parent; anchors.margins: -Look.px(3); ink: Look.red; thick: Look.px(3) } MouseArea { anchors.fill: parent; enabled: lv.canMute; cursorShape: Qt.PointingHandCursor; onClicked: lv.muted() } }
                Say { visible: lv.node !== null; anchors { left: nm.right; leftMargin: Look.px(12); right: num.left; rightMargin: Look.px(10); verticalCenter: parent.verticalCenter } size: 11.5; color: dm.containsMouse ? Look.paper : Look.dim; text: lv.node ? Ryoku.Audio.nodeLabel(lv.node) : ""; MouseArea { id: dm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.list = root.list === lv.kind ? "" : lv.kind } }
                Say { id: num; anchors { right: parent.right; verticalCenter: parent.verticalCenter } voice: "gothic"; size: 24; text: Math.round(lv.value * 100); color: lv.mute ? Look.dim : Look.paper }
            }
            Rake { width: parent.width; label: lv.name; value: lv.value; step: lv.step; ink: lv.mute ? Look.dim : Look.paper; onMoved: v => lv.moved(v); onDone: v => lv.done(v); Keys.onSpacePressed: if (lv.canMute) lv.muted() }
            Repeater {
                model: root.list !== "" && root.list === lv.kind ? lv.devices.filter(Ryoku.Audio.alive) : []
                Line { required property var modelData; width: lv.width; text: Ryoku.Audio.nodeLabel(modelData); current: modelData === lv.node; onClicked: { lv.kind === "in" ? Ryoku.Audio.setInput(modelData) : Ryoku.Audio.setOutput(modelData); root.list = "" } }
            }
        }
        Column {
            width: parent.width; spacing: Look.px(16)
            Level { kind: "out"; name: I18n.tr("Volume"); visible: !!node?.audio; node: Ryoku.Audio.sink; devices: Ryoku.Audio.outputs; value: node?.audio?.volume ?? 0; mute: node?.audio?.muted ?? false; canMute: true; onMoved: v => Ryoku.Audio.setNodeVolume(node, v); onMuted: node.audio.muted = !node.audio.muted }
            Level { kind: "in"; name: I18n.tr("Microphone"); visible: !!node?.audio; node: Ryoku.Audio.source; devices: Ryoku.Audio.inputs; value: node?.audio?.volume ?? 0; mute: node?.audio?.muted ?? false; canMute: true; onMoved: v => Ryoku.Audio.setNodeVolume(node, v); onMuted: node.audio.muted = !node.audio.muted }
            Level { name: I18n.tr("Brightness"); visible: Ryoku.Devices.backlightAvailable; value: Math.max(0, Ryoku.Devices.backlightPct) / 100; onMoved: v => Ryoku.Devices.setBacklight(v * 100) }
            Repeater {
                model: Ryoku.Devices.ddcMonitors
                Level { required property var modelData; readonly property var lvl: Ryoku.Devices.ddcLevels[String(modelData.bus)]; visible: lvl !== undefined; name: modelData.label; value: (lvl ?? 0) / 100; step: 0.05; onDone: v => Ryoku.Devices.setBrightness(modelData.bus, v * 100); Component.onCompleted: Ryoku.Devices.readBrightness(modelData.bus) }
            }
        }
        Item {
            id: song
            readonly property var pl: Ryoku.Media.player
            visible: Ryoku.Media.present
            width: parent.width; height: Look.px(84); opacity: root.page.step(5)
            Etching { id: cover; width: height; height: parent.height; source: song.pl?.trackArtUrl || Look.art("hand"); how: Prefs.prints === "grain" ? "grain" : "dots"; colour: Prefs.prints === "colour" ? 1 : 0; wide: 256 }
            Say { x: Look.px(98); width: parent.width - x; voice: "narrow"; size: 21; text: song.pl?.trackTitle ?? "" }
            Say { x: Look.px(98); y: Look.px(25); width: parent.width - x; size: 12; color: Look.ash; text: song.pl?.trackArtist ?? "" }
            Row {
                x: Look.px(98); anchors.bottom: parent.bottom; spacing: Look.px(6)
                Key { icon: "skip_previous"; bare: true; Accessible.name: I18n.tr("Previous"); enabled_: song.pl?.canGoPrevious ?? false; onClicked: song.pl.previous() }
                Key { icon: Ryoku.Media.playing ? "pause" : "play_arrow"; on: Ryoku.Media.playing; Accessible.name: I18n.tr("Play or pause"); onClicked: Ryoku.Media.toggle() }
                Key { icon: "skip_next"; bare: true; Accessible.name: I18n.tr("Next"); enabled_: song.pl?.canGoNext ?? false; onClicked: song.pl.next() }
            }
            Wave { anchors { right: parent.right; bottom: parent.bottom } width: parent.width - Look.px(230); height: Look.px(32); visible: Ryoku.Media.playing }
        }
        // ---- the horse runs at the profile you give it
        Item {
            id: prof
            visible: Ryoku.PowerProfiles.available
            width: parent.width; height: Look.px(118); opacity: root.page.step(5)
            readonly property var ps: Ryoku.PowerProfiles.profiles
            Rectangle { width: parent.width; height: 1; color: Look.line }
            Horse { x: 0; y: Look.px(14); width: Look.px(118); height: Look.px(60); load: ({ "power-saver": 0.12, balanced: 0.45, performance: 1 })[Ryoku.PowerProfiles.profile] ?? 0.4 }
            Say { x: Look.px(134); y: Look.px(20); voice: "narrow"; size: 21; text: I18n.tr("Power") }
            Say { x: Look.px(134); y: Look.px(47); size: 11.5; color: Look.ash; width: parent.width - x; text: ({ "power-saver": I18n.tr("Slow and cool, the battery lasts"), balanced: I18n.tr("Fast when it has to be"), performance: I18n.tr("Flat out") })[Ryoku.PowerProfiles.profile] ?? "" }
            Tabs { x: Look.px(8); anchors.bottom: parent.bottom; model: prof.ps.map(p => ({ "power-saver": I18n.tr("Saver"), balanced: I18n.tr("Balanced"), performance: I18n.tr("Performance") })[p] ?? p); index: prof.ps.indexOf(Ryoku.PowerProfiles.profile); onChosen: i => Ryoku.PowerProfiles.setProfile(prof.ps[i]) }
        }
        Item { visible: Ryoku.Battery.present; width: parent.width; height: Look.px(30); opacity: root.page.step(6)
            Say { anchors.verticalCenter: parent.verticalCenter; voice: "narrow"; size: 18; text: Ryoku.Battery.charging ? I18n.tr("Charging") : I18n.tr("Battery") }
            Say { anchors { right: parent.right; verticalCenter: parent.verticalCenter } voice: "gothic"; size: 24; color: Ryoku.Battery.pct < 15 && !Ryoku.Battery.charging ? "#E0302F" : Look.paper; text: Ryoku.Battery.pct }
        }
    }
}
