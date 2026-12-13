import QtQuick
import shell.services as Ryoku
import Ryoku.Ui.Singletons

Item {
    id: rootMod
    required property var root

    readonly property string profile: Ryoku.PowerProfiles.profile

    readonly property bool isPowerSaver:  profile === "power-saver"
    readonly property bool isBalanced:    profile === "balanced"
    readonly property bool isPerformance: profile === "performance"

    readonly property string profileIcon: {
        if (isPowerSaver)  return "\uF06C"
        if (isPerformance) return "\uF0E7"
        return "\uF24E"
    }

    readonly property color profileColor: {
        if (root.widgetHasFill("G14")) return root.widgetContrastColor("G14")
        if (isPowerSaver)  return root.indigo
        if (isPerformance) return root.seal
        return root.seal
    }

    readonly property string tooltipText: {
        if (isPowerSaver)  return I18n.tr("Power Saver")
        if (isPerformance) return I18n.tr("Performance")
        return I18n.tr("Balanced")
    }

    visible: implicitWidth > 0.5
    implicitWidth: root.modPower ? row.implicitWidth + 18 : 0
    implicitHeight: 28
    opacity: root.modPower ? 1 : 0

    Behavior on opacity { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 4
        UiText {
            anchors.verticalCenter: parent.verticalCenter
            visible: root.barVariant === "v1" && !root.compactPower
            text: "PWR"
            color: Qt.rgba(root.ink.r, root.ink.g, root.ink.b, 0.6)
            font.family: root.mono
            font.pixelSize: 12
            font.letterSpacing: 0.5
        }


        UiText {
            anchors.verticalCenter: parent.verticalCenter
            visible: root.barVariant !== "v1" || root.compactPower
            text: rootMod.profileIcon
            renderType: Text.QtRendering
            color: rootMod.profileColor
            font.family: root.mono
            font.pixelSize: rootMod.isBalanced ? 13 : 14
            Behavior on color { ColorAnimation { duration: 200 } }
        }
        UiText {
            anchors.verticalCenter: parent.verticalCenter
            visible: root.barVariant === "v1" && !root.compactPower
            text: rootMod.isPowerSaver ? "SAV" : rootMod.isPerformance ? "PRF" : "BAL"
            color: rootMod.profileColor
            font.family: root.mono
            font.pixelSize: 12
        }


    }


    TooltipMixin { id: tip; root: rootMod.root; owner: rootMod; text: rootMod.tooltipText }

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onEntered: tip.show()
        onExited: { tip.hide() }
        onClicked: (e) => {
            tip.hide()
            if (e.button === Qt.RightButton) {
                var avail = root.powerProfileAvailable
                var idx = avail.indexOf(Ryoku.PowerProfiles.profile)
                Ryoku.PowerProfiles.setProfile(avail[(Math.max(0, idx) + 1) % avail.length])
            } else {
                root.powerProfileVisible = !root.powerProfileVisible
            }
        }
    }
}
