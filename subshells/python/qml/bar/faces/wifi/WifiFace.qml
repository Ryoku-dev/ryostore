import QtQuick
import QtQuick.Layouts
import QtQuick.Window
import QtQuick.Controls
import Quickshell
import Quickshell.Wayland
import shell.services as Ryoku
import "../../../reusables"
import "../../../"
import "../../"
import "../christmas"

BarPillFaceBase {
    id: root

    readonly property color moduleAccent: themeAccent("wifi")

    property string wifiStyle: (module && module.variant) ? module.variant : String(readSetting("wifiStyle", "wifi.style", "button"))
    property bool showIcon: Boolean(readSetting("wifiShowIcon", "wifi.showIcon", true))
    property bool showName: Boolean(readSetting("wifiShowName", "wifi.showName", true))

    pillStyle: wifiStyle
    pillSourceComponent: root.isVertical ? sideButtonComponent : topButtonComponent

    readonly property bool isDesktop: !SystemInfo.hasBatSupply
    // Ryoku seam: the link, radio and signal come from Ryoku's Network service.
    property string ethStatus: isPreview || Ryoku.Network.kind !== "ethernet" ? "Ethernet" : "Connected"
    property string wifiStatus: isPreview || Ryoku.Network.wifiRadio ? "Enabled" : "Off"
    property string wifiSsid: isPreview ? "Home-WiFi" : Ryoku.Network.activeSsid
    property bool isWifiOn: isPreview || Ryoku.Network.wifiRadio
    property bool showEthernet: !isPreview && Ryoku.Network.kind === "ethernet"
    readonly property var wifiPill: pillLoader.item

    property string wifiIcon: {
        if (isPreview)
            return "󰤨";
        if (!Ryoku.Network.wifiRadio)
            return "󰤮";
        if (Ryoku.Network.kind !== "wifi")
            return "󰤯";
        const signal = Math.round(Ryoku.Network.level * 100);
        if (signal >= 80) return "󰤨";
        if (signal >= 60) return "󰤥";
        if (signal >= 40) return "󰤢";
        if (signal >= 20) return "󰤟";
        return "󰤯";
    }

    property string effectiveIcon: root.showEthernet ? "󰈀" : root.wifiIcon
    property string effectiveName: root.showEthernet ? root.ethStatus : ((root.isWifiOn ? (root.wifiSsid !== "" ? root.wifiSsid : "On") : "Off"))
    readonly property bool isActive: root.showEthernet ? (root.ethStatus === "Connected") : root.isWifiOn

    onTextClicked: root.togglePanel("network", "wifi")

    Item {
        visible: root.showIcon
        width: root.isVertical ? textIcon.implicitWidth : s(root.isCompact ? 18 : 20)
        height: root.isVertical ? textIcon.implicitHeight : width

        Text {
            id: textIcon
            anchors.centerIn: parent
            text: root.effectiveIcon
            font.family: ThemeBackend.iconFont
            font.pixelSize: s(root.isCompact ? 14 : 15)
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            color: root.textMouseArea.containsMouse ? Qt.lighter(root.moduleAccent, 1.15) : (root.isActive ? root.moduleAccent : ThemeBackend.subtext0)
            Behavior on color { ColorAnimation { duration: 150 } }
        }
    }

    Text {
        visible: root.showName
        textFormat: Text.PlainText
        text: root.isVertical ? (root.effectiveName.length > 6 ? (root.effectiveName.substring(0, 5) + "…") : root.effectiveName) : root.effectiveName
        font.family: ThemeBackend.fontFamily
        font.pixelSize: root.isVertical ? s(root.isCompact ? 9 : 10) : s(root.isCompact ? 11 : 12)
        font.bold: true
        color: root.textMouseArea.containsMouse ? Qt.lighter(ThemeBackend.text, 1.15) : ThemeBackend.text
        Behavior on color { ColorAnimation { duration: 150 } }
    }

    Component {
        id: topButtonComponent

        ClickButton {
            id: wifiPill
            property bool initAnimTrigger: root.showLayout
            property bool isActive: root.isActive

            height: s(root.isCompact ? 28 : 30)
            maxWidth: s(root.isCompact ? 156 : 160)
            cornerRadius: Math.max(0, ThemeBackend.borderRadius - s(2))
            horizontalPadding: s(root.isCompact ? 10 : 12)
            buttonIcon: root.showIcon ? root.effectiveIcon : ""
            iconFontSize: s(root.isCompact ? 14 : 15)
            buttonText: root.showName ? root.effectiveName : ""
            textFontSize: s(root.isCompact ? 11 : 12)
            accentColor: root.festiveFill(isActive ? (root.isCompact ? Qt.lighter(root.moduleAccent, 1.08) : root.moduleAccent) : (root.isCompact ? Qt.lighter(ThemeBackend.surface0, 1.18) : ThemeBackend.surface0), isActive)
            textColor: isActive ? ThemeBackend.base : (root.isCompact ? Qt.lighter(ThemeBackend.text, 1.05) : ThemeBackend.text)

            property real targetWidth: (root.showIcon || root.showName) ? implicitWidth : 0
            width: targetWidth
            Behavior on width { NumberAnimation { duration: 480; easing.type: Easing.OutQuint } }

            opacity: initAnimTrigger ? 1.0 : 0.0
            transform: Translate { y: wifiPill.initAnimTrigger ? 0 : s(15); Behavior on y { NumberAnimation { duration: 620; easing.type: Easing.OutQuint } } }
            Behavior on opacity { NumberAnimation { duration: 400; easing.type: Easing.OutCubic } }

            onClicked: root.togglePanel("network", "wifi")

            Loader {
                anchors.fill: parent
                active: root.isChristmasStyle
                sourceComponent: FestivePillDecor {
                    radius: wifiPill.cornerRadius
                    u: root.s(1)
                    compact: root.isCompact
                    hovered: wifiPill.isHoveredOrHighlighted
                    active: wifiPill.isActive
                    running: root.isFaceVisible && root.barShown
                    mirrored: I18n.rtl
                    seed: 11
                    bulbColor: Festive.blue
                }
            }
        }
    }

    Component {
        id: sideButtonComponent

        ClickButton {
            id: wifiSide
            width: s(root.isCompact ? 28 : 30)
            height: (root.showIcon || root.showName) ? s(root.isCompact ? 28 : 30) : 0
            cornerRadius: Math.max(0, ThemeBackend.borderRadius - s(2))
            horizontalPadding: 0
            buttonIcon: root.showIcon ? root.effectiveIcon : ""
            iconFontSize: s(root.isCompact ? 14 : 15)
            buttonText: (!root.showIcon && root.showName) ? (root.effectiveName.length > 3 ? root.effectiveName.substring(0, 3) : root.effectiveName) : ""
            textFontSize: s(root.isCompact ? 9 : 10)
            accentColor: root.festiveFill(root.isActive ? (root.isCompact ? Qt.lighter(root.moduleAccent, 1.08) : root.moduleAccent) : (root.isCompact ? Qt.lighter(ThemeBackend.surface0, 1.18) : ThemeBackend.surface0), root.isActive)
            textColor: root.isActive ? ThemeBackend.base : (root.isCompact ? Qt.lighter(ThemeBackend.text, 1.05) : ThemeBackend.text)
            onClicked: root.togglePanel("network", "wifi")

            Loader {
                anchors.fill: parent
                active: root.isChristmasStyle
                sourceComponent: FestivePillDecor {
                    radius: wifiSide.cornerRadius
                    u: root.s(1)
                    compact: root.isCompact
                    hovered: wifiSide.isHoveredOrHighlighted
                    active: root.isActive
                    running: root.isFaceVisible && root.barShown
                    mirrored: I18n.rtl
                    seed: 11
                    bulbColor: Festive.blue
                }
            }
        }
    }
}
