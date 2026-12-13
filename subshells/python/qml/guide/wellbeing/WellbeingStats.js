.pragma library
// Ryoku seam: the Wellbeing tab's statistics, built from Ryoku's ScreenTime
// service (shell.services ScreenTime.days: per day "total", "apps", "hours" and
// "appHours") in the shape Serpantinum's focus database produced. Ryoku banks
// whole hours per app, so the half-hour chart and the peak window work at hour
// resolution.

function pad(n) { return (n < 10 ? "0" : "") + n; }
function key(d) { return d.getFullYear() + "-" + pad(d.getMonth() + 1) + "-" + pad(d.getDate()); }
function parse(iso) {
    let p = String(iso || "").split("-").map(Number);
    let d = p.length === 3 ? new Date(p[0], p[1] - 1, p[2], 12) : new Date();
    return isNaN(d.getTime()) ? new Date() : d;
}
function addDays(d, n) { let r = new Date(d); r.setDate(r.getDate() + n); return r; }

function dayTotal(days, k, app) {
    let e = days[k] || {};
    if (app) return Math.floor(Number((e.apps || {})[app] || 0));
    return Math.floor(Number(e.total || 0));
}

function dayHours(days, k, app) {
    let e = days[k] || {};
    let src = (app ? (e.appHours || {})[app] : e.hours) || [];
    let out = [];
    for (let h = 0; h < 24; h++) out.push(Math.floor(Number(src[h] || 0)));
    return out;
}

function appRows(totals) {
    let whole = 0;
    let rows = [];
    for (let cls in totals) { whole += totals[cls]; rows.push([cls, totals[cls]]); }
    rows.sort((a, b) => b[1] - a[1]);
    return rows.map(r => ({ "class": r[0], name: r[0], seconds: r[1],
                            percent: whole > 0 ? Math.round(r[1] / whole * 1000) / 10 : 0 }));
}

const MONTHS = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];
const DAY_NAMES = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"];

function statsFor(days, isoDate, app) {
    days = days || {};
    app = app || "";
    let target = parse(isoDate);
    let targetKey = key(target);
    let weekday = (target.getDay() + 6) % 7;
    let monday = addDays(target, -weekday);
    let sunday = addDays(monday, 6);
    let weekKeys = [];
    for (let i = 0; i < 7; i++) weekKeys.push(key(addDays(monday, i)));

    let weekTotals = weekKeys.map(k => dayTotal(days, k, app));
    let used = weekTotals.filter(t => t > 0).length;
    let weekSum = weekTotals.reduce((a, b) => a + b, 0);

    let todayApps = {};
    let weekApps = {};
    for (let k of weekKeys) {
        let apps = (days[k] || {}).apps || {};
        for (let cls in apps) {
            if (app && cls !== app) continue;
            let secs = Math.floor(Number(apps[cls] || 0));
            weekApps[cls] = (weekApps[cls] || 0) + secs;
            if (k === targetKey) todayApps[cls] = secs;
        }
    }

    let week = weekKeys.map((k, i) => ({ date: k, day: DAY_NAMES[i], total: weekTotals[i], is_target: k === targetKey }));

    let first = new Date(target.getFullYear(), target.getMonth(), 1, 12);
    let month = [];
    for (let i = 0; i < (first.getDay() + 6) % 7; i++) month.push({ date: "", total: -1, is_target: false });
    let monthDays = new Date(target.getFullYear(), target.getMonth() + 1, 0).getDate();
    for (let d = 1; d <= monthDays; d++) {
        let k = key(new Date(target.getFullYear(), target.getMonth(), d, 12));
        month.push({ date: k, total: dayTotal(days, k, app), is_target: k === targetKey });
    }

    let hourly = [];
    for (let secs of dayHours(days, targetKey, app)) {
        hourly.push(Math.floor(secs / 2));
        hourly.push(secs - Math.floor(secs / 2));
    }

    let heatmap = weekKeys.map(k => dayHours(days, k, app));
    let byHour = [];
    for (let h = 0; h < 24; h++) byHour.push(heatmap.reduce((a, day) => a + day[h], 0));
    let peak = 0;
    for (let h = 1; h < 24; h++) if (byHour[h] > byHour[peak]) peak = h;

    let known = {};
    for (let k in days) {
        let apps = (days[k] || {}).apps || {};
        for (let cls in apps) known[cls] = (known[cls] || 0) + Math.floor(Number(apps[cls] || 0));
    }

    return {
        selected_date: targetKey,
        total: dayTotal(days, targetKey, app),
        average: used ? Math.floor(weekSum / used) : 0,
        week_range: MONTHS[monday.getMonth()] + " " + monday.getDate() + " - " + MONTHS[sunday.getMonth()] + " " + sunday.getDate(),
        yesterday: dayTotal(days, key(addDays(target, -1)), app),
        current: app !== "" ? app : "History",
        apps: appRows(todayApps),
        week_apps: appRows(weekApps).slice(0, 50),
        week: week,
        month: month,
        hourly: hourly,
        week_heatmap: heatmap,
        peak_usage_str: byHour[peak] > 0 ? pad(peak) + ":00 - " + pad((peak + 1) % 24) + ":00" : "N/A",
        all_known_apps: appRows(known).map(r => ({ "class": r["class"], name: r.name }))
    };
}
