import QtQuick
import "../common"
import "../services"
import "../bar"

// The place the clock on the desktop and the banner live in (deskclock.glsl):
// the hour, the season and the weather outside, and what a shader is told of
// them. Which picture of it is drawn, `place` says.
Item {
    id: root

    property alias sky: sky
    property alias mode: sky.mode
    property alias wanted: sky.wanted
    property alias code: sky.code
    property alias picture: sky.picture
    readonly property alias date: minutes.date
    property url place
    // The shader's own number: the day of the week, or whatever it means there.
    property real day: (minutes.date.getDay() + 6) % 7
    property bool want: true
    // Pixels of the screen in one of its own.
    property real fine: 1
    // It stood there already: it does not come again.
    property bool laid: false
    readonly property bool ink: Theme.ryoku
    // With no graphics card no shader draws: a plain plate.
    readonly property bool plain: GraphicsInfo.api === GraphicsInfo.Software

    SkyClock {
        id: sky
        mode: "auto"
        wanted: Settings.o.skySeason === "off" ? "auto" : Settings.o.skySeason
        code: ShellState.skyTry < 0 && Weather.ready ? Weather.code : -1
    }
    // Gone, or on its way out: it draws back the way it came.
    property bool away: false
    signal withdrawn
    readonly property bool moves: !root.picture && Theme.k > 0 && !root.plain

    // Its own minute, exact: the sky may lag behind it.
    Item {
        id: minutes
        property date date: new Date()
        property real apart: 0
        function look() {
            const d = new Date();
            // The second follows the ornament's own clock, so it runs evenly.
            if (life.on)
                minutes.apart = d.getSeconds() + d.getMilliseconds() / 1000 - life.t;
            if (d.getMinutes() !== minutes.date.getMinutes() || Math.abs(d - minutes.date) > 70000) {
                minutes.date = d;
                if (life.on && root.roll >= 1 && root.moves)
                    ring.restart();
            }
        }
        Timer {
            interval: 1000
            repeat: true
            running: root.visible
            onTriggered: minutes.look()
        }
    }
    Pulse {
        id: life
        anchors.fill: parent
        want: root.want
        // The way the wind has gone, a sum: a new speed never moves what is
        // already in the air.
        property real gone: 0
        property real last: 0
        onTChanged: {
            const step = life.t - life.last;
            life.last = life.t;
            if (step > 0 && step < 1)
                life.gone = (life.gone + step * sky.wind) % 3600;
        }
    }

    // It draws itself when it comes, and back when it goes. Even: the shader
    // gives each part its own time.
    property real roll: 0
    NumberAnimation {
        id: rolling
        target: root
        property: "roll"
        onFinished: root.rolled()
    }
    function rolled() {
        if (root.away)
            root.withdrawn();
        else
            root.laid = true;
    }
    function go() {
        const to = root.away ? 0 : 1;
        rolling.stop();
        if (!root.moves || root.laid && !root.away && root.roll === 0 && !root.back) {
            root.roll = to;
            root.rolled();
            return;
        }
        root.back = root.away;
        rolling.to = to;
        rolling.duration = Math.max(1, Math.round((root.away ? 480 : 2100) * Theme.k * Math.abs(to - root.roll)));
        rolling.start();
    }
    // It has been sent away: the next time it comes as if new.
    property bool back: false
    Component.onCompleted: root.go()
    onAwayChanged: root.go()
    onLaidChanged: if (root.laid && !root.away && rolling.running) {
        rolling.stop();
        root.roll = 1;
    }

    // A new minute sends its light out once.
    property real beat: 1
    NumberAnimation {
        id: ring
        target: root
        property: "beat"
        from: 0
        to: 1
        duration: Math.max(1, Math.round(1700 * Theme.k))
        easing.type: Easing.OutSine
    }
    // Counted on and on, so that a new hour goes forward too.
    property real minute: Math.floor(minutes.date.getTime() / 60000) - minutes.date.getTimezoneOffset()
    Behavior on minute {
        enabled: Theme.k > 0 && !root.picture
        NumberAnimation {
            duration: Theme.t500
            easing.type: Easing.OutCubic
        }
    }

    // ── The aurora's two colours: the edition's own green and violet; else the
    // colour chosen, or the wallpaper's, and its second one where that is
    // another hue. A grey one stays grey.
    readonly property color low: {
        const c = Qt.darker(Theme.accentLit, 1);
        if (Theme.colours === "theme" && (Settings.o.accent === "ice" || Settings.o.accent === ""))
            return "#4BE3AE";
        return root.lively(c, c.hslHue, 0.62);
    }
    readonly property color high: {
        const c = Qt.darker(Theme.accentLit, 1);
        if (Theme.colours === "theme")
            return Settings.o.accent === "ice" || Settings.o.accent === "" ? "#8A63EE" : root.lively(c, (c.hslHue + 0.17) % 1, 0.62);
        const m = Qt.darker(Theme.worn.metal, 1), far = Math.abs(m.hslHue - c.hslHue), apart = Math.min(far, 1 - far);
        // The usual gold is no second colour of anyone's choosing.
        return !Qt.colorEqual(m, Theme.usual[Theme.edition].metal) && m.hslHue >= 0 && m.hslSaturation > 0.16 && apart > 0.09 ? root.lively(m, m.hslHue, 0.60) : root.lively(c, (c.hslHue + 0.17) % 1, 0.62);
    }
    function lively(c, hue, light) {
        return c.hslHue < 0 || c.hslSaturation < 0.06 ? Qt.hsla(0, 0, light + 0.1, 1) : Qt.hsla(hue, Math.max(0.55, Math.min(0.85, c.hslSaturation)), light, 1);
    }
    readonly property color deepest: {
        const own = root.ink ? Qt.rgba(0.047, 0.035, 0.033, 1) : Qt.rgba(0.020, 0.047, 0.066, 1);
        const p = Qt.darker(Theme.colours === "theme" ? own : Theme.worn.plate, 1);
        return Theme.colours === "theme" || p.hslHue < 0 ? own : Qt.hsla(p.hslHue, Math.min(0.5, p.hslSaturation), own.hslLightness, 1);
    }

    Rectangle {
        anchors.fill: parent
        visible: root.plain
        color: Theme.deepest
        border.width: 1
        border.color: Theme.hairlineStrong
    }
    ShaderEffect {
        id: view
        anchors.fill: parent
        visible: !root.plain
        readonly property real ink: root.ink ? 1 : 0
        readonly property vector2d size: Qt.vector2d(width, height)
        readonly property color accent: Theme.accentLit
        readonly property color gold: Theme.colours === "theme" ? (root.ink ? "#F2CA8C" : "#EDCC85") : Theme.worn.metal
        readonly property color bone: root.ink ? "#F5EBDC" : "#E3F1F6"
        readonly property color deep: root.deepest
        readonly property color low: root.low
        readonly property color high: root.high
        readonly property vector4d season: sky.season
        readonly property vector4d air: Qt.vector4d(sky.cloud, sky.rain, sky.snow, sky.storm)
        readonly property vector2d up: Qt.vector2d(sky.sunUp, 1 - sky.sunUp)
        readonly property vector2d span: Qt.vector2d(sky.rise / 24, sky.set / 24)
        readonly property real fog: sky.fog
        readonly property real gone: life.gone
        readonly property real t: life.t
        readonly property real minute: root.minute % 60
        readonly property real now: (root.picture ? sky.hour : minutes.date.getHours() + minutes.date.getMinutes() / 60) / 24
        readonly property real day: root.day
        readonly property real roll: root.roll
        readonly property real fine: root.fine
        readonly property real beat: root.beat
        readonly property real second: root.picture ? 0 : (life.t + minutes.apart + 3600) % 60
        fragmentShader: root.place
    }
}
