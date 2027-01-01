.pragma library

// RSS and Atom, read into plain words (News.qml). A feed is text by other
// people: no markup of it is ever shown and only https pages can be opened.

var NAMED = { amp: "&", lt: "<", gt: ">", quot: "\"", apos: "'", nbsp: " ", ndash: "–", mdash: "—", hellip: "…", lsquo: "‘", rsquo: "’", ldquo: "“", rdquo: "”", laquo: "«", raquo: "»", bull: "•", euro: "€", trade: "™", OElig: "Œ", oelig: "œ", Scaron: "Š", scaron: "š", bdquo: "„", sbquo: "‚", minus: "−", rarr: "→", larr: "←" };
// The letters of Western Europe, by their place from 160 on.
"nbsp iexcl cent pound curren yen brvbar sect uml copy ordf laquo not shy reg macr deg plusmn sup2 sup3 acute micro para middot cedil sup1 ordm raquo frac14 frac12 frac34 iquest Agrave Aacute Acirc Atilde Auml Aring AElig Ccedil Egrave Eacute Ecirc Euml Igrave Iacute Icirc Iuml ETH Ntilde Ograve Oacute Ocirc Otilde Ouml times Oslash Ugrave Uacute Ucirc Uuml Yacute THORN szlig agrave aacute acirc atilde auml aring aelig ccedil egrave eacute ecirc euml igrave iacute icirc iuml eth ntilde ograve oacute ocirc otilde ouml divide oslash ugrave uacute ucirc uuml yacute thorn yuml".split(" ").forEach((n, i) => NAMED[n] = NAMED[n] ?? String.fromCharCode(160 + i));
function letters(s) {
    return s.replace(/&(#x[0-9a-fA-F]{1,6}|#\d{1,7}|[A-Za-z][A-Za-z0-9]{1,30});/g, (all, e) => {
        if (e[0] !== "#")
            return Object.prototype.hasOwnProperty.call(NAMED, e) ? NAMED[e] : all;
        const n = e[1] === "x" ? parseInt(e.slice(2), 16) : parseInt(e.slice(1), 10);
        return n >= 32 && n <= 0x10ffff && !(n >= 0xd800 && n <= 0xdfff) ? String.fromCodePoint(n) : " ";
    });
}
// Every match in turn (the shell's engine has no matchAll).
function every(s, re) {
    const out = [];
    let m;
    while ((m = re.exec(s)) !== null)
        out.push(m);
    return out;
}
var TAG = /<\/?(?:a|abbr|address|article|aside|audio|b|blockquote|body|br|button|center|cite|code|dd|del|details|div|dl|dt|em|embed|figcaption|figure|font|footer|form|h[1-6]|head|header|hr|html|i|iframe|img|input|ins|kbd|label|li|link|main|mark|meta|nav|noscript|object|ol|option|p|param|picture|pre|q|s|samp|script|section|select|small|source|span|strike|strong|style|sub|summary|sup|svg|table|tbody|td|textarea|tfoot|th|thead|time|title|tr|track|tt|u|ul|var|video|wbr)(?:[\s\/][^<>]*)?>/gi;
// Without its scripts and styles. By hand, like all that looks for a far end
// here: one that is never closed takes the rest with it, and no time.
function quiet(s) {
    const low = s.toLowerCase(), open = /<(script|style)\b/g;
    let out = "", at = 0;
    for (let m = open.exec(low); m; m = open.exec(low)) {
        const end = low.indexOf("</" + m[1] + ">", m.index);
        out += s.slice(at, m.index) + " ";
        if (end < 0)
            return out;
        at = open.lastIndex = end + m[1].length + 3;
    }
    return out + s.slice(at);
}
function plain(s, most) {
    let t = String(s ?? "").slice(0, 20000).replace(/<!\[CDATA\[|\]\]>/g, "");
    // Markup hides in entities, and once more inside those. What was written
    // out there may be words too ("Vec<T>"): only what HTML has goes.
    t = letters(quiet(t).replace(/<[^<>]*>/g, " "));
    t = quiet(t).replace(TAG, " ").replace(/<!--[^<>]*-->/g, " ");
    t = letters(t).replace(/[\u0000-\u001f\u007f\u200b-\u200f\u202a-\u202e\u2066-\u2069]+/g, " ").replace(/\s+/g, " ").trim();
    return t.length > most ? t.slice(0, most).replace(/\s+\S*$/, "") + "…" : t;
}
function inner(block, tags) {
    const low = block.toLowerCase();
    for (const tag of tags) {
        const t = tag.toLowerCase();
        for (let at = low.indexOf("<" + t); at >= 0; at = low.indexOf("<" + t, at + 1)) {
            if (!/[\s>]/.test(low[at + t.length + 1] ?? ""))
                continue;
            const from = low.indexOf(">", at) + 1, to = from > 0 ? low.indexOf("</" + t + ">", from) : -1;
            if (to < 0)
                break;
            if (low[from - 2] === "/")
                continue;
            if (block.slice(from, to).trim() !== "")
                return block.slice(from, to);
            break;
        }
    }
    return "";
}
function page(url) {
    const s = String(url ?? "").trim().replace(/'/g, "%27");
    return /^https:\/\/[A-Za-z0-9.-]+(?::\d+)?(?:\/[^\s"'<>\\]*)?$/.test(s) ? s : "";
}
function linkOf(block) {
    const atom = every(block, /<link\b([^<>]{0,2000})>/gi).map(m => m[1]);
    const best = atom.find(a => /rel=["']alternate["']/.test(a) && /href=/.test(a)) ?? atom.find(a => /href=/.test(a) && !/rel=/.test(a));
    const href = (String(best ?? "").match(/href=["']([^"']+)["']/) ?? [])[1];
    return page(letters(href ?? plain(inner(block, ["link"]), 600)));
}
// What is between <item> and </item>, or <entry>. Searched for by hand: a page
// that opens many and closes none would keep a pattern busy for minutes.
function blocks(s) {
    const low = s.toLowerCase(), out = [], open = /<(item|entry)\b[^<>]*>/g;
    for (let m = open.exec(low); m && out.length < 60; m = open.exec(low)) {
        const from = m.index + m[0].length, to = low.indexOf("</" + m[1] + ">", from);
        if (to < 0)
            break;
        out.push(s.slice(from, to));
        open.lastIndex = to;
    }
    return out;
}
function read(text, from) {
    const s = String(text ?? "").slice(0, 3000000), out = [];
    for (const b of blocks(s)) {
        const title = plain(inner(b, ["title"]), 180);
        if (title === "")
            continue;
        const when = Date.parse(plain(inner(b, ["pubDate", "published", "updated", "dc:date"]), 60));
        out.push({ from: from, title: title, about: plain(inner(b, ["description", "summary", "content"]), 260), url: linkOf(b), pic: pictureOf(b), when: isFinite(when) ? Math.min(when, Date.now()) : 0 });
        if (out.length >= 20)
            break;
    }
    return out;
}
// Its picture: the one the feed names, or the first in its words.
function pictureOf(block) {
    const s = block.slice(0, 60000);
    for (const m of every(s, /<(media:thumbnail|media:content|enclosure)\b([^<>]{0,1500})>/gi)) {
        if (m[1].toLowerCase() !== "media:thumbnail" && !/type\s*=\s*["']image\/|medium\s*=\s*["']image/i.test(m[2]) && !/\.(jpe?g|png|webp)\b/i.test(m[2]))
            continue;
        const u = outside(letters((m[2].match(/\burl\s*=\s*["']([^"']+)["']/i) ?? [])[1] ?? ""));
        if (u !== "")
            return u;
    }
    const img = letters(s).match(/<img\b[^<>]{0,900}?\bsrc\s*=\s*["'](https:[^"']+)["']/i);
    return img ? outside(letters(img[1])) : "";
}
function titleOf(text) {
    const head = String(text ?? "").slice(0, 200000).split(/<(?:item|entry)\b/i)[0];
    return plain(inner(head, ["title"]), 40);
}
function host(url) {
    return (String(url).match(/^https:\/\/(?:www\.)?([^\/:]+)/) ?? [])[1] ?? "";
}
// Newest first, each once. A page dated ahead of now is from now.
function woven(lists) {
    const seen = Object.create(null), few = Object.create(null), all = [].concat(...lists).filter(i => {
        const k = i.url || i.title;
        return seen[k] ? false : (seen[k] = true);
    });
    // A place that seldom writes, or gives no dates, keeps its latest eight.
    return all.sort((a, b) => b.when - a.when).filter((i, n) => {
        const k = String(i.key ?? i.from);
        few[k] = (few[k] ?? 0) + 1;
        return n < 60 || few[k] <= 8;
    });
}

// ── A site given by its address: where its news are.
// As typed: "site.com" is a page too.
function typed(text) {
    const s = String(text ?? "").trim().replace(/^http:\/\//i, "https://");
    const u = page(/^[a-z]+:/i.test(s) ? s : "https://" + s);
    return /^https:\/\/[^\/]+\.[A-Za-z]{2,}/.test(u) ? u : "";
}
// What a page itself points to must be out on the web, not in your house.
function outside(url) {
    const h = (page(url).match(/^https:\/\/([^\/:]+)/) ?? [])[1] ?? "";
    return /\.[A-Za-z]{2,}$/.test(h) && !/\.(local|lan|home|internal|localhost|arpa)$/i.test(h) ? page(url) : "";
}
function whole(href, base) {
    const h = letters(String(href ?? "")).trim(), at = (base.match(/^https:\/\/[^\/]+/) ?? [""])[0];
    if (/^https:\/\//i.test(h))
        return outside(h);
    if (h.startsWith("//"))
        return outside("https:" + h);
    if (h === "" || h.startsWith("#") || /^[a-z]+:/i.test(h))
        return "";
    return outside(h.startsWith("/") ? at + h : base.split(/[?#]/)[0].replace(/^(https:\/\/[^\/]+)$/, "$1/").replace(/[^\/]*$/, "") + h);
}
// Sites that keep them at a known place.
function known(url) {
    let m = url.match(/^https:\/\/github\.com\/([\w.-]+)\/([\w.-]+?)\/?$/);
    if (m)
        return "https://github.com/" + m[1] + "/" + m[2] + "/releases.atom";
    m = url.match(/^https:\/\/(?:www\.|old\.)?reddit\.com(\/(?:r|user)\/[\w-]+)\/?$/);
    if (m)
        return "https://www.reddit.com" + m[1] + "/.rss";
    m = url.match(/^https:\/\/(?:www\.)?youtube\.com\/channel\/(UC[\w-]+)/);
    if (m)
        return "https://www.youtube.com/feeds/videos.xml?channel_id=" + m[1];
    return "";
}
// The feed a page names in its head.
function feedOf(html, base) {
    for (const m of every(String(html ?? "").slice(0, 1500000), /<link\b[^>]{0,900}>/gi)) {
        if (!/type\s*=\s*["']?application\/(rss|atom)\+xml/i.test(m[0]))
            continue;
        const u = whole((m[0].match(/href\s*=\s*["']?([^"'\s>]+)/i) ?? [])[1], base);
        if (u !== "" && !/comments/i.test(u))
            return u;
    }
    return "";
}
// A page's own words in one number, for a page that has neither feed nor
// headings: hours, counters and dates are left out, for they change by
// themselves. "" when there is too little of it to go by.
function print(html) {
    const t = plain(String(html ?? "").slice(0, 400000).replace(/[\s\S]*?<body\b[^<>]*>/i, ""), 20000).replace(/[\d\s.,:;%/+-]+/g, "").toLowerCase();
    if (t.length < 160)
        return "";
    let a = 5381, b = 52711;
    for (let i = 0; i < t.length; i++) {
        const c = t.charCodeAt(i);
        a = (a * 33 ^ c) >>> 0;
        b = (b * 31 + c) >>> 0;
    }
    return a.toString(36) + b.toString(36);
}
// Worth telling by itself: it holds one of your words, or its own place says
// that you have something to do.
function special(item, words) {
    const s = " " + (item.title + " " + (item.about ?? "")).toLowerCase() + " ";
    const mine = words.find(w => {
        const k = w.toLowerCase().trim();
        // A short one stands alone: "ai" is not in "maintainer".
        return k !== "" && (k.length > 3 || /[^\x00-\x7f]/.test(k) ? s.includes(k) : new RegExp("[^a-z0-9]" + k.replace(/[^a-z0-9]/g, "\\$&") + "[^a-z0-9]").test(s));
    });
    if (mine)
        return mine.trim();
    return /manual intervention|action required|requires? intervention|security (?:advisory|incident)|compromised|end of life/i.test(item.title) ? "!" : "";
}
// The usual places, for a page that names none.
function guesses(url) {
    const at = (url.match(/^https:\/\/[^\/]+/) ?? [""])[0];
    return at === "" ? [] : ["/feed", "/rss.xml", "/atom.xml", "/index.xml"].map(p => at + p);
}
// No feed at all: the headings of the page that lead somewhere. They have no
// date; the page's own order is kept.
function headings(html, base) {
    const s = String(html ?? "").slice(0, 1500000), low = s.toLowerCase(), out = [], seen = {}, open = /<h([1-4])\b[^>]{0,900}>/g;
    let tries = 0;
    for (let m = open.exec(low); m && out.length < 20 && tries < 600; m = open.exec(low), tries++) {
        // Looked for close by only: a page that closes none must not cost.
        const from = m.index + m[0].length, to = from + low.slice(from, from + 6000).indexOf("</h" + m[1] + ">");
        if (to < from)
            continue;
        const inside = s.slice(from, to);
        // The link is in the heading, or the heading in the link.
        const before = s.slice(Math.max(0, m.index - 1200), m.index), a = before.toLowerCase().lastIndexOf("<a ");
        const link = inside.match(/<a\b[^>]{0,900}href\s*=\s*["']?([^"'\s>]+)/i) ?? (a >= 0 && !/<\/a>/i.test(before.slice(a)) ? before.slice(a).match(/href\s*=\s*["']?([^"'\s>]+)/i) : null);
        const title = plain(inside, 180), url = link ? whole(link[1], base) : "";
        if (title.length < 12 || url === "" || seen[url])
            continue;
        seen[url] = true;
        out.push({ from: "", title: title, about: "", url: url, when: 0 });
    }
    return out;
}
