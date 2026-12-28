.pragma library
// The board's trees, as plain values: every function returns a new tree and leaves the one it was given alone.

var shipped = [
    { name: "main", root: { dir: "h", sizes: [32, 40, 28], kids: [
        { dir: "v", sizes: [22, 36, 42], kids: [{ module: "clock" }, { module: "calendar" }, { module: "weather" }] },
        { dir: "v", sizes: [30, 70], kids: [{ module: "media" }, { module: "system" }] },
        { dir: "v", sizes: [58, 42], kids: [{ module: "controls" }, { module: "notices" }] }
    ] } },
    { name: "system", root: { dir: "v", sizes: [46, 54], kids: [
        { dir: "h", sizes: [64, 36], kids: [{ module: "system" }, { module: "fetch" }] },
        { dir: "h", sizes: [64, 36], kids: [{ module: "processes" }, { dir: "v", sizes: [60, 40], kids: [{ module: "network" }, { module: "audio" }] }] }
    ] } },
    { name: "desk", root: { dir: "h", sizes: [30, 40, 30], kids: [
        { dir: "v", sizes: [62, 38], kids: [{ module: "todo" }, { module: "timer" }] },
        { module: "notes" },
        { dir: "v", sizes: [36, 64], kids: [{ module: "workspaces" }, { module: "clipboard" }] }
    ] } }
]

// What a new page can start as.
var templates = [{ name: "blank", root: { module: "clock" } }].concat(shipped, [
    { name: "logs", root: { dir: "h", sizes: [62, 38], kids: [
        { module: "journal" },
        { dir: "v", sizes: [56, 44], kids: [{ module: "processes" }, { module: "network" }] }
    ] } },
    { name: "outside", root: { dir: "v", sizes: [46, 54], kids: [
        { dir: "h", sizes: [60, 40], kids: [{ module: "sky" }, { module: "weather" }] },
        { dir: "h", sizes: [30, 30, 40], kids: [{ module: "world" }, { module: "agenda" }, { module: "news" }] }
    ] } },
    { name: "break", root: { dir: "h", sizes: [58, 42], kids: [
        { dir: "v", sizes: [64, 36], kids: [{ module: "snake" }, { module: "visualizer" }] },
        { dir: "v", sizes: [42, 26, 32], kids: [{ module: "scene" }, { module: "media" }, { module: "lyrics" }] }
    ] } }
])

// What the home of Settings can be; the first is how it comes.
var homes = [
    { title: "As it came", root: { dir: "v", sizes: [58, 42], kids: [{ dir: "h", sizes: [56, 44], kids: [{ module: "desktop" }, { module: "fetch" }] }, { module: "year" }] } },
    { title: "At hand", root: { dir: "h", sizes: [56, 44], kids: [{ module: "options" }, { dir: "v", sizes: [50, 50], kids: [{ module: "desktop" }, { module: "controls" }] }] } },
    { title: "Machine", root: { dir: "v", sizes: [54, 46], kids: [{ dir: "h", sizes: [62, 38], kids: [{ module: "system" }, { module: "fetch" }] }, { dir: "h", sizes: [50, 50], kids: [{ module: "processes" }, { module: "desktop" }] }] } },
    { title: "Day", root: { dir: "h", sizes: [36, 64], kids: [{ dir: "v", sizes: [44, 56], kids: [{ module: "clock" }, { module: "weather" }] }, { dir: "v", sizes: [54, 46], kids: [{ dir: "h", sizes: [50, 50], kids: [{ module: "agenda" }, { module: "todo" }] }, { module: "desktop" }] }] } },
    { title: "Quiet", root: { dir: "v", sizes: [62, 38], kids: [{ module: "scene" }, { dir: "h", sizes: [50, 50], kids: [{ module: "media" }, { module: "options" }] }] } }
]
function homeOf(stored) { return clean(plain(stored)) || copy(homes[0].root) }
// Those, the ones the person kept, and the one in front of them when it is none of these.
function homesWith(kept, tree) {
    var mine = Array.from(plain(kept) || []).map(function (item, i) { return { own: i, root: clean(item && item.root) } }).filter(function (item) { return item.root !== null })
    var all = homes.concat(mine)
    return all.some(function (item) { return same(item.root, tree) }) ? all : all.concat([{ fresh: true, root: tree }])
}
function same(a, b) {
    if (!a.kids || !b.kids) return !a.kids && !b.kids && a.module === b.module && (a.tone || "") === (b.tone || "") && (a.frame || "") === (b.frame || "")
    return a.dir === b.dir && a.kids.length === b.kids.length && a.kids.every(function (kid, i) { return Math.abs(a.sizes[i] - b.sizes[i]) < 0.5 && same(kid, b.kids[i]) })
}

