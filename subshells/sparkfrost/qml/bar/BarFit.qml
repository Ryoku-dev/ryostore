import QtQuick

// Keeps the bar's right group (the figures and the status icons) clear of
// the clock. It works out how wide the group would be at each squeeze
// level and picks the first one that fits the room it has:
//   0 everything
//   1 the song's title shorter (120 px)
//   2 the figures without their dotted rules
//   3 no GPU            4 no temperature
//   5 the song's title short (60 px)
//   6 no memory         7 only the song's marker, no drives
//   8 no network
// Before a figure you asked for goes, the landscape gives up the room
// kept for it (`lend`), but for a strip.
// It squeezes at once when the group no longer fits and lets go one level
// only when that level fits with `spare` px over, so figures whose width
// changes every second (5% → 15%) do not make it flicker.
QtObject {
    id: fit

    property var stats: null
    property var status: null
    // Pixels the two groups may take, including what lies between them.
    property real room: 0
    property real lend: 0
    // Fixed pixels between and around the groups (margins, frames).
    property real between: 16
    property real spare: 12
    property int level: 0

    readonly property int top: 8
    readonly property var needs: {
        const a = [];
        for (let l = 0; l <= fit.top; l++)
            a.push((fit.stats ? fit.stats.widthAt(l) : 0) + (fit.status ? fit.status.widthAt(l) : 0) + fit.between);
        return a;
    }

    function roomAt(l) {
        return fit.room + (l >= 2 ? fit.lend : 0);
    }
    function refit() {
        if (fit.room <= 0)
            return;
        let l = fit.level;
        while (l < fit.top && fit.needs[l] > fit.roomAt(l))
            l++;
        while (l > 0 && fit.needs[l - 1] + fit.spare <= fit.roomAt(l - 1))
            l--;
        if (l !== fit.level)
            fit.level = l;
    }

    onNeedsChanged: fit.refit()
    onRoomChanged: fit.refit()
    onLendChanged: fit.refit()
}
