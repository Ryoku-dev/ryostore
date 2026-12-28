pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import inir.services
import inir.modules.common
import inir.modules.nihil.style

// One forecast for the full dashboard and the standalone bar panel.
Item {
    id: root
    property var screen: null
    property bool open: false
    property bool slim: false
    readonly property real idealWidth: NihilStyle.s(380)
    readonly property real idealHeight: Math.min(NihilStyle.s(620), stack.implicitHeight + 2 * scroll.topPad)
    readonly property bool ready: root.open && Weather.enabled && Weather.hasData
    readonly property var report: root.ready ? Weather.data : null
    readonly property bool busy: root.open && Weather.enabled && Weather.hasRunningRequests()

    NScroller {
        id: scroll
        anchors.fill: parent
        topPad: NihilStyle.s(root.slim ? 16 : 24)
        sidePad: topPad
        bottomPad: topPad
        Column {
            id: stack
            width: parent.width
            spacing: NihilStyle.s(14)
            NHead {
                width: parent.width
                title: root.ready && Weather.showVisibleCity ? Weather.visibleCity : Translation.tr("Weather")
                note: root.ready ? Weather.updatedLabel : ""
                NButton {
                    icon: "refresh"
                    visible: Weather.enabled
                    enabled: !root.busy && Network.online
                    tone: "transparent"
                    Accessible.name: Translation.tr("Refresh")
                    onClicked: Weather.forceRefresh()
                }
            }
            NEmpty {
                width: parent.width
                visible: !root.ready
                icon: "cloud"
                title: !Weather.enabled ? Translation.tr("Disabled") : !Network.online ? Translation.tr("Offline")
                    : root.busy ? Translation.tr("Loading…") : Translation.tr("Weather unavailable")
                note: !Weather.enabled ? Translation.tr("Settings") + " · " + Translation.tr("System")
                    : root.busy ? "" : Translation.tr("Refresh")
            }
            RowLayout {
                visible: root.ready
                width: parent.width
                spacing: NihilStyle.s(14)
                NIcon {
                    text: Icons.getWeatherIcon(root.report?.wCode ?? "113", Weather.isNightNow()) || "cloud"
                    size: NihilStyle.s(root.slim ? 34 : 52)
                    color: NihilStyle.accent
                }
                NDisplay {
                    text: root.report?.temp ?? ""
                    size: NihilStyle.s(root.slim ? 36 : 54)
                }
                Column {
                    Layout.fillWidth: true
                    NText { width: parent.width; text: root.report?.description ?? ""; wrapMode: Text.Wrap }
                    NText {
                        width: parent.width
                        text: Translation.tr("Feels like %1").arg(root.report?.tempFeelsLike ?? "")
                        color: NihilStyle.textSecondary
                        font.pixelSize: NihilStyle.textSmall
                        wrapMode: Text.Wrap
                    }
                }
            }
            NText {
                visible: root.ready
                width: parent.width
                color: NihilStyle.textSecondary
                wrapMode: Text.Wrap
                text: [Translation.tr("Humidity") + " " + (root.report?.humidity ?? ""), Translation.tr("Wind") + " "
                    + (root.report?.wind ?? ""), root.ready && Weather.stale ? Translation.tr("Offline") : ""].filter(Boolean).join("   ·   ")
            }
            Row {
                visible: hours.count > 0
                width: parent.width
                Repeater {
                    id: hours
                    model: (root.report?.hourly ?? []).slice(0, Math.max(1, Math.floor(stack.width / NihilStyle.s(64))))
                    Column {
                        id: hour
                        required property var modelData
                        spacing: NihilStyle.s(6)
                        width: Math.floor(stack.width / Math.max(1, hours.count))
                        NText {
                            width: parent.width
                            horizontalAlignment: Text.AlignHCenter
                            text: hour.modelData.label
                            color: NihilStyle.textSecondary
                            font.pixelSize: NihilStyle.textCaption
                        }
                        NIcon {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: Icons.getWeatherIcon(hour.modelData.code, !!hour.modelData.isNight) || "cloud"
                            size: NihilStyle.s(20)
                        }
                        NText { anchors.horizontalCenter: parent.horizontalCenter; text: hour.modelData.temp; figures: true }
                    }
                }
            }
            Repeater {
                model: root.report?.forecast ?? []
                RowLayout {
                    id: day
                    required property var modelData
                    width: stack.width
                    spacing: NihilStyle.s(14)
                    NIcon { text: Icons.getWeatherIcon(day.modelData.code, false) || "cloud"; size: NihilStyle.s(20) }
                    NText { Layout.fillWidth: true; text: day.modelData.dayName }
                    NText { text: day.modelData.lo; figures: true; color: NihilStyle.textSecondary }
                    NText { text: day.modelData.hi; figures: true; font.weight: Font.DemiBold }
                }
            }
        }
    }
}
