.pragma library

var cards = [
    {id:"magician", number:"I", name:"The Magician", role:"The Grimoire", color:"#783f43"},
    {id:"priestess", number:"II", name:"The High Priestess", role:"Notifications", color:"#67617a"},
    {id:"hermit", number:"IX", name:"The Hermit", role:"Focus", color:"#796744"},
    {id:"wheel", number:"X", name:"Wheel of Fortune", role:"System and power", color:"#8c683d"},
    {id:"temperance", number:"XIV", name:"Temperance", role:"Audio", color:"#56736a"},
    {id:"star", number:"XVII", name:"The Star", role:"Connectivity", color:"#536c5b"},
    {id:"moon", number:"XVIII", name:"The Moon", role:"Music", color:"#555d78"},
    {id:"sun", number:"XIX", name:"The Sun", role:"Observatory", color:"#9d713d"},
    {id:"chariot", number:"VII", name:"The Chariot", role:"Workspaces", color:"#6e7152"}
]

function roman(n) {
    if (!Number.isInteger(n) || n < 1 || n > 99) return String(n);
    var result = "";
    var values = [90,50,40,10,9,5,4,1];
    var symbols = ["XC","L","XL","X","IX","V","IV","I"];
    for (var i=0; i<values.length; i++)
        while (n >= values[i]) { result += symbols[i]; n -= values[i]; }
    return result;
}

function workspaces(rows, output) {
    var hasOutput = rows.some(function(w) { return !!w.output; });
    return rows.filter(function(w) {
        return !w.special && (!hasOutput || !output || w.output === output);
    });
}

function key(w) { return w.id !== undefined ? w.id : w.name; }
function label(w, index) {
    var n = Number(w.index !== undefined ? w.index : w.idx !== undefined ? w.idx : w.name);
    return Number.isInteger(n) && n > 0 ? roman(n) : String(w.name || roman(index+1));
}


function wrapIndex(index, count) { return ((index % count) + count) % count; }
function relativeIndex(index, current, count) {
    var delta = wrapIndex(index-current,count);
    return delta > count/2 ? delta-count : delta;
}

var moduleIds = ["arcane","workspaces","media","clock","weather","network","audio","notifications","battery","wallpapers","settings"]
var moduleNames = {arcane:"Arcane",workspaces:"Workspaces",media:"Music",clock:"Clock and date",weather:"Weather",network:"Network",audio:"Audio",notifications:"Notifications",battery:"Battery",wallpapers:"Wallpapers",settings:"Settings"}
function normalizeOrder(order) {
    var result = []
    Array.from(order || []).forEach(id => { if (moduleIds.includes(id) && !result.includes(id)) result.push(id) })
    moduleIds.forEach(id => { if (!result.includes(id)) result.push(id) })
    return result
}
function moveModule(order,index,delta) {
    var result = normalizeOrder(order)
    var next = index+delta
    if (index >= 0 && index < result.length && next >= 0 && next < result.length) {
        var id = result[index]
        result.splice(index,1)
        result.splice(next,0,id)
    }
    return result
}
function splitModules(ids) {
    var clock = ids.indexOf("clock"), music = ids.indexOf("media")
    var first = clock < 0 ? music : music < 0 ? clock : Math.min(clock,music)
    var last = clock < 0 ? music : music < 0 ? clock : Math.max(clock,music)
    if (first < 0) first = last = Math.floor(ids.length/2)
    return {left:ids.slice(0,first),middle:ids.slice(first,last+1),right:ids.slice(last+1)}
}

var defaultPositions = {arcane:"left",workspaces:"left",media:"center",clock:"center",weather:"right",network:"right",audio:"right",notifications:"right",battery:"right",wallpapers:"right",settings:"right"}
function modulePosition(id, positions) {
    var value = positions && positions[id]
    return ["left","center","right"].includes(value) ? value : defaultPositions[id] || "right"
}
function positionModule(positions,id,position) {
    var result = Object.assign({},positions || {})
    if (moduleIds.includes(id) && ["left","center","right"].includes(position)) result[id]=position
    return result
}
function groupModules(ids,positions) {
    return {left:ids.filter(id=>modulePosition(id,positions)==="left"),
        middle:ids.filter(id=>modulePosition(id,positions)==="center"),
        right:ids.filter(id=>modulePosition(id,positions)==="right")}
}
