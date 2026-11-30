// Original pixel-art definitions for Ryoku Navbar Pets.
// Every sprite is a list of rects on a 16x16 grid; no upstream artwork is used.

var THEMES = [
  { id: "dawn",    name: "Dawn",    skyTop: "#2b1f3d", skyBottom: "#c86b6b", far: "#6b405c", near: "#3d2b45", ground: "#241c2e", tint: "#f0a6a0" },
  { id: "meadow",  name: "Meadow",  skyTop: "#123044", skyBottom: "#3f8c8c", far: "#2c6b63", near: "#1d4a46", ground: "#14302f", tint: "#9ad7b2" },
  { id: "dusk",    name: "Dusk",    skyTop: "#1b1b38", skyBottom: "#70406b", far: "#49345e", near: "#2e2547", ground: "#1d1930", tint: "#c99ad6" },
  { id: "night",   name: "Night",   skyTop: "#0a1024", skyBottom: "#1c2c4a", far: "#1a2542", near: "#121a30", ground: "#0c1222", tint: "#9fb8ff" },
  { id: "candy",   name: "Candy",   skyTop: "#3a1f42", skyBottom: "#a85c8c", far: "#7a4275", near: "#502e57", ground: "#33203a", tint: "#ffb3d1" }
];

function theme(id) {
  for (var i = 0; i < THEMES.length; i++) if (THEMES[i].id === id) return THEMES[i];
  return THEMES[0];
}

function rect(x, y, w, h, color) { return { x: x, y: y, w: w, h: h, c: color }; }

// Shared quadruped builder. `kind` selects ears/tail/markings.
function quad(colors, kind, phase) {
  var b = colors.body, l = colors.light, a = colors.accent, d = colors.dark;
  var p = [];
  // ground shadow
  p.push(rect(3, 14, 10, 1, "rgba(0,0,0,0.28)"));
  // tail
  if (kind === "fox") {
    p.push(rect(12, phase ? 5 : 7, 3, 4, l));
    p.push(rect(14, phase ? 4 : 6, 1, 2, a));
  } else if (kind === "dog") {
    p.push(rect(12, phase ? 6 : 8, 3, 2, b));
    p.push(rect(14, phase ? 5 : 7, 1, 2, l));
  } else if (kind === "rat") {
    p.push(rect(12, 11, 3, 1, a));
    p.push(rect(14, 10, 1, 2, a));
  } else {
    p.push(rect(12, phase ? 6 : 8, 2, 2, b));
    p.push(rect(13, phase ? 4 : 6, 1, 2, l));
  }
  // legs (two-frame walk cycle)
  var legA = phase ? 4 : 5;
  var legB = phase ? 9 : 8;
  p.push(rect(legA, 12, 2, 2, b));
  p.push(rect(legB, 12, 2, 2, b));
  p.push(rect(legA, 13, 2, 1, d));
  p.push(rect(legB, 13, 2, 1, d));
  // body + belly
  p.push(rect(4, 7, 8, 6, b));
  p.push(rect(5, 9, 5, 3, l));
  // head
  p.push(rect(2, 4, 7, 6, b));
  // ears / markings
  if (kind === "panda") {
    p.push(rect(2, 2, 3, 3, d));
    p.push(rect(6, 2, 3, 3, d));
    p.push(rect(3, 5, 2, 2, d));
    p.push(rect(7, 5, 2, 2, d));
  } else if (kind === "dog") {
    p.push(rect(1, 4, 2, 4, d));
    p.push(rect(8, 4, 2, 4, d));
    p.push(rect(3, 6, 1, 1, d));
    p.push(rect(7, 6, 1, 1, d));
  } else if (kind === "rat") {
    p.push(rect(2, 2, 3, 3, l));
    p.push(rect(6, 2, 3, 3, l));
    p.push(rect(3, 3, 1, 1, a));
    p.push(rect(7, 3, 1, 1, a));
    p.push(rect(3, 6, 1, 1, d));
    p.push(rect(7, 6, 1, 1, d));
  } else if (kind === "frog") {
    p.push(rect(2, 3, 2, 2, l));
    p.push(rect(7, 3, 2, 2, l));
    p.push(rect(3, 4, 2, 2, l));
    p.push(rect(7, 4, 2, 2, l));
    p.push(rect(2, 7, 7, 1, d));
  } else {
    // cat / fox pointed ears
    p.push(rect(2, 2, 2, 3, kind === "fox" ? d : l));
    p.push(rect(7, 2, 2, 3, kind === "fox" ? d : l));
    p.push(rect(3, 3, 1, 1, a));
    p.push(rect(7, 3, 1, 1, a));
    p.push(rect(3, 6, 1, 1, d));
    p.push(rect(7, 6, 1, 1, d));
  }
  // face
  p.push(rect(4, 7, 3, 1, a));
  p.push(rect(5, 8, 1, 1, d));
  if (kind === "panda") {
    p.push(rect(3, 6, 2, 2, d));
    p.push(rect(7, 6, 2, 2, d));
  }
  return p;
}

