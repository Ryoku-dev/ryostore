pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import "../common"
import "../services"
import "../common/Daylight.js" as Daylight

// Month on the left; time, weather and the next hours on the right.
Grid {
    id: root

    property date shown: new Date()
    Connections {
        target: ShellState
        function onOpenPanelChanged() {
            if (ShellState.openPanel === "calendar")
                root.shown = new Date();
        }
    }
    // One under the other where the screen is narrower than both.
    readonly property bool narrow: (ShellState.panelScreen?.width ?? 1920) / Theme.zoom < 792 + 2 * Theme.panelGap
    columns: root.narrow ? 1 : 3
    horizontalItemAlignment: Grid.AlignHCenter
    readonly property date today: clock.date

    spacing: Theme.s6

    SystemClock {
        id: clock
        precision: SystemClock.Seconds
    }

    // ── Calendar
    Reveal {
        order: 1

        Column {
            id: cal
            width: 300
            spacing: Theme.s3

            readonly property var days: {
                const y = root.shown.getFullYear(), m = root.shown.getMonth();
                const first = new Date(y, m, 1);
                const offset = (first.getDay() + 6) % 7;        // Monday first
                const out = [];
                for (let i = 0; i < 42; i++) {
                    const d = new Date(y, m, 1 - offset + i);
                    out.push({
                        d: d,
                        inMonth: d.getMonth() === m
                    });
                }
                return out;
            }

            Item {
                width: parent.width
                height: 32

                IconBtn {
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    icon: "chevronLeft"
                    label: I18n.t("previousMonth")
                    onClicked: root.shown = new Date(root.shown.getFullYear(), root.shown.getMonth() - 1, 1)
                }
                Txt {
                    anchors.centerIn: parent
                    text: I18n.monthYear(root.shown)
                    weight: Font.Medium
                }
                IconBtn {
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    icon: "chevronRight"
                    label: I18n.t("nextMonth")
                    onClicked: root.shown = new Date(root.shown.getFullYear(), root.shown.getMonth() + 1, 1)
                }
            }

            Grid {
                columns: 7
                width: parent.width

                Repeater {
                    model: I18n.weekdays()

                    delegate: Txt {
                        required property string modelData
                        width: cal.width / 7
                        height: 24
                        horizontalAlignment: Text.AlignHCenter
                        text: modelData
                        font.pixelSize: Theme.fsSmall
                        color: Theme.text3
                    }
                }

                Repeater {
                    model: cal.days

                    delegate: Item {
                        id: day
                        required property var modelData
                        readonly property bool isToday: day.modelData.d.toDateString() === root.today.toDateString()
                        width: cal.width / 7
                        height: 36

                        Loader {
                            anchors.centerIn: parent
                            active: day.isToday
                            sourceComponent: Sigil {
                                radius: 16
                                lit: true
                            }
                        }
                        Txt {
                            anchors.centerIn: parent
                            text: day.modelData.d.getDate()
                            font.pixelSize: Theme.fsBody
                            weight: day.isToday ? Font.Medium : Font.Normal
                            color: day.isToday ? Theme.select : (day.modelData.inMonth ? Theme.text1 : Theme.text3)
                        }
                    }
                }
            }

            Btn {
                ends: false
                visible: root.shown.getMonth() !== root.today.getMonth() || root.shown.getFullYear() !== root.today.getFullYear()
                text: I18n.t("today")
                onClicked: root.shown = new Date()
            }
        }
    }

    Reveal {
        visible: !root.narrow
        order: 2

        Rectangle {
            width: 1
            height: Math.max(cal.height, right.height)
            color: Theme.hairline
        }
    }

    // ── Time and weather
    Reveal {
        order: 3

        Column {
            id: right
            width: 760 - 32 - 300 - 1 - 2 * Theme.s6
            spacing: Theme.s4

            Item {
                width: parent.width
                height: 64

                Row {
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: Theme.s2

                    Txt {
                        id: bigTime
                        text: I18n.time(clock.date, false)
                        font.pixelSize: Theme.fsHero
                        font.weight: Font.Light
                        font.letterSpacing: -1
                    }
                    Txt {
                        anchors.baseline: bigTime.baseline
                        text: String(clock.date.getSeconds()).padStart(2, "0")
                        mono: true
                        font.pixelSize: Theme.fsTitle
                        color: Theme.text3
                    }
                }
                Column {
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter

                    Txt {
                        anchors.right: parent.right
                        text: I18n.weekday(clock.date)
                        weight: Font.Medium
                        font.pixelSize: Theme.fsTitle
                    }
                    Txt {
                        anchors.right: parent.right
                        text: I18n.longDate(clock.date)
                        color: Theme.text2
                    }
                }
            }

            Divider {
                width: parent.width
            }

            // Current weather
            Item {
                visible: Weather.ready
                width: parent.width
                height: 72

                Row {
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: Theme.s3

                    Icon {
                        anchors.verticalCenter: parent.verticalCenter
                        name: Weather.icon
                        size: 40
                        stroke: 1.25
                        color: Theme.text2
                    }
                    Column {
                        anchors.verticalCenter: parent.verticalCenter

                        Txt {
                            text: Math.round(Weather.temp) + Weather.unit
                            font.pixelSize: 36
                            font.weight: Font.Light
                        }
                        Txt {
                            text: I18n.t(Weather.conditionKey(Weather.code)) + (Privacy.on || Settings.o.city === "" ? "" : " · " + Settings.o.city)
                            color: Theme.text2
                        }
                    }
                }

                Grid {
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    columns: 2
                    columnSpacing: Theme.s5
                    rowSpacing: Theme.s2

                    Stat {
                        icon: "wind"
                        value: Math.round(Weather.wind) + (Settings.o.units === "f" ? " mph" : " km/h")
                        label: I18n.t("wind")
                    }
                    Stat {
                        icon: "droplet"
                        value: Math.round(Weather.humidity) + "%"
                        label: I18n.t("humidity")
                    }
                    Stat {
                        icon: "rain"
                        value: Math.round(Weather.rainChance) + "%"
                        label: I18n.t("rain")
                    }
                    Stat {
                        icon: "thermometer"
                        value: Math.round(Weather.feels) + "°"
                        label: I18n.t("feels")
                    }
                }
            }

            // The sun and the moon, worked out here from the place and the day.
            Row {
                id: heavens
                // Once a minute, not with every second.
                readonly property int minute: Math.floor(clock.date.getTime() / 60000)
                readonly property date now: new Date(heavens.minute * 60000)
                readonly property var sun: Daylight.hours(heavens.now, Settings.o.latitude, Settings.o.longitude)
                readonly property var moon: Daylight.moon(heavens.now)
                // The hours tell where you are, so not while that is hidden,
                // nor for a place in another time zone.
                readonly property bool known: Settings.o.city !== "" && !Privacy.on && !heavens.sun.apart && heavens.sun.polar === 0
                function at(h) {
                    const m = Math.round(Daylight.onClock(h) * 60);
                    return I18n.time(new Date(2000, 0, 1, Math.floor(m / 60) % 24, m % 60), false);
                }
                spacing: Theme.s5

                Stat {
                    visible: heavens.known
                    icon: "sun"
                    value: heavens.at(heavens.sun.rise) + " – " + heavens.at(heavens.sun.set)
                    label: I18n.t("sunTimes")
                }
                Stat {
                    icon: "moon"
                    value: Math.round(heavens.moon.lit * 100) + "%"
                    label: I18n.t("moon_" + Daylight.phase(heavens.moon.at))
                }
            }

            Txt {
                visible: !Weather.ready
                text: Weather.error === "offline" ? I18n.t("weatherOffline") : Weather.error === "nocity" ? I18n.t("weatherNoCity") : I18n.t("loading")
                color: Theme.text3
            }

            // The next eight hours: one line, labels only where they help.
            HourlyChart {
                visible: Weather.ready && Weather.hours.length > 1
                width: parent.width
                height: 112
                hours: Weather.hours
            }
        }
    }

    component Stat: Row {
        id: stat
        property string icon: ""
        property string value: ""
        property string label: ""

        spacing: Theme.s2
        Accessible.name: stat.label + " " + stat.value

        Icon {
            anchors.verticalCenter: parent.verticalCenter
            name: stat.icon
            size: 16
            color: Theme.text3
        }
        Column {
            Txt {
                text: stat.value
            }
            Txt {
                text: stat.label
                font.pixelSize: Theme.fsSmall
                color: Theme.text3
            }
        }
    }
}
