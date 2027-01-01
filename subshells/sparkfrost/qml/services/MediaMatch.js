.pragma library

// Pairing a program's sound (a PipeWire stream) with its media player
// (MPRIS), and reading what a player says about where its track comes from.
// Pure functions, so the pairing can be tested on its own.

// One name per program, whatever its parts call it.
const aliases = {
    mozillafirefox: "firefox",
    firefoxbin: "firefox",
    firefoxesr: "firefox",
    firefoxdeveloperedition: "firefox",
    firefoxnightly: "firefox",
    orgmozillafirefox: "firefox",
    googlechrome: "chrome",
    googlechromestable: "chrome",
    googlechromebeta: "chrome",
    googlechromeunstable: "chrome",
    comgooglechrome: "chrome",
    chromium: "chrome",
    chromiumbrowser: "chrome",
    orgchromiumchromium: "chrome",
    bravebrowser: "brave",
    combravebrowser: "brave",
    vivaldistable: "vivaldi",
    microsoftedge: "edge",
    microsoftedgestable: "edge",
    msedge: "edge",
    zenbrowser: "zen",
    appzenbrowserzen: "zen",
    mpvmediaplayer: "mpv",
    iompvmpv: "mpv",
    vlcmediaplayer: "vlc",
    orgvideolanvlc: "vlc",
    comspotifyclient: "spotify"
};

// Last parts of reverse-DNS ids that say nothing about the program.
const generic = ["client", "app", "desktop", "player", "browser", "stable", "bin"];

const browsers = ["firefox", "chrome", "chromium", "helium", "thorium", "brave", "vivaldi", "edge", "zen", "librewolf", "floorp", "waterfox", "opera", "epiphany", "falkon", "qutebrowser"];

function flat(s) {
    return String(s ?? "").toLowerCase().replace(/[^a-z0-9]/g, "");
}

// Every name a program goes by, reduced to one spelling.
function keys(names) {
    const out = [];
    for (const raw of names) {
        if (raw === undefined || raw === null || raw === "")
            continue;
        const s = String(raw).toLowerCase();
        const whole = flat(s);
        if (whole.length >= 3)
            out.push(aliases[whole] ?? whole);
        const parts = s.split(".").map(flat).filter(p => p !== "");
        if (parts.length > 2) {
            let last = parts[parts.length - 1];
            if (generic.includes(last))
                last = parts[parts.length - 2];
            if (last.length >= 3)
                out.push(aliases[last] ?? last);
        }
    }
    return out;
}

// org.mpris.MediaPlayer2.firefox.instance_1_42 → "firefox"
function busName(dbusName) {
    const m = String(dbusName ?? "").match(/^org\.mpris\.MediaPlayer2\.([^.]+)/);
    return m ? m[1] : "";
}

// The process id some players put in their bus name (Chromium: instance1234).
function busPid(dbusName) {
    const m = String(dbusName ?? "").match(/\.instance(?:_\d+_)?(\d+)$/);
    return m ? Number(m[1]) : -1;
}

function best(a, b, weight) {
    let score = 0;
    for (const x of a) {
        for (const y of b) {
            if (x === y)
                score = Math.max(score, weight);
            else if (x.length >= 3 && y.length >= 3 && (x.startsWith(y) || y.startsWith(x)))
                score = Math.max(score, weight - 1);
        }
    }
    return score;
}

function streamKeys(props) {
    const p = props ?? {};
    return keys([p["application.name"], p["application.process.binary"], p["application.icon-name"], p["application.id"], p["pipewire.access.portal.app_id"], p["node.name"]]);
}

// How sure we are that this player makes this stream's sound; 0 = not it.
// The player's own name and desktop entry count most; the bus name, which
// every Chromium browser shares, least; the same process wins outright.
function score(props, player) {
    const s = streamKeys(props);
    let v = best(s, keys([player.identity, player.desktopEntry]), 4);
    v = Math.max(v, best(s, keys([busName(player.dbusName)]), 2));
    const pid = Number((props ?? {})["application.process.id"] ?? -1);
    if (pid > 0 && pid === busPid(player.dbusName))
        v += 6;
    return v;
}

// Index of the player behind a stream, or -1. Ties go to one that plays.
function bestPlayer(props, players) {
    let at = -1, top = 0;
    for (let i = 0; i < players.length; i++) {
        const v = score(props, players[i]) + (players[i].isPlaying ? 0.5 : 0);
        if (v > top + 1e-9 && v >= 1.5) {
            top = v;
            at = i;
        }
    }
    return at;
}

function isBrowser(names) {
    return keys(names).some(k => browsers.includes(k));
}

