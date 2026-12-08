import QtQuick
import Ryoku.PluginKit.Singletons

// The bar panel: the wallet the glyph only hints at. One line per currency with
// the total, what was topped up and what DeepSeek granted, plus a refresh that
// re-asks the API now. Reads live state from the shared service instance.
Item {
    id: root

    property var pluginApi
    property string density: "full"
    property real s: 1
    property real widthBudget: 320
    property bool active: false

    readonly property var service: pluginApi ? pluginApi.mainInstance : null
    readonly property var primary: service ? service.primary : null
    // Reading ageTick keeps the relative age honest while the panel stays open.
    readonly property int clock: service ? service.ageTick : 0

    implicitWidth: root.widthBudget
    implicitHeight: col.implicitHeight + 24 * root.s

    Column {
        id: col
        x: 12 * root.s
        y: 12 * root.s
        width: root.width - 24 * root.s
        spacing: 12 * root.s

        Item {
            id: header
            width: parent.width
            height: Math.max(title.implicitHeight, refresh.height)

            Text {
                id: title
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                text: "DeepSeek"
                color: Theme.bright
                font.family: Theme.display
                font.pixelSize: 16 * root.s
            }

            Rectangle {
                id: refresh
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                width: refreshLabel.implicitWidth + 20 * root.s
                height: refreshLabel.implicitHeight + 10 * root.s
                radius: Theme.radius
                color: refreshArea.pressed ? Theme.vermDeep
                    : (refreshArea.containsMouse ? Theme.sheen : "transparent")
                border.width: 1
                border.color: Theme.hair

                Text {
                    id: refreshLabel
                    anchors.centerIn: parent
                    text: root.service && root.service.refreshing ? "\u2026" : "REFRESH"
                    color: Theme.dim
                    font.family: Theme.mono
                    font.pixelSize: 9 * root.s
                }

                MouseArea {
                    id: refreshArea
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: if (root.service) root.service.refresh()
                }
            }
        }

        Text {
            width: parent.width
            visible: !root.service || !root.service.ok
            text: root.service && root.service.error.length > 0
                ? root.service.error
                : "Waiting for the first poll"
            color: Theme.dim
            font.family: Theme.font
            font.pixelSize: 12 * root.s
            wrapMode: Text.WordWrap
        }

        Text {
            width: parent.width
            visible: root.service !== null && !root.service.ok
            text: "Key file: " + (root.service ? root.service.keyFile : "")
            color: Theme.faint
            font.family: Theme.mono
            font.pixelSize: 10 * root.s
            elide: Text.ElideMiddle
        }

        // The headline: the wallet the glyph tracks.
        Text {
            width: parent.width
            visible: root.primary !== null && root.service !== null && root.service.ok
            text: root.primary !== null
                ? root.service.money(root.primary.total, root.primary.currency)
                : ""
            color: root.service && root.service.ok
                ? root.service.mix(Theme.bright, Theme.sun, root.service.heat)
                : Theme.bright
            font.family: Theme.mono
            font.pixelSize: 28 * root.s
        }

        Text {
            width: parent.width
            visible: root.service !== null && root.service.ok && !root.service.available
            text: "DeepSeek reports this account as unavailable (no balance left)."
            color: Theme.verm
            font.family: Theme.font
            font.pixelSize: 11 * root.s
            wrapMode: Text.WordWrap
        }

        // One compact line per currency.
        Column {
            id: wallets
            width: parent.width
            spacing: 8 * root.s
            visible: root.service !== null && root.service.ok && root.service.balances.length > 0

            Repeater {
                model: root.service ? root.service.balances : []

                delegate: Item {
                    id: wallet
                    required property var modelData
                    width: wallets.width
                    height: Math.max(currencyText.implicitHeight, amountText.implicitHeight)
                        + detailText.implicitHeight + 3 * root.s

                    Text {
                        id: currencyText
                        anchors.left: parent.left
                        anchors.top: parent.top
                        text: wallet.modelData.currency
                        color: Theme.dim
                        font.family: Theme.mono
                        font.pixelSize: 10 * root.s
                    }

                    Text {
                        id: amountText
                        anchors.right: parent.right
                        anchors.top: parent.top
                        text: root.service.money(wallet.modelData.total, wallet.modelData.currency)
                        color: Theme.bright
                        font.family: Theme.mono
                        font.pixelSize: 12 * root.s
                    }

                    Text {
                        id: detailText
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.top: currencyText.bottom
                        anchors.topMargin: 3 * root.s
                        text: "topped up "
                            + root.service.money(wallet.modelData.toppedUp, wallet.modelData.currency)
                            + "  \u00b7  granted "
                            + root.service.money(wallet.modelData.granted, wallet.modelData.currency)
                        color: Theme.faint
                        font.family: Theme.mono
                        font.pixelSize: 9 * root.s
                        elide: Text.ElideRight
                    }
                }
            }
        }

        Text {
            width: parent.width
            visible: root.service !== null && root.service.ok && root.service.checkedAt > 0
            text: {
                // depend on the minute tick so the age string re-renders
                const now = root.clock;
                return "checked "
                    + (root.service ? root.service.relative(root.service.checkedAt) : "")
                    + "  \u00b7  every " + (root.service ? root.service.pollMin : 0) + " min";
            }
            color: Theme.faint
            font.family: Theme.font
            font.pixelSize: 10 * root.s
        }

        Text {
            width: parent.width
            visible: root.service !== null && root.service.ok && root.service.scale > 0
            text: {
                if (!root.service)
                    return "";
                const code = root.primary ? root.primary.currency : "";
                return "red scale "
                    + root.service.money(root.service.scale, code)
                    + (root.service.scaleFromTopUp ? "  \u00b7  learned from a top-up" : "  \u00b7  set by hand");
            }
            color: Theme.faint
            font.family: Theme.font
            font.pixelSize: 10 * root.s
        }
    }
}
