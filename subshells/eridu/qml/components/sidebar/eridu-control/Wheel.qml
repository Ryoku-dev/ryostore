import QtQuick
import QtQuick.Shapes
import Quickshell.Widgets
import Ryoku.Ui.Singletons
import shell.services as Ryoku
import "../../../kit"

// The equipment wheel: six sockets around the agent. A toggle that is on has its disc in the socket.
FocusScope {
    id: root
    signal detailAsked(string kind)
    implicitHeight: plate.height * k; height: implicitHeight
    readonly property real k: Math.min(1.16, width / Look.px(456))

    readonly property var slots: [
        { key: "wifi", name: I18n.tr("Wi-Fi"), icon: "wifi", off: "wifi_off", tone: Look.elements.electric, more: true,
          on: Ryoku.Toggles.wifiOn, note: Ryoku.Toggles.wifiOn ? Ryoku.Network.activeSsid || (Ryoku.Network.kind === "ethernet" ? I18n.tr("Wired") : I18n.tr("Not joined")) : I18n.tr("Off") },
        { key: "bt", name: I18n.tr("Bluetooth"), icon: "bluetooth", off: "bluetooth_disabled", tone: Look.elements.ice, more: true,
          on: Ryoku.Toggles.btOn, note: !Ryoku.BluetoothPower.available ? I18n.tr("No radio") : !Ryoku.Toggles.btOn ? I18n.tr("Off") : root.linked || I18n.tr("Ready") },
        { key: "night", name: I18n.tr("Night light"), icon: "nightlight", off: "light_mode", tone: Look.orange, more: false,
          on: Ryoku.Toggles.nightOn, note: Ryoku.Toggles.nightOn ? Ryoku.Nightlight.temperature + " K" : I18n.tr("Off") },
        { key: "dnd", name: I18n.tr("Quiet"), icon: "do_not_disturb_on", off: "notifications", tone: Look.elements.ether, more: false,
          on: Ryoku.Toggles.dnd, note: Ryoku.Toggles.dnd ? I18n.tr("Messages held") : I18n.tr("Off") },
        { key: "awake", name: I18n.tr("Stay awake"), icon: "coffee", off: "bedtime", tone: Look.elements.physical, more: false,
          on: Ryoku.Toggles.keepAwake, note: Ryoku.Toggles.keepAwake ? I18n.tr("No sleep") : I18n.tr("Off") },
        { key: "game", name: I18n.tr("Game mode"), icon: "sports_esports", off: "sports_esports", tone: Look.elements.fire, more: false,
          on: Ryoku.Toggles.gameMode, note: Ryoku.Toggles.gameMode ? I18n.tr("Focused") : I18n.tr("Off") }
    ]
    readonly property string linked: {
        const d = Ryoku.BluetoothPower.devices.filter(x => x && x.connected);
        return d.length > 1 ? I18n.tr("%1 devices").arg(d.length) : d.length ? Ryoku.BtLink.label(d[0]) : "";
    }
    function flip(key) {
        const t = Ryoku.Toggles;
        ({ wifi: () => t.toggleWifi(), bt: () => t.toggleBt(), night: () => t.toggleNight(), dnd: () => t.toggleDnd(), awake: () => t.toggleCaffeine(), game: () => t.toggleGame() })[key]();
    }

    Item {
        id: plate
        width: Look.px(456); height: Look.px(378); y: Look.px(4)
        anchors.horizontalCenter: parent.horizontalCenter
        transformOrigin: Item.Top; scale: root.k
        readonly property var spots: [[126, 68], [330, 68], [70, 186], [386, 186], [126, 304], [330, 304]]

        // the lobed plate: every part drawn once as rim, then once as fill, so they melt into one
        Repeater {
            model: [{ grow: 9, color: Look.hair }, { grow: 7, color: Look.rim }, { grow: 1, color: Look.hair }, { grow: 0, color: Look.panel }]
            Item {
                id: coat
                required property var modelData
                anchors.fill: parent
                Repeater {
                    model: plate.spots
                    Rectangle {
                        required property var modelData
                        width: Look.px(130 + coat.modelData.grow * 2); height: width; radius: width / 2
                        x: Look.px(modelData[0]) - width / 2; y: Look.px(modelData[1]) - height / 2
                        color: coat.modelData.color
                    }
                }
                // the middle, big enough to close the gaps between the lobes
                Rectangle {
                    width: Look.px(276 + coat.modelData.grow * 2); height: width; radius: width / 2
                    x: Look.px(228) - width / 2; y: Look.px(186) - height / 2
                    color: coat.modelData.color
                }
            }
        }
        Capsule {
            width: Look.px(72); height: Look.px(24); rim: Look.px(2); anchors.horizontalCenter: parent.horizontalCenter; y: Look.px(52)
            Say { anchors.centerIn: parent; voice: "micro"; size: 11; text: I18n.tr("Toggles") }
        }
        // the knob under the core: how many sockets are filled
        Row {
            anchors.horizontalCenter: parent.horizontalCenter; y: Look.px(304); spacing: Look.px(5)
            Repeater {
                model: root.slots
                Slab {
                    required property var modelData
                    width: Look.px(7); height: Look.px(16); lean: 0.4; radius: Look.px(2)
                    color: modelData.on ? modelData.tone : Look.rim
                }
            }
        }

        Core {
            x: Look.px(228) - width / 2; y: Look.px(186) - height / 2
        }

        Repeater {
            id: sockets
            model: 6
            Socket {
                required property int index
                slot: root.slots[index]
                x: Look.px(plate.spots[index][0]) - width / 2
                y: Look.px(plate.spots[index][1]) - height / 2
                focus: index === 0
                onToggled: root.flip(slot.key)
                onMore: if (slot.more) root.detailAsked(slot.key)
                onStep: (dx, dy) => {
                    let i = index;
                    if (dx) i = index + dx;
                    if (dy) i = index + dy * 2;
                    if (i >= 0 && i < 6) sockets.itemAt(i).forceActiveFocus();
                }
            }
        }
    }
}