// A pane: its module, and the colour and the line it wears when they are its own.
function leafOf(node, module) {
    var leaf = { module: module }
    if (typeof node.tone === "string" && node.tone.length > 0) leaf.tone = node.tone
    if (typeof node.frame === "string" && node.frame.length > 0) leaf.frame = node.frame
    return leaf
}
function copy(value) { return JSON.parse(JSON.stringify(value)) }
function plain(value) { try { return copy(value) } catch (e) { return null } }

// Repairs whatever a hand-edited config holds: a node with one kid is the kid, sizes match the kids.
function clean(node, depth) {
    if (!node || (depth || 0) > 8) return null
    if (typeof node.module === "string") return leafOf(node, node.module)
    var kids = Array.from(node.kids || []).map(function (kid) { return clean(kid, (depth || 0) + 1) }).filter(function (kid) { return kid !== null })
    if (kids.length === 0) return null
    if (kids.length === 1) return kids[0]
    var sizes = kids.map(function (kid, i) { var n = Number((node.sizes || [])[i]); return n > 0 ? n : 100 / kids.length })
    var sum = sizes.reduce(function (a, b) { return a + b }, 0)
    return { dir: node.dir === "v" ? "v" : "h", sizes: sizes.map(function (n) { return n * 100 / sum }), kids: kids }
}
function pagesOf(stored) {
    var list = plain(stored)
    if (!Array.isArray(list) || list.length === 0) return copy(shipped)
    var pages = list.map(function (page, i) { return { name: String((page && page.name) || (i + 1)), root: clean(page && page.root) || { module: "clock" } } })
    return pages
}

