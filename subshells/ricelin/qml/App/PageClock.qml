import QtQuick
import "../Singletons"

AppPage {
    id: page
    pageId: "clock"

    function reset() {
        Flags.time12h = false;
        Flags.clockSeconds = false;
        Flags.dateStyle = "ddd d MMM";
        Flags.dateLang = "en";
        Flags.weekStart = "mon";
    }

    AppGroup {
        title: "Clock"

        AppRow {
            label: "Format"
            sub: "24 hours, or 12 with am and pm"
            key: "clock.format"

            AppSeg {
                s: page.s
                options: [{ label: "24h", value: false }, { label: "12h", value: true }]
                value: Flags.time12h
                onPicked: (v) => Flags.time12h = v
            }
        }

        AppRow {
            label: "Seconds"
            sub: "The clock ticks every second"
            key: "clock.seconds"

            AppToggle {
                s: page.s
                checked: Flags.clockSeconds
                onToggled: (on) => Flags.clockSeconds = on
            }
        }
    }
    AppGroup {
        title: "Date"
        AppRow {
            label: "Date style"
            key: "clock.dateStyle"
            AppSeg {
                options: ["ddd d", "d MMM", "ddd d MMM", "dd.MM."].map(st => ({label: Clock.dateFor(st, Flags.dateLang), value: st}))
                value: Flags.dateStyle
                onPicked: v => Flags.dateStyle = v
            }
        }
        AppRow {
            label: "Language"
            sub: "Day and month names"
            key: "clock.lang"
            AppSeg {
                options: [{label: "English", value: "en"}, {label: "Deutsch", value: "de"}]
                value: Flags.dateLang
                onPicked: v => Flags.dateLang = v
            }
        }
        AppRow {
            label: "Week starts"
            key: "clock.weekStart"
            AppSeg {
                options: [{label: "Monday", value: "mon"}, {label: "Sunday", value: "sun"}]
                value: Flags.weekStart
                onPicked: v => Flags.weekStart = v
            }
        }
    }

}
