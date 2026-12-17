/* SPDX-License-Identifier: GPL-3.0-only */
.pragma library

var _fails = [];
var _nextSlot = 0;
var SLOT_MS = 35;

function noteFail() {
    _fails.push(Date.now());
    if (_fails.length > 64) _fails.shift();
}

function recentFails(ms) {
    var now = Date.now();
    var count = 0;
    for (var i = _fails.length - 1; i >= 0; --i) {
        if (now - _fails[i] <= ms) count++;
        else break;
    }
    return count;
}

function slotDelay() {
    var now = Date.now();
    var at = Math.max(now, _nextSlot);
    _nextSlot = at + SLOT_MS;
    return at - now;
}
