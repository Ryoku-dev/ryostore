.pragma library

// The system tray as the shell's Tray service reports it: names, what is shown
// on the bar and what waits behind the arrow, and an app's menu as rows. Pure.

// how many icons stand on the bar, unless asked otherwise, before the arrow
// takes the rest
var LIMIT = 5;

// "discord_status_icon_1" reads as "Discord"
function name(item) {
    if (!item)
        return "";
    var text = String(item.title || "");
    if (!text)
        text = String(item.id || "").replace(/[_-]status[_-]icon(?:[_-]\d+)?$/i, "").replace(/[_-]+/g, " ");
    return text.charAt(0).toUpperCase() + text.slice(1);
}

// { title, detail } for the hover tip: the app's own words, else its name
function tip(item) {
    var t = item && item.tooltip;
    var title = t && t.title ? String(t.title) : "";
    var detail = t && t.description ? String(t.description) : "";
    var plain = function (s) { return s.replace(/<[^>]*>/g, "").trim(); };
    var app = name(item);
    if (!title || title.toLowerCase() === app.toLowerCase())
        return { title: app, detail: plain(detail) };
    // "App: Ready" with the description "Ready" says it once
    var more = detail && title.toLowerCase().indexOf(detail.toLowerCase()) < 0;
    return { title: app, detail: plain(more ? title + " · " + detail : title) };
}

function wants(item) {
    return !!item && item.status === "NeedsAttention";
}

// Up to `most` on the bar, the rest behind the arrow; 0 puts all behind it.
// { inline, hidden, alert }
function split(items, most) {
    var list = (items || []).filter(function (i) { return i && i.service; });
    var inline = list.slice(0, most >= 0 ? most : LIMIT);
    var hidden = list.slice(inline.length);
    return { inline: inline, hidden: hidden, alert: hidden.some(wants) };
}

function find(items, service) {
    var list = items || [];
    for (var i = 0; i < list.length; i++)
        if (list[i] && list[i].service === service)
            return list[i];
    return null;
}

// dbusmenu labels mark a keyboard letter with "_"; "__" is a real one
function label(text) {
    return String(text || "").replace(/__|_/g, function (m) { return m === "__" ? "_" : ""; });
}

// The visible rows of a menu, the opened submenus inline under their parent:
// [{ id, label, depth, separator, enabled, parent, open, check, checked }]
function rows(menu, open) {
    var out = [];
    (function walk(node, depth) {
        var kids = (node && node.children) || [];
        for (var i = 0; i < kids.length; i++) {
            var c = kids[i];
            if (!c || c.visible === false)
                continue;
            var separator = c.type === "separator";
            // two separators in a row, or one at an end, say nothing
            if (separator && (out.length === 0 || out[out.length - 1].separator))
                continue;
            var parent = !separator && !!c.children && c.children.length > 0;
            var shown = parent && !!(open && open[c.id]);
            out.push({ id: c.id, label: label(c.label), depth: depth, separator: separator,
                enabled: c.enabled !== false, parent: parent, open: shown,
                check: String(c.toggleType || ""), checked: c.toggleState === 1 });
            if (shown)
                walk(c, depth + 1);
        }
    })(menu, 0);
    while (out.length > 0 && out[out.length - 1].separator)
        out.pop();
    return out;
}

// The next row a key can rest on, from `from` in direction `step`.
function step(list, from, step_) {
    for (var n = 1; n <= list.length; n++) {
        var i = ((from + step_ * n) % list.length + list.length) % list.length;
        if (!list[i].separator && list[i].enabled)
            return i;
    }
    return -1;
}