// Where every leaf stands in a room of cells, and the lines between them a hand can drag.
function place(root, cols, rows, gap) {
    var leaves = [], seams = []
    function walk(node, path, x, y, w, h) {
        if (node.module !== undefined) { leaves.push({ path: path, module: node.module, tone: node.tone || "", frame: node.frame || "", x: x, y: y, w: w, h: h }); return }
        var along = node.dir === "h" ? w : h
        var free = along - gap * (node.kids.length - 1)
        var at = 0, used = 0
        for (var i = 0; i < node.kids.length; i++) {
            var last = i === node.kids.length - 1
            var share = node.sizes.slice(0, i + 1).reduce(function (a, b) { return a + b }, 0) / 100
            var size = last ? free - used : Math.max(1, Math.round(free * share) - used)
            if (node.dir === "h") walk(node.kids[i], path.concat([i]), x + at, y, size, h)
            else walk(node.kids[i], path.concat([i]), x, y + at, w, size)
            at += size
            used += size
            if (!last) {
                seams.push(node.dir === "h" ? { path: path, index: i, dir: "h", x: x + at, y: y, h: h, w: gap, along: free, start: x }
                    : { path: path, index: i, dir: "v", x: x, y: y + at, w: w, h: gap, along: free, start: y })
                at += gap
            }
        }
    }
    walk(root, [], 0, 0, cols, rows)
    return { leaves: leaves, seams: seams }
}
// The panes that have the room they need: the last one that does not is left out until they all do.
function fitted(root, cols, rows, gap, leastCols, leastRows) {
    for (var now = root; ;) {
        var leaves = place(now, cols, rows, gap).leaves
        var tight = leaves.filter(function (leaf) { return leaf.w < leastCols || leaf.h < leastRows })
        if (leaves.length < 2 || tight.length === 0) return now
        now = remove(now, tight[tight.length - 1].path)
    }
}
function holds(root, module) { return root.module === module || (root.kids || []).some(function (kid) { return holds(kid, module) }) }
// A module in half of the biggest pane, cut across its long side; a cell is twice as tall as it is wide.
function join(root, module, cols, rows) {
    var big = place(root, cols, rows, 0).leaves.reduce(function (most, leaf) { return leaf.w * leaf.h > most.w * most.h ? leaf : most })
    return split(root, big.path, big.w > big.h * 2 ? "h" : "v", module)
}
function at(root, path) { return path.reduce(function (node, i) { return node && node.kids ? node.kids[i] : null }, root) }
function change(root, path, how) {
    if (path.length === 0) return clean(how(copy(root)))
    var next = copy(root)
    var parent = at(next, path.slice(0, -1))
    if (!parent || !parent.kids) return next
    var i = path[path.length - 1]
    var made = how(parent.kids[i])
    if (made === null) { parent.kids.splice(i, 1); parent.sizes.splice(i, 1) }
    else parent.kids[i] = made
    return clean(next)
}
function setModule(root, path, module) { return change(root, path, function (leaf) { return leafOf(leaf, module) }) }
// One pane's colour (`tone`) or line (`frame`); "" gives it back the look's.
function dress(root, path, key, value) { return change(root, path, function (leaf) { var next = copy(leaf); next[key] = value; return next }) }
function split(root, path, dir, module) {
    // Beside a sibling in the same direction it joins the row instead of nesting.
    var parent = path.length ? at(root, path.slice(0, -1)) : null
    if (parent && parent.dir === dir) {
        var next = copy(root)
        var row = at(next, path.slice(0, -1))
        var i = path[path.length - 1]
        var half = row.sizes[i] / 2
        row.sizes.splice(i, 1, half, half)
        row.kids.splice(i + 1, 0, { module: module })
        return clean(next)
    }
    return change(root, path, function (leaf) { return { dir: dir, sizes: [50, 50], kids: [leaf, { module: module }] } })
}
function remove(root, path) { return path.length === 0 ? copy(root) : change(root, path, function () { return null }) }
function swap(root, a, b) {
    var next = copy(root)
    var one = at(next, a), two = at(next, b)
    if (!one || !two || one.module === undefined || two.module === undefined) return next
    var held = copy(one)
    ;["module", "tone", "frame"].forEach(function (key) { one[key] = two[key]; two[key] = held[key] })
    return next
}
// Where a carried pane lands on another: "" changes places with it, a side stands beside it. `x` and `y` are cells of the room.
function sideOf(leaf, x, y) {
    var far = { left: (x - leaf.x) / leaf.w, right: (leaf.x + leaf.w - x) / leaf.w, top: (y - leaf.y) / leaf.h, bottom: (leaf.y + leaf.h - y) / leaf.h }
    var side = Object.keys(far).reduce(function (a, b) { return far[b] < far[a] ? b : a })
    return far[side] < 0.27 ? side : ""
}
// A pane taken from its place and put at one side of another, with half of its room. `index` is where it stands now.
function dock(root, from, to, side) {
    var next = copy(root)
    var one = at(next, from), two = at(next, to)
    if (!one || !two || one === two || one.module === undefined) return { tree: next, index: 0 }
    var left = at(next, from.slice(0, -1)), row = to.length ? at(next, to.slice(0, -1)) : null
    var dir = side === "left" || side === "right" ? "h" : "v", after = side === "right" || side === "bottom"
    var held = copy(one)
    if (row && row.dir === dir) {
        var i = row.kids.indexOf(two), half = row.sizes[i] / 2
        row.sizes.splice(i, 1, half, half)
        row.kids.splice(after ? i + 1 : i, 0, held)
    } else {
        var was = copy(two)
        ;["module", "tone", "frame"].forEach(function (key) { delete two[key] })
        two.dir = dir
        two.sizes = [50, 50]
        two.kids = after ? [was, held] : [held, was]
    }
    var gone = left.kids.indexOf(one)
    left.kids.splice(gone, 1)
    left.sizes.splice(gone, 1)
    var order = []
    ;(function walk(node) { if (node.kids) node.kids.forEach(walk); else order.push(node) })(next)
    return { tree: clean(next), index: order.indexOf(held) }
}
// Moves the seam after `index` by a share of the row, never squeezing a side under 8%.
function drag(root, path, index, by) {
    var next = copy(root)
    var node = at(next, path)
    if (!node || !node.sizes || index < 0 || index + 1 >= node.sizes.length) return next
    var pair = node.sizes[index] + node.sizes[index + 1]
    var first = Math.max(8, Math.min(pair - 8, node.sizes[index] + by))
    if (pair < 16) return next
    node.sizes[index] = first
    node.sizes[index + 1] = pair - first
    return next
}
// The seam the keys move for a leaf: the nearest row in that direction, on the side that grows it.
function seamOf(root, path, dir) {
    for (var depth = path.length - 1; depth >= 0; depth--) {
        var node = at(root, path.slice(0, depth))
        if (node && node.dir === dir) {
            var i = path[depth]
            return i < node.kids.length - 1 ? { path: path.slice(0, depth), index: i, sign: 1 } : { path: path.slice(0, depth), index: i - 1, sign: -1 }
        }
    }
    return null
}
// The leaf the arrows reach from another: the closest one that overlaps it on that side.
function towards(leaves, from, dx, dy) {
    var here = leaves[from]
    if (!here) return 0
    var best = from, near = Infinity
    leaves.forEach(function (leaf, i) {
        if (i === from) return
        var gap = dx > 0 ? leaf.x - (here.x + here.w) : dx < 0 ? here.x - (leaf.x + leaf.w) : dy > 0 ? leaf.y - (here.y + here.h) : here.y - (leaf.y + leaf.h)
        if (gap < 0) return
        var over = dx !== 0 ? Math.min(leaf.y + leaf.h, here.y + here.h) - Math.max(leaf.y, here.y) : Math.min(leaf.x + leaf.w, here.x + here.w) - Math.max(leaf.x, here.x)
        if (over <= 0) return
        var side = dx !== 0 ? Math.abs(leaf.y - here.y) : Math.abs(leaf.x - here.x)
        var score = gap * 1000 + side
        if (score < near) { near = score; best = i }
    })
    return best
}
