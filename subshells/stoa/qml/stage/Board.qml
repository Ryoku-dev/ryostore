import QtQuick
import Quickshell
import Ryoku.Ui.Singletons
import shell.services as Ryoku
import "../kit"

// The printed board on the free part of the screen: twelve by nine fields (six across on a tall screen), each one a thing you can read or press. Windows lie on top of it.
Item {
    id: root
    property string output: ""
    property var p: Posters.all[0]
    property date now: new Date()
    signal asked(string what)
    readonly property bool tall: width < height * 0.95
    readonly property real ideal: tall ? 620 : 1090
    readonly property real k: width / Look.px(ideal)
    Item {
        id: page
        width: Look.px(root.ideal); height: root.height / root.k
        scale: root.k; transformOrigin: Item.TopLeft
        readonly property real gap: Look.px(10)
        readonly property real cw: (width + gap) / (root.tall ? 6 : 12)
        readonly property real ch: (height + gap) / (root.tall ? 17.4 : 9)
        readonly property real hair: 1 / root.k
        function place(c, r, w, h) { return Qt.rect(c * cw, r * ch, w * cw - gap, h * ch - gap) }
    }
    component Field_: Cell {
        property var at: [0, 0, 1, 1]
        readonly property rect r: page.place(at[0], at[1], at[2], at[3])
        parent: page
        x: r.x; y: r.y; width: r.width; height: r.height; hair: page.hair
    }

    // ---- the eyes of whoever hangs on the left
    Field_ {
        id: eyes
        at: root.tall ? [0, 0, 6, 2] : [0, 0, 5, 2]; order: 0; pad: Look.px(7)
        Etching { id: look; anchors.fill: parent; source: Look.art(root.p.eyes); how: "grain"; tear: slipE.t; Behavior on source { enabled: false } }
        QtObject { id: slipE; property real t: 0 }
        SequentialAnimation { id: jolt; onRunningChanged: Look.boil(eyes, running); NumberAnimation { target: slipE; property: "t"; to: 0.7; duration: 60 } PauseAnimation { duration: 220 } NumberAnimation { target: slipE; property: "t"; to: 0; duration: 140 } }
        Connections { target: root; function onPChanged() { if (!Look.still) jolt.restart() } }
        Rectangle { anchors { left: parent.left; bottom: parent.bottom } width: tag.implicitWidth + Look.px(14); height: Look.px(20); color: Look.ground; Say { id: tag; anchors.centerIn: parent; voice: "micro"; size: 9.5; color: Look.paper; text: Ryoku.Notifs.hasUnread ? I18n.tr("Unread notifications") : I18n.tr("Nothing unread") } }
        Rectangle { visible: Ryoku.Notifs.hasUnread; anchors { right: parent.right; top: parent.top; margins: Look.px(8) } width: Look.px(9); height: width; radius: width / 2; color: Look.red }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.asked("sidebar-left") }
    }
    // ---- the day
    Field_ {
        at: root.tall ? [0, 2, 3, 3] : [5, 0, 4, 2]; order: 1
        Worn { width: parent.width; height: parent.height * 0.56; text: root.now.toLocaleDateString(Qt.locale(), "dddd"); amount: Prefs.wear }
        Say { anchors { bottom: parent.bottom; bottomMargin: -Look.px(4) } voice: "serif"; size: 35; text: root.now.toLocaleDateString(Qt.locale(), "d MMMM"); width: parent.width * 0.74 }
        Say { anchors { bottom: parent.bottom; right: parent.right } voice: "micro"; size: 9.5; text: I18n.tr("Week %1").arg(root.week(root.now)) }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.asked("calendar") }
    }
    // ---- the sky
    Field_ {
        id: sky
        at: root.tall ? [3, 2, 3, 3] : [9, 0, 3, 3]; order: 2
        readonly property bool ok: Ryoku.Weather.available
        head: ok ? Ryoku.Weather.city : I18n.tr("Moon tonight")
        Moon { id: moon; day: root.now; width: sky.ok ? parent.width * 0.44 : Math.min(parent.width, parent.height - Look.px(46)); anchors { right: sky.ok ? parent.right : undefined; horizontalCenter: sky.ok ? undefined : parent.horizontalCenter; top: parent.top; topMargin: Look.px(20) } }
        Say { visible: sky.ok; y: Look.px(18); voice: "gothic"; size: 82; text: Ryoku.Weather.tempNow + "°"; height: Look.px(80); verticalAlignment: Text.AlignVCenter }
        Say { visible: sky.ok; y: Look.px(104); width: parent.width; voice: "serif"; size: 31; text: Ryoku.Weather.conditionText; fontSizeMode: Text.HorizontalFit; minimumPixelSize: Look.px(16) }
        Row {
            visible: sky.ok; anchors.bottom: parent.bottom; width: parent.width
            Repeater {
                model: sky.ok ? Ryoku.Weather.daily.slice(0, 4) : []
                Column {
                    required property var modelData
                    width: parent.width / 4; spacing: Look.px(1)
                    Say { voice: "micro"; size: 9; text: modelData.weekday ?? modelData.day ?? "" }
                    Say { voice: "gothic"; size: 23; text: (modelData.hi ?? "") + "°" }
                    Say { voice: "micro"; size: 9; color: Look.dim; text: (modelData.lo ?? "") + "°" }
                }
            }
        }
        Say { visible: !sky.ok; anchors.bottom: parent.bottom; width: parent.width; horizontalAlignment: Text.AlignHCenter; voice: "serif"; size: 20; text: root.phase(moon.age) }
    }
    // ---- the words
    Field_ {
        at: root.tall ? [3, 8, 3, 2] : [0, 2, 3, 3]; order: 3
        head: root.p.by; tail: root.p.at
        Say {
            anchors { fill: parent; topMargin: Look.px(24) }
            voice: "serif"; size: 40; minimumPixelSize: Look.px(15); fontSizeMode: Text.Fit; wrapMode: Text.WordWrap; lineHeight: 0.94; text: root.p.quote; elide: Text.ElideNone; verticalAlignment: Text.AlignBottom
        }
    }
    // ---- the sound
    Field_ {
        id: sound
        at: root.tall ? [0, 5, 6, 3] : [3, 2, 6, 3]; order: 4; pad: Look.px(8)
        readonly property var pl: Ryoku.Media.player
        readonly property bool has: Ryoku.Media.present
        readonly property real length: has && pl.lengthSupported ? pl.length : 0
        Timer { interval: 1000; repeat: true; running: Ryoku.Media.playing; onTriggered: sound.pl?.positionChanged() }
        Etching { id: cover; height: parent.height; width: height; source: sound.has && sound.pl.trackArtUrl ? sound.pl.trackArtUrl : Look.art("hand"); how: sound.has && sound.pl.trackArtUrl ? Prefs.prints === "colour" ? "photo" : Prefs.prints : "photo"; colour: Prefs.prints === "colour" && sound.has ? 1 : 0; wide: 512 }
        Item {
            anchors { left: cover.right; leftMargin: Look.px(16); right: parent.right; rightMargin: Look.px(6); top: parent.top; topMargin: Look.px(4); bottom: parent.bottom; bottomMargin: Look.px(2) }
            Say { voice: "micro"; size: 9.5; text: sound.has ? sound.pl.identity : I18n.tr("Sound"); width: parent.width * 0.6 }
            Say { id: title; y: Look.px(15); width: parent.width; voice: "gothic"; size: 50; minimumPixelSize: Look.px(24); fontSizeMode: Text.Fit; height: Look.px(72); maximumLineCount: 2; wrapMode: Text.WordWrap; verticalAlignment: Text.AlignTop; lineHeight: 0.86; text: sound.has ? sound.pl.trackTitle : I18n.tr("Nothing playing") }
            Say { id: who; anchors.top: title.bottom; anchors.topMargin: Look.px(2); width: parent.width; voice: "serif"; size: 23; color: Look.ash; wrapMode: Text.WordWrap; maximumLineCount: 2; lineHeight: 0.9; text: sound.has ? Ryoku.Theme.joinArtists(sound.pl.trackArtists, sound.pl.trackArtist) || "" : I18n.tr("Start a song and it is printed here.") }
            Wave { id: wv; visible: y > who.y + who.height - Look.px(8); anchors { left: parent.left; right: parent.right; bottom: line.top; bottomMargin: Look.px(6) } height: Look.px(34) }
            Rake {
                id: line
                anchors { left: parent.left; right: parent.right; bottom: keys.top; bottomMargin: Look.px(8) } height: Look.px(16)
                to: sound.length || 1; step: 0; value: sound.pl?.position ?? 0; visible: sound.length > 0; label: I18n.tr("Position")
                onDone: v => { if (sound.pl?.canSeek) sound.pl.position = v }
            }
            Row {
                id: keys
                anchors { left: parent.left; bottom: parent.bottom } spacing: Look.px(6)
                Key { icon: "skip_previous"; bare: true; enabled_: sound.pl?.canGoPrevious ?? false; onClicked: sound.pl.previous() }
                Key { icon: Ryoku.Media.playing ? "pause" : "play_arrow"; text: Ryoku.Media.playing ? I18n.tr("Pause") : I18n.tr("Play"); on: Ryoku.Media.playing; enabled_: sound.pl?.canTogglePlaying ?? false; onClicked: Ryoku.Media.toggle() }
                Key { icon: "skip_next"; bare: true; enabled_: sound.pl?.canGoNext ?? false; onClicked: sound.pl.next() }
            }
            Say { anchors { right: parent.right; verticalCenter: keys.verticalCenter } voice: "gothic"; size: 22; color: Look.ash; visible: sound.length > 0; text: root.span(sound.pl?.position ?? 0) + " / " + root.span(sound.length) }
        }
    }
    // ---- the wire
    Field_ {
        at: root.tall ? [0, 8, 3, 2] : [9, 3, 3, 2]; order: 5
        readonly property real sum: Ryoku.Network.downBps + Ryoku.Network.upBps
        head: Ryoku.Network.activeSsid || (Ryoku.Network.kind ? I18n.tr("Wired") : I18n.tr("Offline"))
        Globe { id: globe; anchors { left: parent.left; bottom: parent.bottom } width: Math.min(parent.height - Look.px(24), parent.width * 0.62); rate: Math.min(24, Math.sqrt((Ryoku.Network.downBps + Ryoku.Network.upBps) / 12000)) }
        Column {
            anchors { right: parent.right; bottom: parent.bottom } spacing: Look.px(1)
            Repeater {
                model: [["↓", Ryoku.Network.downBps], ["↑", Ryoku.Network.upBps]]
                Row {
                    required property var modelData
                    anchors.right: parent.right; spacing: Look.px(5)
                    Say { voice: "gothic"; size: 33; text: root.rate(modelData[1])[0] }
                    Say { voice: "micro"; size: 9; anchors.bottom: parent.bottom; anchors.bottomMargin: Look.px(7); text: root.rate(modelData[1])[1] + " " + modelData[0]; width: Look.px(36); elide: Text.ElideNone }
                }
            }
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.asked("sidebar-left") }
    }
    // ---- the load, as three heads
    Field_ {
        at: root.tall ? [0, 10, 6, 3] : [0, 5, 5, 3]; order: 6
        Row {
            anchors.fill: parent; spacing: Look.px(14)
            Bust { width: (parent.width - 2 * parent.spacing) / 3; height: parent.height; art: "vespasian"; label: I18n.tr("Processor"); note: Ryoku.Sysinfo.hasTemp ? Math.round(Ryoku.Sysinfo.tempC) + "°" : ""; value: Ryoku.Sysinfo.cpu }
            Bust { width: (parent.width - 2 * parent.spacing) / 3; height: parent.height; art: "philosopher"; label: I18n.tr("Memory"); note: Ryoku.Sysinfo.memUsedGiB.toFixed(1) + " GB"; value: Ryoku.Sysinfo.mem }
            Bust { width: (parent.width - 2 * parent.spacing) / 3; height: parent.height; art: "deathmask"; label: I18n.tr("Disk"); note: I18n.tr("%1 GB free").arg(Math.round(Ryoku.Sysinfo.monitor.storageTotalGiB - Ryoku.Sysinfo.monitor.storageUsedGiB)); value: Ryoku.Sysinfo.monitor.storageUsedGiB / Math.max(1, Ryoku.Sysinfo.monitor.storageTotalGiB); hot: value > 0.92 }
        }
    }
    // ---- the horse
    Field_ {
        id: stable
        at: root.tall ? [3, 13, 3, 3] : [5, 5, 4, 3]; order: 7
        head: Ryoku.Sysinfo.cpu > 0.6 ? I18n.tr("Gallop") : Ryoku.Sysinfo.cpu > 0.2 ? I18n.tr("Canter") : I18n.tr("Trot"); tail: I18n.tr("Up %1").arg(Ryoku.Session.uptimeText)
        Horse { id: horse; anchors.centerIn: parent; anchors.verticalCenterOffset: Look.px(2); width: Math.min(parent.width, (parent.height - Look.px(44)) * 1.5); load: 0.05 + Ryoku.Sysinfo.cpu * 0.95 }
        Item {      // the ground runs under it
            anchors { left: parent.left; right: parent.right; bottom: parent.bottom } height: Look.px(12)
            Repeater { model: 46; Rectangle { required property int index; width: page.hair; height: (horse.frame % 5 + index) % 5 === 0 ? Look.px(10) : Look.px(5); color: (horse.frame % 5 + index) % 5 === 0 ? Look.paper : Look.line; x: index * (parent.width - width) / 45 } }
        }
    }
    // ---- the month
    Field_ {
        id: month
        at: root.tall ? [0, 13, 3, 3] : [9, 5, 3, 3]; order: 8
        readonly property int first: Qt.locale().firstDayOfWeek % 7
        readonly property date one: new Date(root.now.getFullYear(), root.now.getMonth(), 1)
        readonly property int lead: (one.getDay() - first + 7) % 7
        readonly property int days: new Date(root.now.getFullYear(), root.now.getMonth() + 1, 0).getDate()
        head: root.now.toLocaleDateString(Qt.locale(), "MMMM"); tail: String(root.now.getFullYear())
        Grid {
            anchors { fill: parent; topMargin: Look.px(22) } columns: 7
            Repeater { model: 7; Say { required property int index; width: parent.width / 7; height: Look.px(18); horizontalAlignment: Text.AlignHCenter; voice: "micro"; size: 8.5; color: Look.dim; text: Qt.locale().dayName((month.first + index) % 7, Locale.NarrowFormat) } }
            Repeater {
                model: month.lead + month.days
                Item {
                    id: d
                    required property int index
                    readonly property int n: index - month.lead + 1
                    readonly property bool today: n === root.now.getDate()
                    width: parent.width / 7; height: (parent.height - Look.px(18)) / Math.ceil((month.lead + month.days) / 7)
                    Say { visible: d.n > 0; anchors.centerIn: parent; voice: "gothic"; size: 23; text: d.n; color: d.today ? Look.paper : d.n < root.now.getDate() ? Look.dim : Look.ash; elide: Text.ElideNone }
                    Scrawl { visible: d.today; on: d.today; anchors.centerIn: parent; width: Look.px(34); height: Look.px(29); ink: Look.red; thick: Look.px(2.6); hot: month.hot; seed: 4 }
                }
            }
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.asked("calendar") }
    }
    // ---- the switches
    Field_ {
        id: strip
        at: root.tall ? [0, 16, 6, 1.4] : [0, 8, 12, 1]; order: 9; pad: Look.px(8)
        readonly property var keys: [
            [I18n.tr("Wi-Fi"), Ryoku.Toggles.wifiOn, () => Ryoku.Toggles.toggleWifi()],
            [I18n.tr("Bluetooth"), Ryoku.Toggles.btOn, () => Ryoku.Toggles.toggleBt()],
            [I18n.tr("Do not disturb"), Ryoku.Toggles.dnd, () => Ryoku.Toggles.toggleDnd()],
            [I18n.tr("Night light"), Ryoku.Toggles.nightOn, () => Ryoku.Toggles.toggleNight()],
            [I18n.tr("Keep awake"), Ryoku.Toggles.keepAwake, () => Ryoku.Toggles.toggleCaffeine()],
            [I18n.tr("Game mode"), Ryoku.Toggles.gameMode, () => Ryoku.Toggles.toggleGame()]]
        Item {
            anchors.fill: parent
            Hatch { id: hatch; anchors { right: parent.right; top: parent.top; bottom: parent.bottom } width: Look.px(52); ink: Look.line; step: Look.px(8) }
            Repeater {
                model: 6
                Item {
                    id: sw
                    required property int index
                    readonly property var key: strip.keys[index]
                    readonly property int across: root.tall ? 3 : 6
                    width: (parent.width - hatch.width) / across; height: parent.height * across / 6
                    x: index % across * width; y: Math.floor(index / across) * height
                    Key { anchors.centerIn: parent; anchors.horizontalCenterOffset: -Look.px(8); width: parent.width - Look.px(26); height: Math.min(parent.height, Look.px(38)); pill: true; text: sw.key[0]; size: 9.8; on: sw.key[1]; onClicked: { sw.key[2](); st.wink() } }
                    Spark { id: st; width: Look.px(13); x: parent.width - Look.px(16); anchors.verticalCenter: parent.verticalCenter; ink: sw.key[1] ? Look.paper : Look.dim }
                }
            }
        }
    }

    function week(d) { const t = new Date(Date.UTC(d.getFullYear(), d.getMonth(), d.getDate())); t.setUTCDate(t.getUTCDate() + 4 - (t.getUTCDay() || 7)); return Math.ceil(((t - Date.UTC(t.getUTCFullYear(), 0, 1)) / 86400000 + 1) / 7) }
    function span(s) { const v = Math.max(0, Math.floor(s)); return Math.floor(v / 60) + ":" + String(v % 60).padStart(2, "0") }
    function rate(b) { return b >= 1e6 ? [(b / 1e6).toFixed(b >= 1e7 ? 0 : 1), "MB/s"] : [String(Math.round(b / 1000)), "kB/s"] }
    function phase(a) { return a < 0.03 || a > 0.97 ? I18n.tr("New moon") : a < 0.22 ? I18n.tr("Waxing crescent") : a < 0.28 ? I18n.tr("First quarter") : a < 0.47 ? I18n.tr("Waxing gibbous") : a < 0.53 ? I18n.tr("Full moon") : a < 0.72 ? I18n.tr("Waning gibbous") : a < 0.78 ? I18n.tr("Last quarter") : I18n.tr("Waning crescent") }
}
