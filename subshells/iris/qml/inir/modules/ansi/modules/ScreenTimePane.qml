pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.modules.common
import inir.modules.ansi.style

Pane {
    id: root
    property var apps: []
    readonly property real most: root.apps.reduce((max, app) => Math.max(max, app.seconds ?? app.time ?? 0), 1)
    readonly property real total: root.apps.reduce((sum, app) => sum + (app.seconds ?? app.time ?? 0), 0)
    function read(): void { root.apps = ScreenTime.enabled ? Array.from(ScreenTime.getAppList(1) ?? []) : [] }
    Component.onCompleted: root.read()
    Connections { target: ScreenTime; function onDataChanged(): void { root.read() } }
    status: root.total > 0 ? ScreenTime.formatDuration(root.total) : ""
    drawing: "hourglass"
    empty: !ScreenTime.enabled ? Translation.tr("Screen time is off") : root.apps.length === 0 ? Translation.tr("Nothing counted yet") : ""
    cure: ScreenTime.enabled ? "" : Translation.tr("Turn on")
    onCured: Config.setNestedValue("screenTime.enable", true)
    wants: Math.min(14, root.apps.length)
    Column {
        width: parent.width
        Repeater {
            model: root.apps.slice(0, root.rows)
            Item {
                id: app
                required property var modelData
                readonly property real seconds: modelData.seconds ?? modelData.time ?? 0
                width: root.width
                height: Tui.ch
                TText { width: (root.cols < 30 ? root.cols - 7 : 14) * Tui.cw; say: AppSearch.appName(app.modelData.appId ?? app.modelData.id ?? app.modelData.name ?? "") }
                TGauge { visible: root.cols >= 30; x: Tui.cw * 15; width: Math.max(4, root.cols - 24) * Tui.cw; value: app.seconds / root.most; tone: Tui.accent; end: Tui.accent; anchors.verticalCenter: parent.verticalCenter }
                TText { anchors.right: parent.right; say: ScreenTime.formatDuration(app.seconds); color: Tui.soft }
            }
        }
    }
}
