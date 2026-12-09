.pragma library

// What bin/kde-poll.sh reports, made safe to draw and to act on. Pure.

function empty() {
    return { available: false, current: "", devices: [], notifications: [] };
}

// ids go into D-Bus paths and command arguments
function validId(id) {
    return /^[A-Za-z0-9_]+$/.test(String(id || ""));
}

function parse(text) {
    var data;
    try {
        data = JSON.parse(String(text || ""));
    } catch (e) {
        return empty();
    }
    if (!data || data.available !== true)
        return empty();
    var devices = (Array.isArray(data.devices) ? data.devices : [])
        .filter(function (d) { return d && validId(d.id); });
    var notifications = (Array.isArray(data.notifications) ? data.notifications : [])
        .filter(function (n) { return n && validId(n.id); });
    return { available: true, current: String(data.current || ""), devices: devices,
        notifications: notifications };
}

function find(data, id) {
    var list = data.devices;
    for (var i = 0; i < list.length; i++)
        if (list[i].id === id)
            return list[i];
    return null;
}

// The device the panel shows, null without a paired one.
function current(data) {
    var d = find(data, data.current);
    return d && d.paired ? d : null;
}

// Paired devices, the reachable first, otherwise in the order reported.
function paired(data) {
    var list = data.devices.filter(function (d) { return d.paired; });
    return list.filter(function (d) { return d.reachable; })
        .concat(list.filter(function (d) { return !d.reachable; }));
}

function pairRequest(data) {
    for (var i = 0; i < data.devices.length; i++)
        if (data.devices[i].pairRequest && !data.devices[i].paired)
            return data.devices[i];
    return null;
}

// The name shown for a shared path or file:// URL.
function fileName(path) {
    var text = String(path || "").replace(/\/+$/, "");
    var name = text.slice(text.lastIndexOf("/") + 1);
    try {
        return decodeURIComponent(name);
    } catch (e) {
        return name;
    }
}
