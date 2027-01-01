import QtQuick
import Quickshell
import "../common"
import "../services"
import "../common/Daylight.js" as Daylight

// Where the sun and the moon of the engraved bar stand. By day the sun rides
// the stretch before the clock; at sunset it sinks beside the clock, its
// light passes under it, and the moon comes up on the other side. Every
// place follows from one number, the hour shown, so turning that number
// plays the whole sky: a minute at a time, or a day in seconds.
Item {
    id: root

    // The free stretches of the bar, x from and to.
    property vector2d before: Qt.vector2d(0, 0)
    property vector2d after: Qt.vector2d(0, 0)
    property real foot: 46
    property real born: 1
    // A picture of one sky (Settings) asks for its own hour, season and
    // weather code; -1 is the weather outside.
    property string mode: Settings.o.skyMode
    property string wanted: Settings.o.skySeason
    property int code: -1
    property bool picture: false
    // And for its own special day (Daylight.FEASTS) and moon.
    property string day: root.picture ? "none" : "auto"
    property string moonLook: Settings.o.skyMoon
    // The size of what the sky shows (Settings → Bar).
    readonly property real big: Math.max(0.8, Math.min(1.5, Settings.o.skySize / 100))
    readonly property real sunR: Math.min(19, 15 * Math.sqrt(root.big))

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }
    readonly property var span: Daylight.hours(clock.date, Settings.o.latitude, Settings.o.longitude)
    readonly property real rise: root.span.rise
    readonly property real set: root.span.set
    readonly property real real_: clock.date.getHours() + clock.date.getMinutes() / 60
    readonly property real target: root.mode === "sun" ? (root.rise + root.set) / 2 : (root.mode === "moon" ? (root.set + (24 + root.rise - root.set) / 2) % 24 : root.real_)

    // The hour shown. It only ever goes forward, slower through dusk and dawn.
    property real turned: 0
    readonly property real hour: ((root.turned % 24) + 24) % 24
    property bool ready: false
    Component.onCompleted: {
        root.turned = root.target;
        root.year = root.yearTarget;
        root.ready = true;
    }
    onTargetChanged: if (root.ready && !(turn.running && root.showing))
        root.follow()
    // Whether the whole day is being played (Settings → Bar → Sky).
    property bool showing: false

    property real start: 0
    property var steps: [0, 0]
    property real walked: 0
    onWalkedChanged: {
        const at = root.walked * (root.steps.length - 1), i = Math.min(root.steps.length - 2, Math.floor(at));
        root.turned = root.start + root.steps[i] + (root.steps[i + 1] - root.steps[i]) * (at - i);
    }
    NumberAnimation {
        id: turn
        target: root
        property: "walked"
        from: 0
        to: 1
        easing.type: Easing.InOutSine
        onFinished: {
            root.showing = false;
            root.follow();
        }
    }
    function apart(a, b) {
        const d = Math.abs(a - b) % 24;
        return Math.min(d, 24 - d);
    }
    // Go `way` hours forward in `ms`: equal steps of time, each covering fewer
    // hours the nearer it is to sunrise or sunset.
    function go(way, ms) {
        turn.stop();
        const from = root.hour, out = [0], unit = way / 120;
        while (out[out.length - 1] < way && out.length < 1000) {
            const at = out[out.length - 1];
            const near = Math.min(root.apart(from + at, root.rise), root.apart(from + at, root.set));
            out.push(Math.min(way, at + unit * (0.18 + 0.82 * Math.min(1, near * near / 2.6))));
        }
        root.start = from;
        root.steps = out;
        root.walked = 0;
        turn.duration = ms;
        turn.start();
    }
    // Another sky was chosen: that plays forward however far. The clock
    // itself going back (summer time, a journey) is simply taken over.
    property string followed: root.mode
    function follow() {
        const moded = root.followed !== root.mode;
        root.followed = root.mode;
        const way = (root.target - root.hour + 24) % 24;
        if (way < 0.0001 || way > 23.9999)
            return;
        if (!(Theme.live || AmbientClock.gentle) || way > 23.5 || way > 12 && !moded) {
            turn.stop();
            root.turned = root.target;
            return;
        }
        root.go(way, way < 0.1 ? 900 : Math.min(8000, 2400 + way * 480));
    }
    Connections {
        target: ShellState
        function onSkyShowChanged() {
            if (root.picture || !(Theme.live || AmbientClock.gentle))
                return;
            root.showing = true;
            root.go(24, 20000);
        }
    }

    // The weather, as it is outside; it comes over slowly.
    readonly property var air: root.code >= 0 ? Weather.skyFor(root.code) : ShellState.skyTry >= 0 ? Weather.skyFor(ShellState.skyTry) : (Settings.o.skyWeather ? Weather.sky : Weather.skyFor(0))
    readonly property bool drifts: root.ready && Theme.k > 0 && !ShellState.safe
    property real cloud: root.air.cloud
    property real rain: root.air.rain
    property real snow: root.air.snow
    property real storm: root.air.storm
    property real fog: root.air.fog
    component Drift: NumberAnimation {
        duration: 3500
        easing.type: Easing.InOutSine
    }
    Behavior on cloud {
        enabled: root.drifts
        Drift {}
    }
    Behavior on rain {
        enabled: root.drifts
        Drift {}
    }
    Behavior on snow {
        enabled: root.drifts
        Drift {}
    }
    Behavior on storm {
        enabled: root.drifts
        Drift {}
    }
    Behavior on fog {
        enabled: root.drifts
        Drift {}
    }
    // The season, by the calendar and the hemisphere of the place set in
    // Weather. Like the hour, the year shown only ever goes forward.
    readonly property int asked: ["spring", "summer", "autumn", "winter"].indexOf(root.wanted)
    readonly property real yearTarget: root.asked >= 0 ? root.asked + 0.5 : Daylight.year(clock.date, Settings.o.latitude)
    property real year: 0
    onYearTargetChanged: if (root.ready && !yearTurn.running)
        root.yearFollow()
    function yearFollow() {
        const way = ((root.yearTarget - root.year) % 4 + 4) % 4;
        if (way < 0.0001 || way > 3.9999)
            return;
        if (!root.drifts) {
            root.year = root.yearTarget;
            return;
        }
        yearTurn.from = root.year;
        yearTurn.to = root.year + way;
        yearTurn.duration = 1500 + 1000 * way;
        yearTurn.start();
    }
    NumberAnimation {
        id: yearTurn
        target: root
        property: "year"
        easing.type: Easing.InOutSine
        onFinished: root.yearFollow()
    }
    Connections {
        target: ShellState
        function onYearShowChanged() {
            if (root.picture || !root.drifts)
                return;
            yearTurn.stop();
            yearTurn.from = root.year;
            yearTurn.to = root.year + 4;
            yearTurn.duration = 28000;
            yearTurn.start();
        }
    }
    property real seasonal: root.wanted === "off" && !yearTurn.running ? 0 : 1
    Behavior on seasonal {
        enabled: root.drifts
        Drift {}
    }
    readonly property vector4d season: {
        const s = Daylight.seasons(root.year), k = root.seasonal;
        return Qt.vector4d(s[0] * k, s[1] * k, s[2] * k, s[3] * k);
    }
    // 0..1 for a calm to a strong wind (60 km/h).
    property real wind: Math.min(1, Weather.wind / (Settings.o.units === "f" ? 37 : 60))
    Behavior on wind {
        enabled: root.drifts
        Drift {}
    }

    // The moon as it is tonight, or the old crescent (-1), and how much light
    // it gives. South of the equator it stands on its head.
    readonly property var moonNow: Daylight.moon(clock.date)
    readonly property real moonAt: root.moonLook === "crescent" ? -1 : root.moonNow.at
    readonly property real moonLit: root.moonAt < 0 ? 1 : 0.12 + 0.88 * root.moonNow.lit
    readonly property bool south: Settings.o.latitude < 0

    // Mist on the water round sunrise, thicker after a damp still night.
    property real damp: Weather.ready ? Math.max(0.5, Math.min(1, (Weather.humidity - 50) / 38)) * (1 - 0.75 * root.wind) * (1 - Math.max(root.rain, root.snow)) : 0.5
    Behavior on damp {
        enabled: root.drifts
        Drift {}
    }
    readonly property real mist: !Settings.o.skyMist || root.picture ? 0 : root.damp * root.born * root.ease((root.fromRise + 1.3) / 1.1) * root.ease((2.6 - root.fromRise) / 1.7)

    // A special day (Daylight.feast), by the calendar of this computer.
    readonly property string dayNow: root.day !== "auto" ? root.day : ShellState.skyDay !== "" ? ShellState.skyDay : Settings.o.skyDays ? Daylight.feast(clock.date, Settings.o.skyBirthday) : "none"
    readonly property var feast: Daylight.FEASTS[root.dayNow] ?? Daylight.FEASTS.none
    // Fireworks wait for the dark, unless they are being tried.
    readonly property real late: root.day !== "auto" || ShellState.skyDay !== "" ? 1 : 1 - root.sunUp
    property real works: root.feast.works
    property real lights: root.feast.lights
    property real lanterns: root.feast.lanterns
    property real bats: root.feast.bats
    property real hearts: root.feast.hearts
    Behavior on works {
        enabled: root.drifts
        Drift {}
    }
    Behavior on lights {
        enabled: root.drifts
        Drift {}
    }
    Behavior on lanterns {
        enabled: root.drifts
        Drift {}
    }
    Behavior on bats {
        enabled: root.drifts
        Drift {}
    }
    Behavior on hearts {
        enabled: root.drifts
        Drift {}
    }

    function ease(x) {
        const c = Math.max(0, Math.min(1, x));
        return c * c * (3 - 2 * c);
    }
    readonly property real dayLong: root.set - root.rise
    readonly property real nightLong: 24 - root.dayLong
    // Hours since sunrise and since sunset, across midnight.
    readonly property real light: Daylight.onClock(root.hour - root.rise)
    readonly property real dayWay: root.light / root.dayLong
    readonly property real dark: Daylight.onClock(root.hour - root.set)
    readonly property real nightWay: root.dark / root.nightLong
    // How far each is out of the sea, 0..1: three quarters of an hour at
    // either end of its way.
    readonly property real sunUp: root.born * root.ease(Math.min(root.light, root.dayLong - root.light) / 0.75)
    readonly property real moonUp: root.dark > root.nightLong ? 0 : root.born * root.ease(Math.min(root.dark, root.nightLong - root.dark) / 0.75)

    // A stretch too narrow for a disc (many figures in the bar) lends it the
    // other one.
    readonly property vector2d roadA: root.before
    readonly property vector2d roadB: root.after
    readonly property bool wideBefore: root.before.y - root.before.x > 70
    readonly property bool wideAfter: root.after.y - root.after.x > 70
    readonly property vector2d sunRoad: root.wideBefore || !root.wideAfter ? root.roadA : root.roadB
    readonly property vector2d moonRoad: root.wideAfter || !root.wideBefore ? root.roadB : root.roadA
    function along(road, way) {
        const w = Math.max(0, Math.min(1, way));
        const in_ = Math.min(34, (road.y - road.x) / 2);
        return road.x + in_ + (road.y - road.x - 2 * in_) * w;
    }
    function high(up, way) {
        return root.foot + root.sunR + 3 - up * (root.sunR + 22) - up * 5 * Math.sin(Math.PI * Math.max(0, Math.min(1, way)));
    }
    readonly property vector2d sun: Qt.vector2d(root.along(root.sunRoad, root.dayWay), root.high(root.sunUp, root.dayWay))
    readonly property vector2d moon: Qt.vector2d(root.along(root.moonRoad, root.nightWay), root.high(root.moonUp, root.nightWay))

    // The light between the two: at sunset it goes from the sun to where the
    // moon comes up, at sunrise back. x, and how strong.
    readonly property real fromSet: root.dark > 12 ? root.dark - 24 : root.dark
    readonly property real fromRise: root.light > 12 ? root.light - 24 : root.light
    readonly property bool dusk: Math.abs(root.fromSet) < Math.abs(root.fromRise)
    readonly property real near: root.dusk ? root.fromSet : root.fromRise
    readonly property real pass: root.ease(root.near / 1.5 + 0.5)
    readonly property vector2d glow: {
        const a = root.dusk ? root.along(root.sunRoad, 1) : root.along(root.moonRoad, 1);
        const b = root.dusk ? root.along(root.moonRoad, 0) : root.along(root.sunRoad, 0);
        return Qt.vector2d(a + (b - a) * root.pass, root.born * Math.exp(-Math.pow(root.near / 0.6, 2)));
    }
}
