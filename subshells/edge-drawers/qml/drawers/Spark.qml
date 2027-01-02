import QtQuick
import "kit"
import "sysinfo.js" as Sys

// a small line graph of the last 30 seconds, and dimmed before it what was there
// when the drawer last closed. A `share` is a percentage; other values are shown
// against the largest of them.
Canvas {
    id: sp
    required property real fs
    property var values: []
    property var old: []
    property var second: []
    property var oldSecond: []
    property bool share: true
    readonly property var inks: [Theme.accent, Theme.hair, Theme.trim.grid]
    width: parent ? parent.width : 0
    height: sp.fs * 1.3
    onValuesChanged: requestPaint()
    onOldChanged: requestPaint()
    onInksChanged: requestPaint()
    onPaint: {
        const g = getContext("2d"), w = sp.width, h = sp.height, A = Theme.accent;
        g.reset();
        if (Theme.trim.etched) {
            // a plate with a cut corner, so that an empty graph is seen to be one, and
            // a line along its floor, which the readings take over from the right
            const cut = 5;
            g.beginPath(); g.moveTo(0, 0); g.lineTo(w - cut, 0); g.lineTo(w, cut); g.lineTo(w, h); g.lineTo(0, h); g.closePath();
            g.fillStyle = Qt.rgba(Theme.hair.r, Theme.hair.g, Theme.hair.b, Theme.hair.a * 0.6); g.fill();
            g.clip();
            g.fillStyle = Qt.rgba(A.r, A.g, A.b, 0.4); g.fillRect(0, h - 1, w, 1);
        }
        // quarters of the time, and a floor to stand on
        if (Theme.trim.grid.a > 0) {
            g.strokeStyle = Theme.trim.grid; g.lineWidth = 1; g.beginPath();
            for (let i = 0; i < (Theme.trim.ruled ? 5 : 0); i++) { const x = Math.round(i * (w - 1) / 4) + 0.5; g.moveTo(x, 0); g.lineTo(x, h); }
            g.moveTo(0, h - 0.5); g.lineTo(w, h - 0.5); g.stroke();
        }
        const was = Sys.before(sp.old, sp.values), wasSecond = Sys.before(sp.oldSecond, sp.second);
        const all = was.concat(sp.values, wasSecond, sp.second);
        const max = sp.share ? Sys.top(all) : Math.max(1, ...all);
        const dx = w / (Sys.SPAN - 1);
        // `after` is how many readings are to the right of these
        const line = (vals, after, alpha, fill) => {
            if (vals.length < 2) return;
            const x0 = w - (vals.length - 1 + after) * dx;
            g.globalAlpha = alpha;
            g.beginPath();
            vals.forEach((v, i) => {
                const y = h - 1 - Math.min(1, v / max) * (h - 2);
                if (i === 0) g.moveTo(x0, y); else g.lineTo(x0 + i * dx, y);
            });
            g.strokeStyle = A; g.lineWidth = 1.2; g.stroke();
            if (!fill) return;
            g.lineTo(x0 + (vals.length - 1) * dx, h); g.lineTo(x0, h); g.closePath();
            g.fillStyle = Qt.rgba(A.r, A.g, A.b, 0.25); g.fill();
        };
        line(was, sp.values.length, 0.4, true);
        line(wasSecond, sp.second.length, 0.25, false);
        line(sp.values, 0, 1, true);
        line(sp.second, 0, 0.6, false);
    }
}
