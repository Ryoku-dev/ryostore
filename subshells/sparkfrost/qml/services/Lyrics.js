.pragma library
// What a player calls a song, as a lyrics service knows it.

// "(Official Video)", "[4K]", "| Lyrics" and the like are not in the name.
var EXTRA = /\s*[(\[【][^)\]】]*\b(official|video\w*|audio|lyrics?\w*|visuali[sz]er|remaster(ed)?|hd|hq|4k|mv|m\/v|clip|oficial|versuri|live at|explicit|amv|gmv|edit|prod)\b[^)\]】]*[)\]】]/ig;

// 𝙌𝙪𝙚𝙧𝙤 and Ｑｕｅｒｏ are Quero in fancy letters.
function clean(title) {
    return String(title || "").normalize("NFKC").replace(EXTRA, "").replace(/\s+[|｜]\s.*$/, "").replace(/\s+-\s+(\d{4}\s+)?remaster(ed)?(\s+\d{4})?$/i, "").replace(/\s*[(\[]?\b(feat|ft)\.?\s[^)\]]*[)\]]?/i, "").replace(/\s+/g, " ").trim();
}
function artist(name) {
    return String(name || "").normalize("NFKC").replace(/\s*-\s*Topic$/i, "").replace(/VEVO$/, "").split(/\s*[,;]\s*|\s+(?:feat|ft)\.?\s+/i)[0].trim();
}
// The title and artist pairs to ask for, the likeliest first. A video says
// "Artist - Title" and gives the channel for the artist.
function pairs(title, by, web) {
    const t = clean(title), a = artist(by), out = [];
    const cut = t.match(/^(.+?)\s+[-–—]\s+(.+)$/);
    if (web && cut)
        out.push([cut[2], artist(cut[1])]);
    // Song - "Its real name" | Channel
    const said = web ? t.match(/["“”«]([^"“”«»]{2,})["“”»]/) : null;
    if (said)
        out.unshift([said[1].trim(), a]);
    out.push([t, a]);
    // Or the other way round: "Song - Artist & Artist".
    if (web && cut && !said)
        out.push([cut[1], artist(cut[2])]);
    // "What it is about | Its real name | #Channel ft Friends"
    const parts = web ? String(title || "").normalize("NFKC").split(/\s*[|｜•]\s*/) : [];
    for (let i = 1; i < parts.length && out.length < 5; i++) {
        const part = clean(parts[i]).replace(/["“”«»]/g, "").trim();
        if (part.length > 1 && !/^(#|by |feat\b|ft\b|lyrics?$)/i.test(part) && part.toLowerCase() !== a.toLowerCase())
            out.unshift([part, a]);
    }
    return out.filter(function (p, i) { return p[0] !== "" && (i > 0 || p[1] !== "" || out.length === 1); });
}
// Sites that play songs, where a title is a song's.
function musicSite(site) {
    return /(^|\.)(music\.youtube|soundcloud|spotify|deezer|tidal|bandcamp|qobuz|music\.apple|music\.amazon)\./.test(String(site || "") + ".");
}
// Whether a video's title is a song's: it says so, its channel is an artist's
// own, or it is "Artist - Title" and as long as a song. Anything else you
// watch is nobody's business.
function songLike(title, by, seconds) {
    const t = String(title || ""), a = String(by || "");
    if (/\b(trailer|teaser|gameplay|walkthrough|playthrough|let'?s play|tutorial|review|reaction|podcast|interview|episode|ep\.?\s?\d+|part\s?\d+|news|vlog|full (movie|album|game)|compilation|episodul|recenzie|stiri|știri)\b/i.test(t))
        return false;
    if (/\s-\sTopic$|VEVO$/.test(a))
        return true;
    if (/\b(official (music |lyrics? )?(video|audio)|lyrics?|music video|visuali[sz]er|versuri|karaoke|remix|song|feat|ft)\b|\bM\/?V\b/i.test(t))
        return seconds <= 720;
    return /\S\s+[-–—]\s+\S/.test(t) && seconds >= 80 && seconds <= 480;
}
// The last line that has begun; -1 before the first.
function lineAt(lines, ms) {
    let lo = 0, hi = lines.length;
    while (lo < hi) {
        const mid = (lo + hi) >> 1;
        if (lines[mid][0] <= ms)
            lo = mid + 1;
        else
            hi = mid;
    }
    return lo - 1;
}
// When what of a line is sung: its own marks, or all of it in the time so
// many letters take, since the next line can be far off.
function marks(line, span) {
    if (!line || line[1] === "")
        return [];
    if (line[2] && line[2].length)
        return line[2];
    const long = 700 + 95 * line[1].length;
    return [[0, Math.max(300, span > 0 ? Math.min(span, long) : long), line[1].length]];
}
