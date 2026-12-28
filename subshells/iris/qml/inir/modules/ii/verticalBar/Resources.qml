import inir.modules.common.widgets
import inir.services
import inir.modules.common
import QtQuick
import QtQuick.Layouts
import inir.modules.ii.bar as Bar

MouseArea {
    id: root
    property bool alwaysShowAllResources: false
    implicitHeight: columnLayout.implicitHeight
    implicitWidth: columnLayout.implicitWidth
    hoverEnabled: true

    property QtObject resourceMonitor: ResourceUsageMonitor { target: root; pausesUnderFullscreen: true }

    ColumnLayout {
        id: columnLayout
        spacing: 10
        anchors.fill: parent

        Resource {
            Layout.alignment: Qt.AlignHCenter
            iconName: "memory"
            percentage: ResourceUsage.memoryUsedPercentage
            shown: Config.options?.material?.bar?.resources?.showMemoryIndicator ?? true
            warningThreshold: Config.options?.resources?.memoryWarningThreshold ?? 90
        }

        Resource {
            Layout.alignment: Qt.AlignHCenter
            iconName: "swap_horiz"
            percentage: ResourceUsage.swapUsedPercentage
            shown: Config.options?.material?.bar?.resources?.showSwapIndicator ?? true
            warningThreshold: Config.options?.resources?.swapWarningThreshold ?? 90
        }

        Resource {
            Layout.alignment: Qt.AlignHCenter
            iconName: "planner_review"
            percentage: ResourceUsage.cpuUsage
            shown: Config.options?.material?.bar?.resources?.showCpuIndicator ?? true
            warningThreshold: Config.options?.resources?.cpuWarningThreshold ?? 90
        }

        Resource {
            Layout.alignment: Qt.AlignHCenter
            iconName: "memory_alt"
            percentage: ResourceUsage.gpuUsage
            shown: Config.options?.material?.bar?.resources?.showGpuIndicator ?? true
            warningThreshold: Config.options?.resources?.gpuWarningThreshold ?? 90
        }

    }

    Bar.ResourcesPopup {
        hoverTarget: root
    }
}
