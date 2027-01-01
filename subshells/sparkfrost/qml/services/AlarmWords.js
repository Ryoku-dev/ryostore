.pragma library

// "20 min pizza", "timer 1h 30m", "alarm 7:30 school", "la 18:15 zilnic
// antrenament", "タイマー 10分": a line into a timer or an alarm, or null.

const UNIT = "(?:hours?|hrs?|h|or[aăe]|ore|時間|minutes?|minute?|mins?|min|m|分|seconds?|secunde?|secs?|sec|s|秒)";
const SURE = /^(?:hours?|hrs?|or[aăe]|ore|時間|minutes?|minute?|mins?|分|seconds?|secunde?|secs?|秒)$/i;

function secondsOf(unit) {
    const u = unit.toLowerCase();
    if (/^(h|or|時)/.test(u))
        return 3600;
    return /^(m|分)/.test(u) ? 60 : 1;
}
function tidy(label) {
    return String(label ?? "").trim().replace(/^[-–:,]\s*/, "").slice(0, 80);
}
function timer(text) {
    const asked = /^(?:timer|cronometru|cronometer|countdown|remind(?: me)?(?: in)?|amint(?:e[sș]te(?:-mi)?|ire)(?: (?:peste|[iî]n))?|peste|in|[iî]n|タイマー)\s+/i.exec(text);
    let rest = asked ? text.slice(asked[0].length) : text;
    const part = new RegExp("^(\\d+(?:[.,]\\d+)?)\\s*(" + UNIT + ")(?![a-zăâîșşțţ])\\s*(?:(?:and|si|[sș]i)\\s+(?=\\d))?", "i");
    let total = 0, sure = false, any = false;
    for (let m = part.exec(rest); m; m = part.exec(rest)) {
        total += Number(m[1].replace(",", ".")) * secondsOf(m[2]);
        sure = sure || SURE.test(m[2]);
        any = true;
        rest = rest.slice(m[0].length);
        // "1h30": the rest of the hour, written close to it.
        const close = /\s$/.test(m[0]) || secondsOf(m[2]) !== 3600 ? null : /^([0-5]?\d)(?=$|\s)/.exec(rest);
        if (close) {
            total += Number(close[1]) * 60;
            rest = rest.slice(close[0].length).trim();
            break;
        }
    }
    // A plain "5 m" may be a length: only a full word, or "timer", decides.
    if (!any || !(asked || sure) || total < 1 || total > 86400 * 7)
        return null;
    // "20 min to s" is a sum.
    if (!asked && /^(to|in|la|în)\s+\S+$/i.test(rest))
        return null;
    return {
        kind: "timer",
        span: Math.round(total),
        label: tidy(rest)
    };
}
function alarm(text, now) {
    const m = /^(?:(alarm[aă]?|wake(?: me)?(?: up)?|trezire|アラーム)\s*(?:la|at)?|la|at)\s*(\d{1,2})(?:[:.h時](\d{2})?分?)?\s*(am|pm)?(?=$|\s)/i.exec(text);
    if (!m || (!m[1] && m[3] === undefined && !m[4]))
        return null;
    let h = Number(m[2]);
    const min = Number(m[3] ?? 0);
    if (m[4]) {
        if (h < 1 || h > 12)
            return null;
        h = h % 12 + (/pm/i.test(m[4]) ? 12 : 0);
    }
    if (h > 23 || min > 59)
        return null;
    let rest = text.slice(m[0].length), every = "";
    const often = [["day", /(?:^|\s)(?:zilnic|[iî]n fiecare zi|daily|every ?day|毎日)(?=$|\s)/i], ["work", /(?:^|\s)(?:luni[- ]vineri|[iî]n timpul s[aă]pt[aă]m[aâ]nii|weekdays|平日)(?=$|\s)/i]];
    for (const [k, r] of often) {
        if (r.test(rest)) {
            every = k;
            rest = rest.replace(r, " ");
            break;
        }
    }
    return {
        kind: "alarm",
        hour: h,
        minute: min,
        every: every,
        label: tidy(rest),
        at: next(h, min, every, now)
    };
}
// The next time the clock shows it, on a day it is for. By the calendar, so
// it keeps its hour over a change to summer time.
function next(h, min, every, now) {
    const from = new Date(now);
    for (let i = 0; i < 8; i++) {
        const d = new Date(from.getFullYear(), from.getMonth(), from.getDate() + i, h, min, 0, 0);
        const day = d.getDay();
        if (d.getTime() > now && !(every === "work" && (day === 0 || day === 6)) && !(/^d[0-6]+$/.test(every ?? "") && !every.includes(String(day))))
            return d.getTime();
    }
    return now + 86400000;
}
// "d135": the days by number, Sunday 0. All seven are every day, none once.
function days(every) {
    return every === "day" ? [0, 1, 2, 3, 4, 5, 6] : every === "work" ? [1, 2, 3, 4, 5] : /^d[0-6]+$/.test(every ?? "") ? every.slice(1).split("").map(Number) : [];
}
function everyOf(list) {
    const s = list.slice().sort((a, b) => a - b).join("");
    return s === "" ? "" : s === "0123456" ? "day" : s === "12345" ? "work" : "d" + s;
}
function read(text, now) {
    const t = String(text ?? "").trim().replace(/\s+/g, " ");
    return t === "" ? null : alarm(t, now) ?? timer(t);
}
// "alarm", "timer": show what is set.
function asks(text) {
    return /^(?:alarm[aăe]*s?|timer[es]*|cronometr[ue]|アラーム|タイマー)$/i.test(String(text ?? "").trim());
}
function left(ms) {
    const s = Math.max(0, Math.ceil(ms / 1000)), two = n => String(n).padStart(2, "0");
    return s >= 3600 ? Math.floor(s / 3600) + ":" + two(Math.floor(s / 60) % 60) + ":" + two(s % 60) : Math.floor(s / 60) + ":" + two(s % 60);
}
function spell(sec) {
    const h = Math.floor(sec / 3600), m = Math.floor(sec / 60) % 60, s = sec % 60;
    return [h ? h + " h" : "", m ? m + " min" : "", s ? s + " s" : ""].filter(x => x).join(" ");
}
