pragma Singleton
import QtQuick
QtObject {
    property var on: ({ "TEST-1": true })      // the monitors Ryoku has the tile on
    property string style: "ryoku"              // Ryoku's switch: Original is the widget's id
    property var size: ({})                     // the preset of the tile, by monitor
    function setFor(monitor, key, value) { if (key !== "edgeDrawersSize") throw new Error("not ours: " + key); size = Object.assign({}, size, { [monitor]: value }); }
    function get(key, monitor) { if (key === "edgeDrawersSize") return size[monitor] || ""; return key === "edgeDrawersEnabled" ? on[monitor] === true : key === "edgeDrawersStyle" ? style : undefined; }
    function set(key, value) { if (key !== "edgeDrawersStyle") throw new Error("not ours: " + key); style = value; }
}
