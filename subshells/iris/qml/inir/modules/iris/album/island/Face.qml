pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.common.functions
import inir.modules.iris.style
import inir.modules.iris.components
import inir.modules.iris.bar.island
import inir.modules.iris.album.kit

// Album's Island at rest: a now playing plate. Whatever the desktop is doing is its track (a picture, a name, what goes
// under it) and the time closes the row, large, always in the same place. With nothing on, the day is the track.
// A new subject rolls in under the last; the plate itself never changes what it is made of.
IslandFace {
    id: root

    // The engine keeps the grown notice and a held drop; everything else is a track.
    modes: ["idle", "clock", "media", "record", "timer", "task", "mic", "camera", "event", "feedback"]
    readonly property string mode: root.island?.compactMode ?? "idle"
    readonly property real lead: Math.round((root.h - root.tile) / 2)
    readonly property real tile: Math.round(root.h * (root.stacks ? 0.7 : 0.62))
    readonly property real tail: Math.round(16 * root.d)
    readonly property real gap: Math.round(10 * root.d)
    readonly property string clockStyle: root.island?.clockStyle ?? "dateTime"
    readonly property bool resting: root.mode === "idle" || root.mode === "clock"
    readonly property bool level: root.mode === "feedback"
    readonly property bool bareClock: root.resting && root.clockStyle === "time"
    readonly property bool timed: !root.level && root.mode !== "event"
    // The cover the page's own cover flies from.
    readonly property Item cover: root.mode !== "media" ? null : root.upright ? column.cover : strip.now.plate

    readonly property real wordsRoom: Math.round((root.mode === "event" ? 230 : 156) * root.d)
    readonly property real subjectWidth: root.level ? Math.round(230 * root.d) : root.bareClock ? 0 : root.lead + root.tile + root.gap + strip.now.wordsWidth
    readonly property real clockWidth: root.timed ? clock.implicitWidth + (root.bareClock ? root.tail : root.gap + Math.round(6 * root.d)) : 0
    // The engine adds its own breathing round a face; this one lays its own ends.
    contentWidth: root.upright ? column.implicitHeight + 2 * root.lead - Math.round(29 * root.d * (root.island?.breathing ?? 1))
        : root.subjectWidth + root.clockWidth + root.tail
        - Math.round(29 * root.d * (root.island?.breathing ?? 1))

    readonly property string temp: String(Weather.data?.temp ?? "")
    readonly property bool hasWeather: Weather.enabled && !(root.island?.weatherBeside ?? false) && root.temp.length > 0 && !root.temp.startsWith("--")
    // Written as the bar's weather writes it.
    readonly property string degrees: root.hasWeather ? Math.round(parseFloat(root.temp.replace(",", "."))) + "°" : root.temp
    readonly property var subject: {
        const it = root.island
        switch (root.mode) {
        case "media": return { key: "song:" + (it?.title ?? ""), art: MediaArtwork.displaySource, glyph: "music_note", song: true,
            name: StringUtils.cleanMusicTitle(it?.title ?? ""), detail: String(MprisController.artistOf(it?.player) ?? ""), share: it?.trackProgress ?? 0 }
        case "record": return { key: "record", glyph: "radio_button_checked", tint: IrisStyle.danger, name: Translation.tr("Recording"),
            detail: it?.clockText(RecorderStatus.elapsedSeconds) ?? "", share: -1 }
        case "timer": return { key: "timer", glyph: it?.timerPaused ? "pause" : it?.timerGlyph ?? "timer", live: true, name: it?.clockText(it?.timerSeconds ?? 0) ?? "",
            detail: it?.timerLabel ?? "", share: it?.timerKind === "stopwatch" ? -1 : it?.timerProgress ?? 0 }
        case "task": return { key: "task:" + (it?.task?.title ?? ""), glyph: String(it?.task?.glyph ?? "bolt"), live: true, name: String(it?.task?.title ?? ""),
            detail: Number(it?.task?.progress ?? -1) >= 0 ? (it?.percentOf(it?.task) ?? "") + "%" : it?.elapsedOf(it?.task) ?? "", share: Number(it?.task?.progress ?? -1) }
        case "mic": return { key: "mic", glyph: "call", tint: IrisStyle.success, name: it?.micApp || Translation.tr("Microphone"), detail: it?.micElapsed ?? "", share: -1 }
        case "camera": return { key: "camera", glyph: "videocam", tint: IrisStyle.success, name: Translation.tr("Camera"), detail: it?.micApp ?? "", share: -1 }
        case "event": {
            const event = it?.event ?? ({})
            const picture = String(event.image ?? "")
            const alarm = event.failed || Qt.colorEqual(event.tint ?? "transparent", IrisStyle.danger) || Qt.colorEqual(event.tint ?? "transparent", IrisStyle.warning)
            return { key: "event:" + event.title + event.kind, art: picture, glyph: String(event.icon ?? "notifications"), live: true,
                tint: alarm ? event.tint : "transparent", name: String(event.title ?? ""), share: Number(event.value ?? -1),
                // A level is read in figures; an event coming or a job ending only fills.
                detail: Number(event.value ?? -1) >= 0 && !["soon", "kept", "done"].includes(String(event.kind ?? ""))
                    ? [String(event.detail ?? ""), Math.round(event.value * 100) + "%"].filter(part => part.length > 0).join(" · ") : String(event.detail ?? "") }
        }
        default: {
            const said = DateTime.clock.date.toLocaleDateString(Translation.locale, "dddd d")
            const day = said.charAt(0).toUpperCase() + said.slice(1)
            return { key: "day", brief: root.hasWeather ? root.degrees : root.weekday, glyph: root.hasWeather ? Icons.getWeatherIcon(Weather.data?.wCode, Weather.isNightNow()) ?? "partly_cloudy_day" : "today",
                name: root.clockStyle === "weather" ? root.degrees : day,
                detail: !root.hasWeather ? DateTime.clock.date.toLocaleDateString(Translation.locale, "MMMM") : root.clockStyle === "weather" ? day : Weather.withRain(root.degrees, true), share: -1 }
        }
        }
    }

    // One track: its picture and its two lines. Held as it was while the next one takes its place.
    component Track: Item {
        id: track
        property bool current: false
        property var said: ({})
        readonly property Item plate: picture
        readonly property real wordsWidth: Math.min(root.wordsRoom, Math.max(name.implicitWidth, root.stacks ? detail.implicitWidth : 0))
        Binding on said { when: track.current; value: root.subject; restoreMode: Binding.RestoreNone }
        width: strip.width
        height: strip.height
        opacity: track.current && !root.level && !root.bareClock ? 1 : 0
        visible: opacity > 0
        transform: Translate {
            y: track.current ? 0 : Math.round(-10 * root.d)
            Behavior on y { enabled: !track.current; NumberAnimation { duration: IrisStyle.duration(220); easing.type: Easing.InCubic } }
        }
        Behavior on opacity { NumberAnimation { duration: IrisStyle.duration(track.current ? 260 : 150); easing.type: Easing.OutQuad } }
        AlbumPlate {
            id: picture
            x: root.lead
            anchors.verticalCenter: parent.verticalCenter
            width: root.tile
            height: root.tile
            share: 0.5
            source: String(track.said?.art ?? "")
            glyph: String(track.said?.glyph ?? "")
            live: track.said?.live ?? false
            tint: track.said?.tint ?? "transparent"
            opacity: track.said?.song && root.island?.coverFlightItem?.hides(picture) ? 0 : 1
            // A pause sets the record back a step, as Music does.
            scale: track.said?.song && !(root.island?.playing ?? false) ? 0.84 : 1
            Behavior on scale { NumberAnimation { duration: IrisStyle.duration(420); easing.type: Easing.OutBack } }
        }
        Column {
            x: root.lead + root.tile + root.gap
            anchors.verticalCenter: parent.verticalCenter
            width: Math.ceil(track.wordsWidth)
            AlbumWords { id: name; width: parent.width; text: String(track.said?.name ?? ""); font.features: ({ "tnum": 1 }) }
            AlbumWords { id: detail; visible: root.stacks && text.length > 0; width: parent.width; voice: "detail"; text: String(track.said?.detail ?? ""); font.features: ({ "tnum": 1 }) }
        }
    }
    Upright {
        id: column
        visible: root.upright
        anchors.horizontalCenter: parent.horizontalCenter
        y: root.bareClock ? Math.round((root.height - height) / 2) : root.lead
        island: root.island
        subject: root.subject
        mode: root.mode
        tile: root.h - 2 * root.lead
    }

    Item {
        id: strip
        visible: !root.upright
        property bool second: false
        property string key: ""
        readonly property Track now: strip.second ? b : a
        width: root.width
        height: root.height
        readonly property string asked: String(root.subject?.key ?? "")
        onAskedChanged: if (strip.key !== strip.asked) { strip.key = strip.asked; strip.second = !strip.second }
        Track { id: a; current: !strip.second }
        Track { id: b; current: strip.second }
    }

    // How far a song, a timer or a job has gone: a hair along the foot, from corner to corner of the body, under the
    // pieces it carries too.
    Rectangle {
        id: hair
        readonly property real share: Number(root.subject?.share ?? -1)
        readonly property real carried: root.island?.barPieceReserve ?? 0
        x: Math.round(root.h * 0.34) - ((root.island?.piecesAtStart ?? false) ? hair.carried : 0)
        y: root.height - height
        height: Math.max(2, Math.round(2 * root.d))
        width: root.width + hair.carried - 2 * Math.round(root.h * 0.34)
        radius: height / 2
        color: IrisStyle.fillHover
        Rectangle {
            width: Math.round(parent.width * Math.max(0, Math.min(1, hair.share)))
            height: parent.height
            radius: height / 2
            color: IrisStyle.accent
        }
        opacity: share > 0 && !root.upright && !root.level && !root.resting ? 1 : 0
        visible: opacity > 0
        Behavior on opacity { NumberAnimation { duration: IrisStyle.duration(200); easing.type: Easing.OutQuad } }
    }

    AlbumGauge {
        anchors.fill: parent
        tail: root.tail
        glyph: root.island?.feedbackIcon ?? "volume_up"
        muted: root.island?.feedbackMuted ?? false
        value: root.island?.feedbackValue ?? 0
        figured: root.island?.levelFigure ?? true
        opacity: root.level ? 1 : 0
        visible: opacity > 0
        Behavior on opacity { NumberAnimation { duration: IrisStyle.duration(160); easing.type: Easing.OutQuad } }
    }

    Row {
        id: clock
        anchors.right: parent.right
        anchors.rightMargin: root.tail
        anchors.verticalCenter: parent.verticalCenter
        spacing: Math.round(8 * root.d)
        opacity: root.timed && !root.upright ? 1 : 0
        visible: opacity > 0
        Behavior on opacity { NumberAnimation { duration: IrisStyle.duration(160); easing.type: Easing.OutQuad } }
        PrivacyMarks { anchors.verticalCenter: parent.verticalCenter; spelled: false }
        AlbumMusic {
            anchors.verticalCenter: parent.verticalCenter
            visible: root.mode === "media"
            playing: root.island?.playing ?? false
        }
        IrisText {
            id: time
            readonly property real scaled: Math.max(0.8, Math.min(1.6, root.island?.clockScale ?? 1))
            anchors.verticalCenter: parent.verticalCenter
            text: DateTime.timeDisplay
            font.family: IrisStyle.fontTitle
            font.pixelSize: Math.round(IrisStyle.typeDotS * time.scaled)
            font.weight: IrisStyle.weight(Font.Bold)
            font.features: ({ "tnum": 1 })
        }
    }
}