// The video id in a YouTube address, or "".
function youtubeId(url) {
    const u = String(url ?? "");
    let m = u.match(/^https?:\/\/(?:www\.|m\.|music\.)?youtube\.com\/(?:watch\?(?:[^#]*&)?v=|shorts\/|embed\/|live\/)([A-Za-z0-9_-]{11})/);
    if (!m)
        m = u.match(/^https?:\/\/youtu\.be\/([A-Za-z0-9_-]{11})/);
    return m ? m[1] : "";
}

// A YouTube video's own thumbnail, for players that send no picture
// (320x180, always there; sharpArt asks for the larger one).
function youtubeThumb(url) {
    const id = youtubeId(url);
    return id !== "" ? "https://i.ytimg.com/vi/" + id + "/mqdefault.jpg" : "";
}

// The sharpest version of a cover the player sent, and one to fall back to
// when that cannot load ("" for none):
// - YouTube: hqdefault and sddefault are 4:3 with black bars over and under
//   the 16:9 picture; maxresdefault (1280x720) has none, mqdefault (320x180,
//   always there) neither;
// - Spotify: its 300 and 64 px covers become the 640 px one.
function sharpArt(url) {
    const u = String(url ?? "");
    const yt = u.match(/^https?:\/\/i[0-9]?\.ytimg\.com\/vi(?:_webp)?\/([A-Za-z0-9_-]{11})\/[a-z0-9_]*default[^/]*$/);
    if (yt)
        return {
            url: "https://i.ytimg.com/vi/" + yt[1] + "/maxresdefault.jpg",
            fallback: "https://i.ytimg.com/vi/" + yt[1] + "/mqdefault.jpg"
        };
    const sp = u.match(/^(https?:\/\/i\.scdn\.co\/image\/ab67616d)(00001e02|00004851)([0-9a-f]+)$/);
    if (sp)
        return {
            url: sp[1] + "0000b273" + sp[3],
            fallback: u
        };
    // SoundCloud: any size becomes 500 px; Deezer, Tidal, Twitch, Bandcamp,
    // Apple Music and Google's own pictures carry their size in the address.
    const sizes = [
        [/^(https?:\/\/i\d\.sndcdn\.com\/.+)-(?:large|small|badge|tiny|mini|crop|t\d+x\d+)(\.\w+)(?:\?.*)?$/, "$1-t500x500$2"],
        [/^(https?:\/\/[^/]*dzcdn\.net\/images\/.+\/)\d+x\d+(-.+)$/, "$11000x1000$2"],
        [/^(https?:\/\/resources\.tidal\.com\/images\/.+\/)\d+x\d+(\.jpg)$/, "$11280x1280$2"],
        [/^(https?:\/\/static-cdn\.jtvnw\.net\/previews-ttv\/.+-)\d+x\d+(\.jpg.*)$/, "$11280x720$2"],
        [/^(https?:\/\/f4\.bcbits\.com\/img\/a\d+_)\d+(\.\w+)$/, "$110$2"],
        [/^(https?:\/\/is\d-ssl\.mzstatic\.com\/.+\/)\d+x\d+(\w*\.\w+)$/, "$11000x1000$2"],
        [/^(https?:\/\/(?:lh3\.googleusercontent|yt3\.ggpht|yt3\.googleusercontent)\.com\/.+=)w\d+-h\d+(.*)$/, "$1w1080-h1080$2"]
    ];
    for (const [from, to] of sizes) {
        const m = u.match(from);
        if (m)
            return {
                url: m[1] + to.slice(2, to.length - 2) + m[2],
                fallback: u
            };
    }
    return {
        url: u,
        fallback: ""
    };
}

// The picture for a track: the sharpest that the page or the cover's own
// address can give, over the one the player sent. YouTube Music's covers
// are square and better than the video's picture.
function pictureOf(art, page) {
    const sent = String(art ?? ""), p = String(page ?? "");
    if (youtubeId(p) !== "" && !/^https?:\/\/music\./.test(p)) {
        const v = sharpArt(youtubeThumb(p));
        return {
            url: v.url,
            fallback: sent || v.fallback
        };
    }
    return sharpArt(sent || youtubeThumb(p));
}

// youtube.com, music.youtube.com, twitch.tv …, or "" for no web address.
function site(url) {
    const m = String(url ?? "").match(/^https?:\/\/(?:www\.)?([^/:?#]+)/i);
    return m ? m[1].toLowerCase() : "";
}

// Whether a window's title says it shows this clip.
function shows(windowTitle, clip) {
    const plain = t => String(t ?? "").replace(/\s+/g, " ").trim().toLowerCase();
    // A page puts how many messages wait before it: "(3) Clip - YouTube".
    const c = plain(clip), w = plain(windowTitle).replace(/^\(\d+\+?\) /, "");
    return c.length > 0 && w.startsWith(c) && /^($| [-–—|] )/.test(w.slice(c.length));
}

// What the page in that window takes for the next clip (by 1) or the one
// before (-1), as wtype's words, or null. A Short is three minutes at most;
// a longer YouTube video goes on with Shift+N and has no way back. The page's
// address, where the browser gives it, says which it is; with neither, nothing
// is pressed: an arrow on a video's page is its volume.
function pageKey(windowTitle, seconds, by, url) {
    const t = String(windowTitle ?? "");
    if (/ - YouTube( |$)/i.test(t)) {
        const at = String(url ?? ""), known = /^https?:\/\/([^/]+\.)?(youtube\.com|youtu\.be)\/./i.test(at);
        if (known ? /\/shorts\//i.test(at) : seconds > 0 && seconds <= 185)
            return ["-k", by > 0 ? "Down" : "Up"];
        return by > 0 && (known || seconds > 185) ? ["-M", "shift", "-k", "n", "-m", "shift"] : null;
    }
    if (/\bTikTok\b|\bInstagram\b|\bFacebook\b/i.test(t))
        return ["-k", by > 0 ? "Down" : "Up"];
    return null;
}

// What the browser's link (assets/browser) put behind the album's name: the
// page's address and its largest cover. { album, page, cover }
function linked(album) {
    // The addresses come in Unicode's tags, which nothing draws (page.js).
    // Spread, never Array.from: Qt's cuts a string into halves of them.
    const [name, page, cover] = String(album ?? "").split("\u2063").map((s, i) => i === 0 ? s : [...s].map(c => {
        const n = c.codePointAt(0);
        return n >= 0xe0020 && n <= 0xe007e ? String.fromCharCode(n - 0xe0000) : c;
    }).join("")), web = u => /^https:\/\/[a-z0-9-]+(\.[a-z0-9-]+)*\.[a-z]{2,}\//i.test(u ?? "") ? u : "";
    return {
        album: name,
        page: web(page),
        cover: web(cover)
    };
}
