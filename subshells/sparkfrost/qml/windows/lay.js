.pragma library

// Where every window's picture goes. groups: [{ ratios: [width / height] }];
// the pictures of all of them get one height, the largest that fits into
// width x height, and every row is centred, so the page is the same left and
// right. Returns { h, height, groups: [{ x, y, w, h, cards: [{ x, y, w, h }] }] },
// the cards inside their group; h of a card is its picture's.
const GAP = 18, PAD = 16, HEAD = 44, FOOT = 46, SPACE = 22, LEAST = 128;

function cardWidth(ratio, h) {
    return Math.round(Math.max(LEAST, Math.min(2.4, Math.max(0.6, ratio || 1.6)) * h));
}
// One group no wider than `room`: its cards in as few rows as that takes,
// of even length.
function group(g, h, room) {
    const w = g.ratios.map(r => Math.min(room - 2 * PAD, cardWidth(r, h)));
    const inside = room - 2 * PAD, all = w.reduce((a, b) => a + b + GAP, -GAP);
    let rows = [[]], used = 0;
    const share = all / Math.max(1, Math.ceil(all / inside));
    w.forEach((x, i) => {
        const now = rows[rows.length - 1];
        if (now.length && (used + GAP + x > inside || (rows.length < Math.ceil(all / inside) && used + (GAP + x) / 2 > share))) {
            rows.push([i]);
            used = x;
        } else {
            used += (now.length ? GAP : 0) + x;
            now.push(i);
        }
    });
    const wide = r => r.reduce((a, i) => a + w[i] + GAP, -GAP);
    const inner = Math.max(LEAST, ...rows.map(r => r.length ? wide(r) : 0));
    const cards = [];
    rows.forEach((r, n) => {
        let x = PAD + (inner - (r.length ? wide(r) : 0)) / 2;
        for (const i of r) {
            cards[i] = { x: Math.round(x), y: HEAD + n * (h + FOOT + GAP), w: w[i], h: h };
            x += w[i] + GAP;
        }
    });
    return { w: inner + 2 * PAD, h: HEAD + rows.length * (h + FOOT + GAP) - GAP + PAD - 4, cards: cards };
}
function at(groups, h, width) {
    const made = groups.map(g => group(g, h, width));
    const rows = [];
    let used = Infinity;
    for (const g of made) {
        if (used + SPACE + g.w > width) {
            rows.push([g]);
            used = g.w;
        } else {
            rows[rows.length - 1].push(g);
            used += SPACE + g.w;
        }
    }
    let y = 0;
    for (const r of rows) {
        const tall = Math.max(...r.map(g => g.h));
        let x = (width - r.reduce((a, g) => a + g.w + SPACE, -SPACE)) / 2;
        for (const g of r) {
            g.x = Math.round(x);
            g.y = y;
            g.h = tall;
            x += g.w + SPACE;
        }
        y += tall + SPACE;
    }
    return { h: h, height: Math.max(0, y - SPACE), groups: made };
}
function lay(groups, width, height, most) {
    if (!groups.length || width < 200)
        return { h: 0, height: 0, groups: [] };
    let low = 40, high = most || 340, best = at(groups, low, width);
    while (low <= high) {
        const mid = (low + high) >> 1, t = at(groups, mid, width);
        if (t.height <= height) {
            best = t;
            low = mid + 1;
        } else {
            high = mid - 1;
        }
    }
    const top = Math.max(0, Math.round((height - best.height) / 2));
    for (const g of best.groups)
        g.y += top;
    return best;
}
