import QtQuick

// An empty place is drawn and named, never left blank.
Item {
    id: root
    property string text: "EMPTY"
    property real size: 34
    Pattern { kind: "hatch"; anchors.fill: parent; strength: Look.dark ? 0.05 : 0.07 }
    Say { anchors.centerIn: parent; width: Math.min(implicitWidth, parent.width); voice: "anton"; size: root.size; text: root.text; color: Look.rimHi; rotation: -6 }
}
