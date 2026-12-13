pragma Singleton
import QtQuick
import Quickshell
import stage.services as Platform

// The platform owns sampling; Imi only retains its presentation API.
Singleton {
    readonly property real memoryTotal: Platform.ResourceUsage.memoryTotal
    readonly property real memoryFree: Platform.ResourceUsage.memoryFree
    readonly property real memoryUsed: Platform.ResourceUsage.memoryUsed
    readonly property real memoryUsedPercentage: Platform.ResourceUsage.memoryUsedPercentage
    readonly property real diskTotal: Platform.ResourceUsage.diskTotal
    readonly property real diskFree: Platform.ResourceUsage.diskFree
    readonly property real diskUsed: Platform.ResourceUsage.diskUsed
    readonly property real diskUsedPercentage: Platform.ResourceUsage.diskUsedPercentage
    readonly property real swapTotal: Platform.ResourceUsage.swapTotal
    readonly property real swapFree: Platform.ResourceUsage.swapFree
    readonly property real swapUsed: Platform.ResourceUsage.swapUsed
    readonly property real swapUsedPercentage: Platform.ResourceUsage.swapUsedPercentage
    readonly property real cpuUsage: Platform.ResourceUsage.cpuUsage
    readonly property real cpuTemp: Platform.ResourceUsage.cpuTemp
    readonly property real cpuFreqMhz: Platform.ResourceUsage.cpuFreqMhz
    readonly property real gpuUsage: Platform.ResourceUsage.gpuUsage
    readonly property real gpuPowerW: Platform.ResourceUsage.gpuPowerW
    readonly property real gpuTemp: Platform.ResourceUsage.gpuTemp
    readonly property list<var> topProcesses: Platform.ResourceUsage.topProcesses
    readonly property string cpuModel: Platform.ResourceUsage.cpuModel
    readonly property string gpuModel: Platform.ResourceUsage.gpuModel
    readonly property string maxAvailableMemoryString: Platform.ResourceUsage.maxAvailableMemoryString
    readonly property string maxAvailableSwapString: Platform.ResourceUsage.maxAvailableSwapString
    readonly property string maxAvailableCpuString: Platform.ResourceUsage.maxAvailableCpuString
    readonly property int historyLength: Platform.ResourceUsage.historyLength
    readonly property list<real> cpuUsageHistory: Platform.ResourceUsage.cpuUsageHistory
    readonly property list<real> memoryUsageHistory: Platform.ResourceUsage.memoryUsageHistory
    readonly property list<real> swapUsageHistory: Platform.ResourceUsage.swapUsageHistory
    readonly property int resourcePopupMonitoringRequests: Platform.ResourceUsage.resourcePopupMonitoringRequests
    readonly property bool resourcePopupMonitoringEnabled: Platform.ResourceUsage.resourcePopupMonitoringEnabled
    readonly property int diskMonitoringRequests: Platform.ResourceUsage.diskMonitoringRequests
    readonly property int temperatureMonitoringRequests: Platform.ResourceUsage.temperatureMonitoringRequests
    readonly property int swapMonitoringRequests: Platform.ResourceUsage.swapMonitoringRequests
    readonly property int hardwareIdentityRequests: Platform.ResourceUsage.hardwareIdentityRequests
    readonly property int historyMonitoringRequests: Platform.ResourceUsage.historyMonitoringRequests
    readonly property bool diskMonitoringEnabled: Platform.ResourceUsage.diskMonitoringEnabled
    readonly property bool temperatureMonitoringEnabled: Platform.ResourceUsage.temperatureMonitoringEnabled
    readonly property bool swapMonitoringEnabled: Platform.ResourceUsage.swapMonitoringEnabled
    readonly property bool hardwareIdentityEnabled: Platform.ResourceUsage.hardwareIdentityEnabled
    readonly property bool historyMonitoringEnabled: Platform.ResourceUsage.historyMonitoringEnabled
    readonly property int gpuMonitoringRequests: Platform.ResourceUsage.gpuMonitoringRequests
    readonly property bool gpuMonitoringEnabled: Platform.ResourceUsage.gpuMonitoringEnabled
    readonly property int popupSampleIntervalMs: Platform.ResourceUsage.popupSampleIntervalMs
    readonly property int popupHistoryWindowMs: Platform.ResourceUsage.popupHistoryWindowMs
    readonly property int effectiveResourceInterval: Platform.ResourceUsage.effectiveResourceInterval
    readonly property int effectiveGpuInterval: Platform.ResourceUsage.effectiveGpuInterval
    readonly property string gpuVendor: Platform.ResourceUsage.gpuVendor
    readonly property string gpuPreference: Platform.ResourceUsage.gpuPreference
    readonly property string amdUsagePath: Platform.ResourceUsage.amdUsagePath
    readonly property string amdTempPath: Platform.ResourceUsage.amdTempPath
    readonly property string cpuTempPath: Platform.ResourceUsage.cpuTempPath
    readonly property var previousIntelGpuSample: Platform.ResourceUsage.previousIntelGpuSample

    function requestResourcePopup(on) { Platform.ResourceUsage.requestResourcePopup(on); }
    function requestMetric(metric, on) { Platform.ResourceUsage.requestMetric(metric, on); }
    function requestGpuMonitoring(on) { Platform.ResourceUsage.requestGpuMonitoring(on); }
    function requestGpuSample() { Platform.ResourceUsage.requestGpuSample(); }
    function kbToGbString(kb) { return Platform.ResourceUsage.kbToGbString(kb); }
}
