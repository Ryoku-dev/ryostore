pragma Singleton
import QtQuick
QtObject {
    property var on: ({ "TEST-1": true })      // the monitors Ryoku has the tile on
    property string style: "ryoku"              // Ryoku's switch: Original is the widget's id
    function get(key, monitor) { return key === "edgeDrawersEnabled" ? on[monitor] === true : key === "edgeDrawersStyle" ? style : undefined; }
}
