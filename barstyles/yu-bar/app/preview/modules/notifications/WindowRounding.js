.pragma library

// Hyprland decoration:rounding, shared by every NotificationCard so opening the
// history panel does not spawn one hyprctl per card. Stale after maxAgeMs so a
// rounding change made in the Hub reaches the next toast.
var value = -1;
var fetchedAt = 0;
var maxAgeMs = 5000;

function fresh() {
    return value >= 0 && (Date.now() - fetchedAt) < maxAgeMs;
}

function store(v) {
    value = v;
    fetchedAt = Date.now();
}
