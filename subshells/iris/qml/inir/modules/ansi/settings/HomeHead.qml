import QtQuick
import inir.services
import inir.modules.common
import inir.modules.ansi.modules
import inir.modules.ansi.style

// Who sits here: a face or a drawing, a word as tall as the wall, the day, and a line that is never quite the same.
Item {
    id: root

    required property var host
    readonly property var opts: Config.options?.ansi?.home
    readonly property int rows: Tui.rows(root.height)
    readonly property int cols: Tui.cols(root.width)
    readonly property bool tall: root.rows >= 12

    // ── What is tall ────────────────────────────────────────────────────
    readonly property string name: SystemInfo.displayName || SystemInfo.username
    readonly property string kind: ["time", "host", "words"].includes(root.opts?.big) ? root.opts.big : "name"
    readonly property string word: root.kind === "time" ? DateTime.time : root.kind === "host" ? SystemInfo.hostname : root.kind === "words" ? String(root.opts?.words ?? "").trim() || root.name : root.name
    // The whole of it, or its first word when it does not fit: a letter is four cells or six, and its space.
    readonly property string built: {
        const plain = root.word.normalize("NFD").replace(/[\u0300-\u036f]/g, "")
        return [plain, plain.split(" ")[0]].find(word => /^[A-Za-z0-9 .:%-]+$/.test(word) && word.length * 5 <= root.cols - root.nameCol - 4) ?? ""
    }

    // ── What stands beside it ───────────────────────────────────────────
    readonly property string face: String(root.opts?.face ?? "you")
    readonly property bool drawn: root.face !== "you" && root.face !== "none"
    readonly property real grain: root.rows >= 12 ? 1.5 : root.rows >= 9 ? 1 : 0.5
    readonly property int faceCols: root.drawn ? 16 * root.grain : Math.round((root.rows - 3) * Tui.ch / Tui.cw)
    readonly property int nameCol: root.face === "none" ? 2 : root.faceCols + 5
    property int at: 0

    // ── What is said ────────────────────────────────────────────────────
    readonly property date now: DateTime.clock.date
    readonly property string today: [Tui.say(Translation.locale.toString(root.now, "dddd d MMMM"))]
        .concat(Weather.enabled && !String(Weather.data?.temp ?? "--").startsWith("--") ? [Weather.data.temp, Tui.say(Weather.describeWeather(Weather.data?.wCode, Weather.isNightNow()))] : [])
        .concat(Diary.on(root.now).slice(0, 1).map(event => event.title)).filter(part => String(part).length > 0).join(" · ")
    readonly property string line: root.opts?.line === "none" ? "" : root.opts?.line === "own" ? String(root.opts?.lineOwn ?? "") : root.message
    // The message of the day, as every system has one: what is true today, one of them a day.
    readonly property int changed: root.host.changed().reduce((sum, group) => sum + group.rows.length, 0)
    readonly property string message: {
        const hour = root.now.getHours()
        if (hour < 5) return Translation.tr("It is %1. Nothing you set up now will look good tomorrow.").arg(DateTime.time)
        const day = Math.round((new Date(root.now.getFullYear(), root.now.getMonth(), root.now.getDate()) - new Date(root.now.getFullYear(), 0, 1)) / 86400000)
        const left = Math.round((new Date(root.now.getFullYear() + 1, 0, 1) - new Date(root.now.getFullYear(), root.now.getMonth(), root.now.getDate())) / 86400000) - 1
        if (left <= 7) return Translation.tr("Days left this year: %1. Dotfiles finished: 0.").arg(left)
        const said = [Translation.tr("Nobody reads this line. Thanks for being the exception.")]
        if (DateTime.uptimeDays >= 7) said.push(Translation.tr("Days without a restart: %1. The updates are waiting, and they keep count.").arg(DateTime.uptimeDays))
        if (root.changed === 0) said.push(Translation.tr("You have not touched a single option. Perfect taste, or you have not looked yet."))
        if (root.changed >= 30) said.push(Translation.tr("Options you made yours: %1. We only hold the desktop up by now.").arg(root.changed))
        return said[day % said.length]
    }
    property real written: 0
    NumberAnimation on written { from: 0; to: 1; duration: Tui.motion > 0 ? 900 : 0 }

    Cover { anchors.fill: parent; visible: root.opts?.wallpaper ?? true }
    Item {
        id: beside
        visible: root.face !== "none"
        x: Tui.cw * 2
        y: Tui.ch
        width: root.faceCols * Tui.cw
        height: (root.rows - 3) * Tui.ch
        TPicture {
            id: portrait
            visible: root.face === "you" && portrait.ready
            anchors.fill: parent
            source: root.face === "you" ? Directories.avatarSourceAt(root.at) : ""
            grain: 0.5
            // A face stays a face: shades and letters are too coarse for one this small.
            kind: ["shades", "letters"].includes(Tui.pictures) ? "halves" : Tui.pictures
            onFailedChanged: if (portrait.failed && root.at + 1 < Directories.userAvatarPaths.length) next.restart()
            Timer { id: next; interval: 0; onTriggered: root.at++ }
        }
        // Nobody left a picture: the letter they start with takes its place.
        TBig {
            visible: root.face === "you" && !portrait.ready && root.built.length > 0
            anchors.centerIn: parent
            text: root.built.charAt(0)
            tone: Tui.line
            size: fit(beside.width, beside.height)
        }
        TSprite { visible: root.drawn; name: root.drawn ? root.face : ""; grain: root.grain }
    }
    Column {
        x: root.nameCol * Tui.cw
        y: Tui.ch * (root.tall ? 2 : 1)
        width: parent.width - x - Tui.cw * 2
        // Whoever is not written tall is greeted by name.
        TText { width: parent.width; say: Tui.say(DateTime.greeting) + (root.kind === "name" ? "" : ", " + root.name); color: Tui.fg }
        Item { width: 1; height: Math.round(Tui.ch / 2); visible: root.tall }
        TBig {
            visible: root.built.length > 0
            text: root.built
            size: Math.min(root.tall ? 2 : 1, fit((root.cols - root.nameCol - 4) * Tui.cw, Tui.ch * 6))
        }
        TText { visible: root.built.length === 0; width: parent.width; say: root.word; font.bold: true; color: Tui.accent }
        Item { width: 1; height: Math.round(Tui.ch / 2) }
        TText { width: parent.width; say: root.today; color: Tui.soft }
        Item {
            visible: root.rows > 7 && root.line.length > 0
            width: parent.width
            height: motd.height
            TText { say: "$"; color: Tui.accent; font.bold: true }
            TText {
                id: motd
                x: Tui.cw * 2
                width: parent.width - x - Tui.cw
                wrapMode: Text.WordWrap
                maximumLineCount: 2
                say: root.line.slice(0, Math.round(root.line.length * root.written))
                color: Tui.fg
            }
            TCursor { visible: motd.lines === 1; x: motd.x + motd.contentWidth; y: Math.round((Tui.ch - height) / 2) }
        }
    }
}
