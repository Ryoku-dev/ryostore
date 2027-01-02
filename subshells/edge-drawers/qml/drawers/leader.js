.pragma library
// What outlives the drawers' windows: each drawer's open state, unsaved setting
// edits, the todo list's notice, what can be undone in the task and event lists,
// the hardware the system drawer found, its graphs when it last closed, how often a drawer came to the front, and
// which groups of the settings pages are open.
var state = { drawers: {}, pending: {}, notice: "", undo: [], undoEvents: [], sysShape: null, sysGraphs: null, turns: 0, unfolded: {} };
function drawer(id) {
    if (!state.drawers[id]) state.drawers[id] = { mode: "", page: "main", openScreen: "" };
    return state.drawers[id];
}