function bird(colors, phase) {
  var b = colors.body, l = colors.light, a = colors.accent, d = colors.dark;
  var p = [];
  p.push(rect(5, phase ? 12 : 11, 2, 2, d));
  p.push(rect(9, phase ? 11 : 12, 2, 2, d));
  p.push(rect(4, 5, 8, 8, b));
  p.push(rect(5, 7, 5, 4, l));
  p.push(rect(3, phase ? 7 : 6, 3, 5, l));
  p.push(rect(11, phase ? 6 : 7, 2, 4, l));
  p.push(rect(5, 2, 6, 5, b));
  p.push(rect(4, 4, 1, 1, d));
  p.push(rect(10, 4, 1, 1, d));
  p.push(rect(7, 5, 2, 2, a));
  return p;
}

var SPECIES = [
  { id: "cat",   name: "Cat",   colors: { body: "#e09a4a", light: "#f6c982", accent: "#e8788e", dark: "#3a2a25" }, kind: "cat" },
  { id: "dog",   name: "Dog",   colors: { body: "#a9764f", light: "#d7b08a", accent: "#f0a3a3", dark: "#3d2b24" }, kind: "dog" },
  { id: "panda", name: "Panda", colors: { body: "#f2f0ea", light: "#ffffff", accent: "#d97b8c", dark: "#26242b" }, kind: "panda" },
  { id: "fox",   name: "Fox",   colors: { body: "#d9663f", light: "#f4bc86", accent: "#f2e5cf", dark: "#34251f" }, kind: "fox" },
  { id: "rat",   name: "Rat",   colors: { body: "#8d94a5", light: "#c8cede", accent: "#e79aa9", dark: "#2d3140" }, kind: "rat" },
  { id: "frog",  name: "Frog",  colors: { body: "#6dbb6a", light: "#a9df9b", accent: "#f3d36b", dark: "#233d28" }, kind: "frog" },
  { id: "bird",  name: "Bird",  colors: { body: "#5aa7d6", light: "#9fd4ef", accent: "#f2c14e", dark: "#243c52" }, kind: "bird" },
  { id: "dragon",name: "Dragon",colors: { body: "#9a76d6", light: "#c9aef0", accent: "#f2d36b", dark: "#2f2447" }, kind: "cat" }
];

function sprite(id, phase) {
  for (var i = 0; i < SPECIES.length; i++) {
    if (SPECIES[i].id !== id) continue;
    var s = SPECIES[i];
    if (s.id === "bird") return bird(s.colors, phase);
    var parts = quad(s.colors, s.kind, phase);
    if (s.id === "dragon") {
      parts.push(rect(2, 1, 2, 2, s.colors.accent));
      parts.push(rect(7, 1, 2, 2, s.colors.accent));
      parts.push(rect(10, 5, 3, 4, s.colors.light));
    }
    return parts;
  }
  return quad(SPECIES[0].colors, "cat", phase);
}

function byId(id) {
  for (var i = 0; i < SPECIES.length; i++) if (SPECIES[i].id === id) return SPECIES[i];
  return SPECIES[0];
}
