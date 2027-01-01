// SparkFrost link. A browser tells the desktop what a page plays, and passes
// its buttons on, but only as far as the page goes along: YouTube gives no
// "next" for a Short, and the cover arrives the size of a stamp. This goes
// between the two. It reads only the page it is on, keeps nothing, and talks
// to nobody: what it adds travels with the song's own name, on this computer.
(() => {
    "use strict";
    const session = navigator.mediaSession;
    if (!session || window.top !== window)
        return;
    const YT = /(^|\.)youtube\.com$/.test(location.hostname), MUSIC = location.hostname === "music.youtube.com";
    const FEED = /(^|\.)(tiktok|instagram)\.com$/.test(location.hostname);
    const short = () => YT && location.pathname.startsWith("/shorts/") || FEED;
    const one = (...all) => {
        for (const s of all)
            for (const e of document.querySelectorAll(s))
                if (!e.disabled && e.getClientRects().length > 0)
                    return e;
        return null;
    };

    // ── Next and previous
    // The page's own, where it gives them.
    const own = {};
    const put = MediaSession.prototype.setActionHandler;
    let going = 0, steps = 0, started = "";
    function press(by) {
        const before = location.href;
        if (short()) {
            const button = YT ? one(by > 0 ? "#navigation-button-down button" : "#navigation-button-up button") : null;
            if (button)
                button.click();
            else
                key(by > 0 ? "ArrowDown" : "ArrowUp", by > 0 ? 40 : 38);
            // Out of sight a page does not scroll: then it is opened instead.
            // Pressed twice, it goes two along.
            if (YT) {
                if (!going)
                    started = before;
                clearTimeout(going);
                steps += by;
                going = setTimeout(() => {
                    const id = location.href === started && steps !== 0 ? beside(steps) : "";
                    going = steps = 0;
                    if (id)
                        location.assign("/shorts/" + id);
                }, 900);
            }
            return;
        }
        if (by > 0)
            one(".ytp-next-button", "ytmusic-player-bar .next-button")?.click();
        else {
            const v = document.querySelector("video");
            const back = one("a.ytp-prev-button", "ytmusic-player-bar .previous-button");
            if (back && !(v && v.currentTime > 5))
                back.click();
            else if (v)
                v.currentTime = 0;
        }
    }
    function key(name, code) {
        // Never into what somebody writes.
        const on = document.activeElement;
        const at = on && !on.isContentEditable && !/^(input|textarea|select)$/i.test(on.tagName) ? on : document.body;
        for (const kind of ["keydown", "keyup"])
            at.dispatchEvent(new KeyboardEvent(kind, { key: name, code: name, keyCode: code, which: code, bubbles: true, cancelable: true, composed: true }));
    }
    // The short after, or before, the one in front, as the page has it listed.
    function beside(by) {
        const all = Array.from(document.querySelectorAll("ytd-reel-video-renderer"));
        const now = location.pathname.split("/")[2];
        const ids = all.map(e => {
            try {
                const d = e.data ?? {};
                return String(d.command?.reelWatchEndpoint?.videoId ?? d.videoId ?? "");
            } catch {
                return "";
            }
        });
        const id = ids[ids.indexOf(now) + by] ?? "";
        return ids.includes(now) && /^[\w-]{11}$/.test(id) ? id : "";
    }
    const mine = { nexttrack: 1, previoustrack: -1 };
    function offer() {
        for (const name of Object.keys(mine)) {
            const ours = !own[name] && (YT || FEED);
            put.call(session, name, own[name] ?? (ours ? () => press(mine[name]) : null));
        }
    }
    MediaSession.prototype.setActionHandler = function (name, handler) {
        if (!(name in mine))
            return put.call(this, name, handler);
        own[name] = handler;
        offer();
    };
    document.addEventListener("play", e => {
        if (e.target instanceof HTMLMediaElement)
            offer();
    }, true);

    // ── The cover
    // The browser hands on a small copy and no address. The addresses go
    // after the album's name, behind a sign and in letters nobody sees
    // (Unicode's tags), so that other players' widgets show the name alone.
    const SIGN = "\u2063";
    const unseen = s => Array.from(s, c => c >= " " && c <= "~" ? String.fromCodePoint(0xe0000 + c.charCodeAt(0)) : "").join("");
    const of = Object.getOwnPropertyDescriptor(MediaSession.prototype, "metadata");
    function sharpest(list) {
        let best = "", most = -1;
        for (const a of list ?? []) {
            const px = Math.max(0, ...String(a.sizes ?? "").split(/\s+/).map(s => parseInt(s, 10) || 0));
            if (/^https:/.test(a.src) && px >= most) {
                best = a.src;
                most = px;
            }
        }
        return best;
    }
    // On the page's own object: what it changes there later still counts.
    function marked(m) {
        if (!m)
            return m;
        const page = location.origin + location.pathname + (YT && !short() && /[?&]v=([\w-]{11})/.test(location.search) ? "?v=" + RegExp.$1 : "");
        try {
            m.album = String(m.album).split(SIGN)[0] + SIGN + unseen(page) + SIGN + unseen(sharpest(m.artwork));
        } catch {}
        return m;
    }
    if (of?.set)
        Object.defineProperty(MediaSession.prototype, "metadata", {
            configurable: true,
            enumerable: of.enumerable,
            get: of.get,
            set(m) {
                of.set.call(this, marked(m));
            }
        });
})();
