.pragma library

// Which hover panel is open. Pure: every event takes the state and returns the
// next one plus what to do with the two timers ("start", "stop" or null).
//
//   open     the panel on screen, "" for none
//   pinned   opened or kept by a click: it ignores hover and leaving
//   pending  the item the pointer rests on, waiting for the open delay

var OPEN_DELAY = 350;
var SWITCH_DELAY = 120;
var CLOSE_DELAY = 320;

function initial() {
    return { open: "", pinned: false, pending: "" };
}

function result(open, pinned, pending, openTimer, closeTimer) {
    return {
        state: { open: open, pinned: pinned, pending: pending },
        openTimer: openTimer || null,
        closeTimer: closeTimer || null
    };
}

function same(s) {
    return result(s.open, s.pinned, s.pending, null, null);
}

// The pointer entered a bar item. A pinned panel does not follow the pointer.
function enterItem(s, id) {
    if (s.pinned)
        return same(s);
    if (s.open === id)
        return result(s.open, false, "", "stop", "stop");
    return result(s.open, false, id, "start", s.open ? "start" : "stop");
}

function leaveItem(s, id) {
    if (s.pinned)
        return same(s);
    var pending = s.pending === id ? "" : s.pending;
    return result(s.open, false, pending, pending ? null : "stop", s.open ? "start" : null);
}

function openElapsed(s) {
    if (s.pinned || !s.pending)
        return same(s);
    return result(s.pending, false, "", "stop", "stop");
}

function enterPanel(s) {
    if (s.pinned)
        return same(s);
    return result(s.open, false, "", "stop", "stop");
}

function leavePanel(s) {
    if (s.pinned || !s.open)
        return same(s);
    return result(s.open, false, s.pending, null, "start");
}

function closeElapsed(s) {
    if (s.pinned)
        return same(s);
    return result("", false, s.pending, null, "stop");
}

// A click on a bar item pins its panel; a second one closes it.
function click(s, id) {
    if (s.pinned && s.open === id)
        return close();
    return result(id, true, "", "stop", "stop");
}

// A click inside the panel keeps it.
function pin(s) {
    if (!s.open)
        return same(s);
    return result(s.open, true, "", "stop", "stop");
}

// Escape, a click outside, or an action that leaves the bar.
function close() {
    return result("", false, "", "stop", "stop");
}

// The item of a panel was hidden by an option or lost its data.
function remove(s, id) {
    if (s.open === id)
        return close();
    if (s.pending === id)
        return result(s.open, s.pinned, "", "stop", null);
    return same(s);
}

// Delay of the open timer: moving between items is quicker than the first open.
function openDelay(s) {
    return s.open ? SWITCH_DELAY : OPEN_DELAY;
}

// Destructive actions take two activations: the first arms, the second runs.
// Returns { armed, run }.
function confirm(armed, id, destructive) {
    if (!destructive)
        return { armed: "", run: id };
    if (armed === id)
        return { armed: "", run: id };
    return { armed: id, run: "" };
}
