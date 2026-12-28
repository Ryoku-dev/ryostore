pragma ComponentBehavior: Bound
import QtQuick
import inir
import inir.services
import inir.modules.common
import inir.modules.iris.style
import inir.modules.iris.prism.parts
import inir.modules.iris.prism.core
import inir.modules.iris.prism.controls

// The side column's glances, a card each: the weather, the day and what comes next, how the machine is doing.
Item {
    id: root
    property string kind: "forecast"
    property bool active: true
    implicitHeight: body.item?.implicitHeight ?? 0

    Loader {
        id: body
        width: root.width
        sourceComponent: root.kind === "forecast" ? forecast : root.kind === "agenda" ? agenda : root.kind === "vitals" ? vitals : null
    }

    // The weather where the person is: now, large, then the hours ahead.
    Component {
        id: forecast
        FolioCard {
            id: sky
            readonly property var reading: Weather.data ?? ({})
            readonly property string temp: String(sky.reading.temp ?? "")
            // "--°C" is the service before its first answer; a real reading below zero starts with one minus only.
            readonly property bool told: Weather.enabled && sky.temp.length > 0 && !sky.temp.startsWith("--")
            readonly property string glyph: Icons.getWeatherIcon(String(sky.reading.wCode ?? "113"), Weather.isNightNow()) ?? "cloud"
            readonly property var hours: Array.from(sky.reading.hourly ?? []).slice(1, 6)
            readonly property string high: String(sky.reading.tempMax ?? "").replace(/[CF]$/, "")
            readonly property string low: String(sky.reading.tempMin ?? "").replace(/[CF]$/, "")
            readonly property string city: Weather.enabled && Weather.showVisibleCity ? String(Weather.visibleCity ?? "") : ""
            Column {
                width: parent.width
                PrismQuiet {
                    visible: !sky.told
                    width: parent.width
                    glyph: Weather.enabled ? "hourglass_empty" : "cloud_off"
                    text: Weather.enabled ? Translation.tr("Loading…") : Translation.tr("Weather is off")
                }
                Item {
                    visible: sky.told
                    width: parent.width
                    height: place.height + degrees.height + PrismTheme.dp(2)
                    PrismText {
                        id: place
                        width: parent.width - now.width - PrismTheme.dp(8)
                        text: sky.city.length > 0 ? sky.city : Translation.tr("Forecast")
                        font.pixelSize: PrismTheme.body
                        font.weight: Font.DemiBold
                    }
                    PrismText {
                        id: degrees
                        anchors.top: place.bottom
                        anchors.topMargin: PrismTheme.dp(2)
                        text: sky.temp.replace(/[CF]$/, "")
                        figures: true
                        font.pixelSize: PrismTheme.poster
                        font.weight: Font.Medium
                        font.letterSpacing: -PrismTheme.poster * 0.03
                    }
                    PrismGlyph {
                        id: now
                        anchors.right: parent.right
                        y: PrismTheme.dp(2)
                        text: sky.glyph
                        filled: true
                        iconSize: PrismTheme.dp(34)
                        color: IrisTone.spark
                    }
                }
                Item {
                    visible: sky.told
                    width: parent.width
                    height: Math.max(says.implicitHeight, range.implicitHeight)
                    PrismText {
                        id: says
                        width: parent.width - range.width - PrismTheme.dp(10)
                        text: Weather.withRain(sky.reading.description, true)
                        color: IrisTone.spark
                        font.pixelSize: PrismTheme.small
                        font.weight: Font.Medium
                        wrapMode: Text.Wrap
                        maximumLineCount: 2
                    }
                    PrismText {
                        id: range
                        anchors.right: parent.right
                        visible: sky.high.length > 0 && sky.low.length > 0
                        text: "↑ " + sky.high + "  ↓ " + sky.low
                        color: PrismTheme.ink2
                        figures: true
                        font.pixelSize: PrismTheme.small
                    }
                }
                Row {
                    visible: sky.told && sky.hours.length > 0
                    width: parent.width
                    topPadding: PrismTheme.dp(14)
                    Repeater {
                        model: sky.hours
                        delegate: Column {
                            id: hour
                            required property var modelData
                            width: parent.width / Math.max(1, sky.hours.length)
                            spacing: PrismTheme.dp(4)
                            PrismText {
                                width: parent.width
                                horizontalAlignment: Text.AlignHCenter
                                text: String(hour.modelData.label ?? "").replace(/:00$/, "")
                                color: PrismTheme.ink2
                                figures: true
                                font.pixelSize: PrismTheme.caption
                            }
                            PrismGlyph {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: Icons.getWeatherIcon(String(hour.modelData.code ?? "113"), hour.modelData.isNight ?? false)
                                filled: true
                                iconSize: PrismTheme.dp(17)
                                color: IrisTone.spark
                            }
                            PrismText {
                                width: parent.width
                                horizontalAlignment: Text.AlignHCenter
                                text: String(hour.modelData.temp ?? "").replace(/[CF]$/, "")
                                        figures: true
                                font.pixelSize: PrismTheme.small
                                font.weight: Font.Medium
                            }
                        }
                    }
                }
            }
        }
    }

    // The day as a figure, then what it holds: the calendar's next events and the tasks still open; a press on a task's
    // ring marks it done.
    Component {
        id: agenda
        FolioCard {
            id: next
            readonly property date today: DateTime.clock.date
            readonly property var events: Events.getUpcomingEvents(7).slice(0, 3)
            readonly property var tasks: Array.from(Todo.list ?? []).map((task, index) => ({ content: String(task?.content ?? ""), done: task?.done === true, index: index }))
                .filter(task => !task.done && task.content.length > 0).slice(0, 3)
            function whenOf(at: date): string {
                const hour = Translation.locale.toString(at, Translation.locale.timeFormat(Locale.ShortFormat))
                return at.toDateString() === next.today.toDateString() ? hour : Translation.locale.toString(at, "ddd d") + "  ·  " + hour
            }
            Column {
                width: parent.width
                Item {
                    width: parent.width
                    height: PrismTheme.dp(44)
                    PrismText {
                        id: day
                        anchors.verticalCenter: parent.verticalCenter
                        text: String(next.today.getDate())
                        color: IrisTone.spark
                        figures: true
                        font.pixelSize: PrismTheme.poster
                        font.weight: Font.Medium
                        font.letterSpacing: -PrismTheme.poster * 0.03
                    }
                    Column {
                        anchors.left: day.right
                        anchors.leftMargin: PrismTheme.dp(12)
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        PrismText {
                            width: parent.width
                            text: Translation.locale.toString(next.today, "dddd")
                            font.pixelSize: PrismTheme.row
                            font.weight: Font.DemiBold
                        }
                        PrismText {
                            width: parent.width
                            text: Translation.locale.toString(next.today, "MMMM")
                            color: PrismTheme.ink2
                            font.pixelSize: PrismTheme.small
                        }
                    }
                }
                PrismText {
                    visible: next.events.length + next.tasks.length === 0
                    width: parent.width
                    topPadding: PrismTheme.dp(8)
                    text: Translation.tr("No upcoming events")
                    color: PrismTheme.ink2
                    font.pixelSize: PrismTheme.small
                }
                Item { visible: next.events.length + next.tasks.length > 0; width: 1; height: PrismTheme.dp(6) }
                Repeater {
                    model: next.events
                    delegate: Item {
                        id: event
                        required property var modelData
                        width: parent.width
                        height: PrismTheme.dp(42)
                        Rectangle {
                            id: spine
                            anchors.verticalCenter: parent.verticalCenter
                            width: PrismTheme.dp(3)
                            height: PrismTheme.dp(28)
                            radius: width / 2
                            color: PrismTheme.mark
                        }
                        Column {
                            anchors.left: spine.right
                            anchors.leftMargin: PrismTheme.dp(10)
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            PrismText {
                                width: parent.width
                                text: String(event.modelData.title ?? "")
                                font.weight: Font.Medium
                            }
                            PrismText {
                                width: parent.width
                                text: next.whenOf(new Date(event.modelData.dateTime))
                                color: IrisTone.spark
                                figures: true
                                font.pixelSize: PrismTheme.small
                            }
                        }
                    }
                }
                Repeater {
                    model: next.tasks
                    delegate: Item {
                        id: task
                        required property var modelData
                        width: parent.width
                        height: PrismTheme.dp(32)
                        PrismGlyph {
                            id: ring
                            readonly property bool pointed: ringArea.containsMouse || ringArea.activeFocus
                            x: -PrismTheme.dp(2)
                            anchors.verticalCenter: parent.verticalCenter
                            text: ring.pointed ? "check_circle" : "radio_button_unchecked"
                            iconSize: PrismTheme.dp(18)
                            color: IrisTone.spark
                            MouseArea {
                                id: ringArea
                                anchors.fill: parent
                                anchors.margins: -PrismTheme.dp(6)
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                activeFocusOnTab: true
                                Accessible.role: Accessible.Button
                                Accessible.name: Translation.tr("Done")
                                Accessible.description: task.modelData.content
                                Accessible.onPressAction: Todo.markDone(task.modelData.index)
                                Keys.onReturnPressed: Todo.markDone(task.modelData.index)
                                Keys.onSpacePressed: Todo.markDone(task.modelData.index)
                                onClicked: Todo.markDone(task.modelData.index)
                            }
                        }
                        PrismText {
                            anchors.left: ring.right
                            anchors.leftMargin: PrismTheme.dp(8)
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            text: task.modelData.content
                        }
                    }
                }
            }
        }
    }

    // How the machine is doing: each measure a name, its value and a line as long as it.
    Component {
        id: vitals
        FolioCard {
            id: machine
            // Read only while the column is on screen.
            readonly property bool live: root.active
            onLiveChanged: machine.live ? ResourceUsage.keepAlive(machine) : ResourceUsage.releaseKeepAlive(machine)
            Component.onCompleted: if (machine.live) ResourceUsage.keepAlive(machine)
            Component.onDestruction: ResourceUsage.releaseKeepAlive(machine)
            // The measures by name only: each line reads its own value, so a new reading moves its bar instead of
            // building the lines again.
            readonly property bool hasTemp: ResourceUsage.maxTemp > 0
            readonly property var measures: machine.hasTemp ? ["cpu", "memory", "temp"] : ["cpu", "memory"]
            Column {
                width: parent.width
                spacing: PrismTheme.dp(12)
                Repeater {
                    model: machine.measures
                    delegate: Item {
                        id: measure
                        required property string modelData
                        readonly property real level: measure.modelData === "cpu" ? ResourceUsage.cpuUsage
                            : measure.modelData === "memory" ? ResourceUsage.memoryUsedPercentage : ResourceUsage.tempPercentage
                        width: parent.width
                        height: word.implicitHeight + PrismTheme.dp(9)
                        PrismText {
                            id: word
                            anchors.left: parent.left
                            anchors.right: value.left
                            anchors.rightMargin: PrismTheme.dp(8)
                            text: measure.modelData === "cpu" ? Translation.tr("Processor")
                                : measure.modelData === "memory" ? Translation.tr("Memory") : Translation.tr("Temperature")
                            color: PrismTheme.ink2
                            font.pixelSize: PrismTheme.small
                        }
                        PrismText {
                            id: value
                            anchors.right: parent.right
                            anchors.baseline: word.baseline
                            text: measure.modelData === "temp" ? ResourceUsage.maxTemp + "°" : Math.round(measure.level * 100) + "%"
                            figures: true
                            font.weight: Font.DemiBold
                        }
                        Rectangle {
                            anchors.bottom: parent.bottom
                            width: parent.width
                            height: PrismTheme.dp(4)
                            radius: height / 2
                            color: PrismTheme.fillPress
                            Rectangle {
                                width: Math.max(parent.height, parent.width * Math.max(0, Math.min(1, measure.level)))
                                height: parent.height
                                radius: parent.radius
                                // The graphs' one mark: the person's accent.
                                color: PrismTheme.mark
                                Behavior on width { NumberAnimation { duration: PrismTheme.ms(420); easing.type: Easing.OutCubic } }
                            }
                        }
                    }
                }
            }
        }
    }
}
