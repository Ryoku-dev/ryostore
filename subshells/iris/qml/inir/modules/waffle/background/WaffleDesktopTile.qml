pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import inir
import inir.services
import inir.modules.common
import inir.modules.common.widgets.widgetCanvas
import "../../common/functions/ArrangeMath.js" as ArrangeMath
import inir.modules.waffle.looks

// Native Fluent desktop tile; shared placement storage, but no Material or Iris renderer.
AbstractWidget {
    id: root
    required property string kind
    required property string outputName
    readonly property string key: "waffle." + root.kind
    readonly property bool calendar: root.kind === "calendar"
    readonly property bool weatherReady: /[0-9]/.test(String(Weather.data.temp ?? ""))
    readonly property var room: ShellLayoutController.desktopZoneWorkArea(root.outputName, parent.width, parent.height)
    readonly property string weekday: Translation.locale.toString(DateTime.clock.date, "dddd")
    readonly property string month: Translation.locale.toString(DateTime.clock.date, "MMMM yyyy")
    implicitWidth: Looks.dp(244)
    implicitHeight: Looks.dp(96)
    width: implicitWidth
    height: implicitHeight
    visible: DesktopWidgetLayout.enabled(root.outputName, root.key) && !GlobalStates.screenLocked
    draggable: root.visible && GlobalStates.widgetEditMode && !GlobalStates.overviewOpen
    dragAboveContent: draggable
    grabCursor: draggable

    function bounded(value: real, lower: real, upper: real): real {
        return Math.round(Math.max(lower, Math.min(Math.max(lower, upper), value)))
    }
    Binding {
        target: root
        property: "x"
        when: !root.containsPress
        value: root.bounded(Number(DesktopWidgetLayout.value(root.outputName, root.key, "x", 36)), root.room.left, root.room.right - root.width)
        restoreMode: Binding.RestoreNone
    }
    Binding {
        target: root
        property: "y"
        when: !root.containsPress
        value: root.bounded(Number(DesktopWidgetLayout.value(root.outputName, root.key, "y", 220)), root.room.top, root.room.bottom - root.height)
        restoreMode: Binding.RestoreNone
    }
    onReleased: {
        if (!root.dragMoved) return
        const neighbours = Array.from(root.parent.children)
            .filter(item => item !== root && item.visible && item.outputName === root.outputName)
            .map(item => ({ id: item.key ?? "waffle.clock", x: item.x, y: item.y, w: item.width, h: item.height }))
        const spot = ArrangeMath.settle({ id: root.key, x: root.x, y: root.y, w: root.width, h: root.height }, neighbours,
            { left: root.room.left, top: root.room.top, right: root.room.right, bottom: root.room.bottom,
                w: root.parent.width, h: root.parent.height }, Looks.dp(10))
        DesktopWidgetLayout.setValues(root.outputName, root.key, { x: Math.round(spot.x), y: Math.round(spot.y) })
    }

    Rectangle {
        anchors.fill: parent
        radius: Looks.settings.radiusXLarge
        color: Looks.settings.canvas
        border.width: 1
        border.color: root.isDragging ? Looks.colors.accent : Looks.settings.cardStroke
    }
    RowLayout {
        anchors.fill: parent
        anchors.margins: Looks.dp(14)
        spacing: Looks.dp(12)
        Rectangle {
            Layout.preferredWidth: Looks.dp(58)
            Layout.fillHeight: true
            radius: Looks.settings.radiusLarge
            color: Qt.alpha(Looks.colors.accent, Looks.dark ? 0.17 : 0.12)
            WText {
                anchors.centerIn: parent
                visible: root.calendar
                text: Translation.locale.toString(DateTime.clock.date, "d")
                color: Looks.colors.accent
                font.pixelSize: Looks.dp(31)
                font.weight: Font.DemiBold
            }
            FluentIcon {
                anchors.centerIn: parent
                visible: !root.calendar
                icon: Weather.isNightNow() ? "weather-moon" : "weather-sunny"
                implicitSize: Looks.dp(27)
                color: Looks.colors.accent
            }
        }
        ColumnLayout {
            Layout.fillWidth: true
            spacing: Looks.dp(3)
            WText {
                Layout.fillWidth: true
                text: root.calendar ? root.weekday : (root.weatherReady ? Weather.data.temp : Translation.tr("Weather"))
                elide: Text.ElideRight
                font.pixelSize: Looks.settings.subtitle
                font.weight: Font.DemiBold
            }
            WText {
                Layout.fillWidth: true
                text: root.calendar ? root.month : (root.weatherReady ? Weather.withRain(Weather.visibleCity || Translation.tr("Weather")) : Translation.tr("Unavailable"))
                elide: Text.ElideRight
                color: Looks.colors.subfg
                font.pixelSize: Looks.settings.caption
            }
        }
    }
}
