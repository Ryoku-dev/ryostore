.pragma library
// What the copies of one view share. Each monitor has a copy, made and destroyed with its
// window: the hardware the system drawer found, its graphs when it last closed, and which
// groups of the settings pages are open. Anything else belongs in Main.qml or a store.
var state = { hardware: null, graphs: null, unfolded: {} };
