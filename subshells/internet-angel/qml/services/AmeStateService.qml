/* SPDX-License-Identifier: GPL-3.0-only */
pragma Singleton
import QtQuick
import Quickshell

QtObject {
    id: ame

    // Character mood & companion stats (blended with real system activity!)
    property int affection: 68
    property int stress: 12
    property int darkness: 18
    property int petCount: 0
    property int _pokeBurst: 0

    // Override animation during interactive reaction
    property string reactionAnim: ""
    property bool heartBurstVisible: false

    // Pien Cat speech bubble text
    property string pienTip: "welcome back, p-chan! click ame on the webcam or send a sticker in JINE~"
    property bool pienSpeaking: true

    // Time of day period ("noon" | "evening" | "night")
    property string timePeriod: "noon"
    property string clockTime: "12:00"
    property string clockDate: "December 22, 2026"
    property string clockDayShort: "Tue"

    // Exact frame counts for our curated real sprites in qml/assets/ame/ & qml/assets/cho/
    readonly property var ameFrames: ({
        "idle_normal": 11,
        "idle_happy": 9,
        "idle_anxiety": 6,
        "idle_iraira": 4,
        "positive": 13,
        "smile": 3,
        "henoji": 2,
        "headphone": 3,
        "sleep": 9,
        "game": 3,
        "handspinner": 3,
        "comic": 2,
        "nail": 5,
        "talk": 5
    })

    readonly property var choFrames: ({
        "akaruku": 2,
        "angel": 2,
        "kawaiku": 3,
        "hera": 5,
        "otaku": 6,
        "sleepy": 4
    })

    // Iconic JINE stickers (8 classic stickers matching NSO UI)
    readonly property var stickers: [
        { key: "ok", label: "OK", reply: "okie!! i knew i could count on u p-chan", anim: "smile" },
        { key: "aseru", label: "OMG", reply: "RIGHT?! literally losing my mind rn", anim: "talk" },
        { key: "pien", label: ":(", reply: "aww don't be sad p-chan... come hang out w/ me", anim: "idle_happy" },
        { key: "waritodoudemoii", label: "IDC", reply: "HMPH. meanie. don't ignore me >:(", anim: "henoji" },
        { key: "gomen", label: "Sorry", reply: "fine... i forgive u. ONLY because it's u", anim: "idle_normal" },
        { key: "bujishibou", label: "IM DED", reply: "NOOO DON'T DIE WHO'S GONNA MANAGE MY DESKTOP", anim: "idle_anxiety" },
        { key: "love", label: "LOVE", reply: "hehehe love u forever too p-chan!! ♡♡♡", anim: "positive" },
        { key: "sorena", label: "THIS.", reply: "SO TRUE!! finally someone with taste", anim: "smile" }
    ]

    property var jineMessages: [
        { sender: "date", text: "Today", sticker: "", time: "" },
        { sender: "ame", text: "welcome back to Windose 20, p-chan!", sticker: "", time: "now" },
        { sender: "ame", text: "thanks for setting up my desktop!! what r we doing today?", sticker: "", time: "now" }
    ]

    // Interactive clickable reply choices (exact Ref Image 4 mechanic!)
    property var activeChoices: [
        { label: "P! P-P-P-chan! ♡", reply: "hehehe~ u said the thing!! affection UP ♡♡♡", anim: "positive", aff: 4, str: -2, mode: "" },
        { label: "let's vibe & work", reply: "okie!! i'll chill on the webcam and cheer u on~", anim: "smile", aff: 2, str: -1, mode: "" },
        { label: "go live as KAngel! †", reply: "†BLESS† switching to OMGkawaiiAngel mode rn!!", anim: "kawaiku", aff: 3, str: 2, mode: "kangel" }
    ]
    property int _promptCursor: 0

    readonly property var _conversationPrompts: [
        {
            ask: "p-chan... be honest. am i ur #1 internet angel forever?",
            choices: [
                { label: "forever & ever!! ♡", reply: "YAY!! screenshot taken, legally binding now ♡", anim: "positive", aff: 5, str: -3, mode: "" },
                { label: "only if u behave", reply: "ehhh?! i ALWAYS behave!! mostly!! >:(", anim: "henoji", aff: 1, str: 2, mode: "" },
                { label: "†BLESS† always", reply: "†昇天† best producer in the universe!!", anim: "smile", aff: 4, str: -2, mode: "" }
            ]
        },
        {
            ask: "my brain is melting staring at the monitor... what should we do?",
            choices: [
                { label: "put on headphones ♪", reply: "ooo good idea~ vibing to ur playlist rn ♪", anim: "headphone", aff: 3, str: -4, mode: "" },
                { label: "play games!!", reply: "YES!! no productivity, only gaming!!", anim: "game", aff: 2, str: -3, mode: "" },
                { label: "spin handspinner", reply: "whirrrrrr... brain empty, only spinner...", anim: "handspinner", aff: 1, str: -5, mode: "" }
            ]
        },
        {
            ask: "wait... how's my desktop looking rn? do u like the vibe?",
            choices: [
                { label: "literally peak Windose", reply: "right?! peak internet aesthetics 2026 ♡", anim: "idle_happy", aff: 4, str: -2, mode: "" },
                { label: "try KAngel stream!", reply: "say less!! hair done, halo on, †BLESS†", anim: "angel", aff: 3, str: 1, mode: "kangel" },
                { label: "back to Ame-chan", reply: "phew... comfy room mode is way better anyway", anim: "idle_normal", aff: 2, str: -3, mode: "ame" }
            ]
        },
        {
            ask: "i'm bored... pat my head or send me a sticker!!",
            choices: [
                { label: "*headpats ame*", reply: "ehehehe~ ok i'm happy again ♡", anim: "positive", aff: 5, str: -4, mode: "" },
                { label: "read a comic w/ me", reply: "ooh okay! don't turn the page too fast tho", anim: "comic", aff: 3, str: -3, mode: "" },
                { label: "go paint ur nails", reply: "fine!! gonna make them extra cute for u", anim: "nail", aff: 2, str: -2, mode: "" }
            ]
        },
        {
            ask: "p-chan... are u drinking water and taking breaks?",
            choices: [
                { label: "just drank some!", reply: "good!! hydrated p-chan = happy ame ♡", anim: "smile", aff: 3, str: -2, mode: "" },
                { label: "running on caffeine", reply: "NOOO don't overdose on energy drinks!!", anim: "idle_anxiety", aff: 1, str: 3, mode: "" },
                { label: "sleepy rn...", reply: "same... let's both nap for 5 mins (5 hours)", anim: "sleep", aff: 2, str: -4, mode: "" }
            ]
        }
    ]

    function startNewPrompt() {
        var p = _conversationPrompts[_promptCursor % _conversationPrompts.length];
        _promptCursor += 1;
        pushJineMessage("ame", p.ask, "");
        activeChoices = p.choices;
        triggerReaction("talk", 2200);
    }

    function pickChoice(choiceObj) {
        if (!choiceObj) return;
        activeChoices = [];
        pushJineMessage("user", choiceObj.label, "");
        affection = Math.max(0, Math.min(100, affection + (choiceObj.aff || 0)));
        stress = Math.max(0, Math.min(100, stress + (choiceObj.str || 0)));
        if (choiceObj.mode === "kangel" && Settings.ameMode !== "kangel") {
            Settings.ameMode = "kangel";
            if (Settings.ameRoom === "bg_stream") Settings.ameRoom = "bg_stream_angel_lv3";
        } else if (choiceObj.mode === "ame" && Settings.ameMode !== "ame") {
            Settings.ameMode = "ame";
            if (Settings.ameRoom.indexOf("angel") !== -1) Settings.ameRoom = "bg_stream";
        }
        if ((choiceObj.aff || 0) >= 4) {
            heartBurstVisible = true;
            _heartTimer.restart();
        }
        triggerReaction(choiceObj.anim || "smile", 3400);
        _replyTarget = choiceObj.reply || "hehe~";
        _replyTimer.restart();
    }

    function performActivity(act) {
        activeChoices = [];
        if (act === "pat") {
            patAme();
            return;
        }
        if (act === "prompt") {
            startNewPrompt();
            return;
        }
        if (act === "kangel") {
            toggleCharacterMode();
            return;
        }
        if (act === "music") {
            var track = MediaService.hasPlayer ? ("\"" + MediaService.title + "\"") : "some lo-fi beats";
            pushJineMessage("user", "let's listen to music ♪", "");
            triggerReaction(isKAngel ? "kawaiku" : "headphone", 5000);
            stress = Math.max(0, stress - 3);
            affection = Math.min(100, affection + 2);
            _replyTarget = "oooh putting on headphones for " + track + "!! ♪";
            _replyTimer.restart();
        } else if (act === "game") {
            pushJineMessage("user", "let's play a game!", "");
            triggerReaction(isKAngel ? "otaku" : "game", 5000);
            stress = Math.max(0, stress - 2);
            _replyTarget = "bet!! watch me carry us on this desktop 🎮";
            _replyTimer.restart();
        } else if (act === "comic") {
            pushJineMessage("user", "chill & read comics", "");
            triggerReaction(isKAngel ? "akaruku" : "comic", 5000);
            stress = Math.max(0, stress - 4);
            _replyTarget = "comfy manga break!! don't spoil the ending ok";
            _replyTimer.restart();
        } else if (act === "fidget") {
            pushJineMessage("user", "*hands fidget spinner*", "");
            triggerReaction(isKAngel ? "akaruku" : "handspinner", 4500);
            stress = Math.max(0, stress - 5);
            _replyTarget = "zoooooom... ok this actually helps my stress lol";
            _replyTimer.restart();
        }
    }

    // Auto-selected ambient animation driven by real desktop activity
    readonly property string autoAnimKey: {
        if (Settings.ameMode === "kangel") {
            if (SystemStats.cpuPercent >= 75) return "hera";
            if (MediaService.isPlaying) return "kawaiku";
            if (timePeriod === "night") return "sleepy";
            return "angel";
        }
        if (SystemStats.cpuPercent >= 75) return "idle_anxiety";
        if (MediaService.isPlaying) return "headphone";
        if (timePeriod === "night") return "sleep";
        if (affection >= 85) return "idle_happy";
        return "idle_normal";
    }

    readonly property string activeAnimKey: reactionAnim.length > 0 ? reactionAnim : autoAnimKey
    readonly property string friendlyMood: {
        var map = {
            "idle_normal": "Calm",
            "idle_happy": "Happy",
            "idle_anxiety": "Stressed",
            "idle_iraira": "Annoyed",
            "positive": "Happy! ♡",
            "smile": "Smiling",
            "henoji": "Pouting",
            "headphone": "Vibing ♪",
            "sleep": "Sleepy",
            "game": "Gaming",
            "handspinner": "Fidgeting",
            "comic": "Reading",
            "nail": "Chilling",
            "talk": "Chatting",
            "akaruku": "Cheerful †",
            "angel": "Streaming †",
            "kawaiku": "Cute! ♡",
            "hera": "Overloaded!",
            "otaku": "Hyped!",
            "sleepy": "Sleepy †"
        };
        return map[activeAnimKey] || "Online";
    }
    readonly property int chatMessageCount: {
        var c = 0;
        for (var i = 0; i < jineMessages.length; ++i) {
            if (jineMessages[i] && jineMessages[i].sender !== "date") c += 1;
        }
        return c;
    }
    readonly property bool isKAngel: Settings.ameMode === "kangel"
    readonly property string activeFolderUrl: {
        if (isKAngel) {
            var ck = choFrames[activeAnimKey] ? activeAnimKey : "angel";
            return Qt.resolvedUrl("../assets/cho/" + ck);
        }
        var ak = ameFrames[activeAnimKey] ? activeAnimKey : "idle_normal";
        return Qt.resolvedUrl("../assets/ame/" + ak);
    }
    readonly property int activeFrameCount: {
        if (isKAngel) return choFrames[activeAnimKey] || choFrames["angel"] || 2;
        return ameFrames[activeAnimKey] || ameFrames["idle_normal"] || 11;
    }

    readonly property url watchIconUrl: {
        if (timePeriod === "evening") return Qt.resolvedUrl("../assets/icons/icon_watch_evening.png");
        if (timePeriod === "night") return Qt.resolvedUrl("../assets/icons/icon_watch_night.png");
        return Qt.resolvedUrl("../assets/icons/icon_watch_noon.png");
    }

    readonly property url roomUrl: Qt.resolvedUrl("../assets/backgrounds/" + Settings.ameRoom + ".png")

    function _nowStamp() {
        var d = new Date();
        var h = d.getHours();
        var m = d.getMinutes();
        return (h < 10 ? "0" : "") + h + ":" + (m < 10 ? "0" : "") + m;
    }

    function pushJineMessage(sender, text, stickerKey) {
        var list = jineMessages.slice(0);
        list.push({
            sender: sender,
            text: text || "",
            sticker: stickerKey || "",
            time: _nowStamp()
        });
        while (list.length > 36) list.shift();
        jineMessages = list;
    }

    function triggerReaction(animKey, durationMs) {
        if (isKAngel) {
            reactionAnim = choFrames[animKey] ? animKey : "kawaiku";
        } else {
            reactionAnim = ameFrames[animKey] ? animKey : "positive";
        }
        _reactionTimer.interval = durationMs || 2600;
        _reactionTimer.restart();
    }

    function patAme() {
        petCount += 1;
        _pokeBurst += 1;
        _pokeResetTimer.restart();

        if (_pokeBurst >= 5) {
            stress = Math.min(100, stress + 4);
            triggerReaction(isKAngel ? "hera" : "idle_iraira", 2400);
            pienTip = "whoa easy there p-chan! ame is getting overstimulated!!";
            pienSpeaking = true;
            pushJineMessage("ame", "hey!! stop poking my screen so much!! >:(", "");
            return;
        }

        affection = Math.min(100, affection + 2);
        stress = Math.max(0, stress - 2);
        heartBurstVisible = true;
        _heartTimer.restart();

        var lines = [
            "hehe~ patting me through the monitor, p-chan?",
            "don't stop... i need validation rn ♡",
            "ok fine maybe working on linux isn't so bad w/ u",
            "BLESS! †昇天† affection up!!"
        ];
        triggerReaction(isKAngel ? "kawaiku" : "positive", 2800);
        pienTip = lines[petCount % lines.length];
        pienSpeaking = true;
        if (petCount % 2 === 1) {
            pushJineMessage("ame", lines[petCount % lines.length], "");
        }
    }

    function sendSticker(stickerObj) {
        if (!stickerObj) return;
        pushJineMessage("user", "", stickerObj.key);
        if (stickerObj.key === "love" || stickerObj.key === "ok" || stickerObj.key === "sorena") {
            affection = Math.min(100, affection + 3);
            stress = Math.max(0, stress - 2);
        } else if (stickerObj.key === "waritodoudemoii") {
            affection = Math.max(0, affection - 2);
            stress = Math.min(100, stress + 5);
        }
        triggerReaction(isKAngel ? "kawaiku" : stickerObj.anim, 2600);
        _replyTarget = stickerObj.reply;
        _replyTimer.restart();
    }

    function sendUserText(txt) {
        var clean = String(txt || "").trim();
        if (clean.length === 0) return;
        activeChoices = [];
        pushJineMessage("user", clean, "");
        var lower = clean.toLowerCase();
        var reply = "oooh really?? tell me more p-chan!!";
        var anim = "talk";
        if (lower.indexOf("love") !== -1 || lower.indexOf("cute") !== -1 || lower.indexOf("angel") !== -1 || lower.indexOf("♡") !== -1) {
            reply = "ehehehe stoppp ur making me blush ♡♡♡";
            anim = "positive";
            affection = Math.min(100, affection + 4);
            heartBurstVisible = true;
            _heartTimer.restart();
        } else if (lower.indexOf("hi") === 0 || lower.indexOf("hey") === 0 || lower.indexOf("hello") !== -1 || lower.indexOf("yo") === 0) {
            reply = "hiii p-chan!! i was literally waiting for u to message me~";
            anim = "smile";
        } else if (lower.indexOf("music") !== -1 || lower.indexOf("song") !== -1 || lower.indexOf("listen") !== -1) {
            reply = MediaService.hasPlayer
                ? ("oooh \"" + MediaService.title + "\" goes so hard!! ♪")
                : "put on a banger!! i'll put my headphones on ♪";
            anim = "headphone";
        } else if (lower.indexOf("sleep") !== -1 || lower.indexOf("tired") !== -1 || lower.indexOf("gn") !== -1) {
            reply = "go get some rest p-chan!! don't pull an all-nighter without me";
            anim = "sleep";
        } else if (lower.indexOf("stream") !== -1 || lower.indexOf("kangel") !== -1 || lower.indexOf("bless") !== -1) {
            reply = "†BLESS† ready to go live whenever u toggle KAngel mode!";
            anim = isKAngel ? "angel" : "smile";
        } else if (lower.indexOf("game") !== -1 || lower.indexOf("play") !== -1) {
            reply = "yesss let's game!! i'll backseat u from the webcam 🎮";
            anim = "game";
        } else if (lower.indexOf("cpu") !== -1 || lower.indexOf("lag") !== -1 || lower.indexOf("work") !== -1 || lower.indexOf("code") !== -1) {
            reply = "cpu is at " + SystemStats.cpuPercent + "% rn — don't overwork urself (or the pc)!!";
            anim = SystemStats.cpuPercent > 65 ? "idle_anxiety" : "talk";
        } else if (lower.indexOf("pat") !== -1 || lower.indexOf("hug") !== -1) {
            reply = "hehehe~ more headpats pls p-chan ♡";
            anim = "positive";
            affection = Math.min(100, affection + 3);
            heartBurstVisible = true;
            _heartTimer.restart();
        } else if (lower.indexOf("sad") !== -1 || lower.indexOf("stress") !== -1 || lower.indexOf("bad") !== -1) {
            reply = "aww nooo... come sit w/ me, everything's gonna be okay p-chan ♡";
            anim = "idle_happy";
        } else if (lower.indexOf("pien") !== -1 || lower.indexOf("cat") !== -1) {
            reply = "pien cat is watching over us from the corner!! 🥺";
            anim = "smile";
        } else if (lower.indexOf("linux") !== -1 || lower.indexOf("ryoku") !== -1 || lower.indexOf("windose") !== -1) {
            reply = "Windose 20 on Wayland is peak civilization †BLESS†";
            anim = "idle_happy";
        }
        triggerReaction(anim, 3200);
        _replyTarget = reply;
        _replyTimer.restart();
    }

    function cycleRoom() {
        var rooms = ["bg_stream", "bg_stream_angel_lv1", "bg_stream_angel_lv3", "bg_stream_angel_lv5", "bg_stream_horror"];
        var idx = rooms.indexOf(Settings.ameRoom);
        Settings.ameRoom = rooms[(idx + 1) % rooms.length];
    }

    function toggleCharacterMode() {
        Settings.ameMode = Settings.ameMode === "ame" ? "kangel" : "ame";
        if (Settings.ameMode === "kangel" && Settings.ameRoom === "bg_stream") {
            Settings.ameRoom = "bg_stream_angel_lv3";
        } else if (Settings.ameMode === "ame" && Settings.ameRoom.indexOf("angel") !== -1) {
            Settings.ameRoom = "bg_stream";
        }
        pushJineMessage("ame", Settings.ameMode === "kangel"
            ? "†BLESS† KAngel has entered the desktop!!"
            : "phew... makeup off. back to regular Ame-chan mode.", "");
    }

    function _updateClock() {
        var d = new Date();
        var h = d.getHours();
        var m = d.getMinutes();
        clockTime = (h < 10 ? "0" : "") + h + ":" + (m < 10 ? "0" : "") + m;
        var months = ["January", "February", "March", "April", "May", "June",
                      "July", "August", "September", "October", "November", "December"];
        var days = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"];
        clockDate = months[d.getMonth()] + " " + d.getDate() + ", " + d.getFullYear();
        clockDayShort = days[d.getDay()];
        if (h >= 6 && h < 17) timePeriod = "noon";
        else if (h >= 17 && h < 21) timePeriod = "evening";
        else timePeriod = "night";
    }

    property string _replyTarget: ""

    readonly property SystemClock _sysClock: SystemClock {
        precision: SystemClock.Minutes
        onDateChanged: ame._updateClock()
    }

    Component.onCompleted: _updateClock()

    readonly property Timer _reactionTimer: Timer {
        interval: 2600
        repeat: false
        onTriggered: ame.reactionAnim = ""
    }

    readonly property Timer _heartTimer: Timer {
        interval: 1200
        repeat: false
        onTriggered: ame.heartBurstVisible = false
    }

    readonly property Timer _pokeResetTimer: Timer {
        interval: 5000
        repeat: false
        onTriggered: ame._pokeBurst = 0
    }

    readonly property Timer _replyTimer: Timer {
        interval: 550
        repeat: false
        onTriggered: {
            if (ame._replyTarget.length > 0) {
                ame.pushJineMessage("ame", ame._replyTarget, "");
                ame._replyTarget = "";
            }
        }
    }

    readonly property Connections _notifBridge: Connections {
        target: NotificationService
        function onNotificationArrived(appName, summary, body) {
            var line = "[" + appName + "] " + summary + (body ? (" — " + body) : "");
            ame.pushJineMessage("notif", line, "");
            ame.pienTip = "new ping from " + appName + ": " + summary;
            ame.pienSpeaking = true;
        }
    }
}
