import QtQuick
import QtQuick.Effects
import Quickshell
import "../kit"

// The agent's card beside the terminal greeting: drawn here once per agent, saved as a picture that fastfetch shows.
Item {
    id: root
    readonly property var who: Agents.current
    readonly property string to: (Quickshell.env("XDG_DATA_HOME") || Quickshell.env("HOME") + "/.local/share") + "/ryoku/eridu/"
    readonly property bool set: Prefs.terminal && who.id !== "" && pic.status === Image.Ready
    readonly property string sign: who.id + Look.voltA + Look.dark
    width: 640; height: 860
    onSetChanged: late.restart()
    onSignChanged: late.restart()
    Timer {
        id: late
        interval: 700
        onTriggered: {
            if (!root.set) return;
            const w = root.who;
            Quickshell.execDetached(["sh", "-c", 'mkdir -p "$1" && printf "%s\n" "$2" "$3" "$4" > "$1/terminal.txt"', "sh", root.to, w.full, w.faction, w.element[0].toUpperCase() + w.element.slice(1) + " / " + w.role]);
            // the letters follow light and dark, but only while the greeting is still ours
            Quickshell.execDetached(["sh", "-c", 'head -c 8 "${XDG_CONFIG_HOME:-$HOME/.config}/fastfetch/config.jsonc" | grep -q "^// eridu" && exec "$1" terminal "$2"', "sh", Agents.tool, Look.dark ? "on" : "light"]);
            root.grabToImage(r => r.saveToFile(root.to + "terminal.png"));
        }
    }
    // the slab leans past its own edges by this much
    readonly property real slack: height * 0.13 / 2 + 4
    component Lean: Slab { property real inset: 0; anchors { fill: parent; margins: inset; leftMargin: root.slack + inset; rightMargin: root.slack + inset } lean: 0.13; radius: 34 - inset * 0.6 }
    Lean { color: Look.voltA }
    Lean { inset: 9; color: "#0A0A0A" }
    Item {
        id: art
        anchors.fill: parent
        layer.enabled: true
        layer.effect: MultiEffect { maskEnabled: true; maskSource: hole; maskThresholdMin: 0.5; maskSpreadAtMin: 1 }
        Rectangle { anchors.fill: parent; color: root.who.accent }
        Backdrop { anchors.fill: parent; word: root.who.name.toUpperCase(); rows: 5; size: 220 / Look.s; tilt: -13; running: false; tone: Qt.rgba(0, 0, 0, 0.22) }
        Pattern { anchors.fill: parent; kind: "hatch"; strength: 0.12 }
        Image {
            id: pic
            source: root.who.id ? Qt.resolvedUrl("../select/faces/" + root.who.id + ".webp") : ""
            width: parent.width * 1.2; height: width * 1.25
            anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 120 }
            mipmap: true
        }
        Rectangle { width: parent.width; height: 190; anchors.bottom: parent.bottom; color: "#0A0A0A" }
        Rectangle { width: parent.width; height: 9; y: parent.height - 199; color: Look.voltA }
        Element { x: 72; y: parent.height - 150; size: 92 / Look.s; kind: root.who.element }
        Text {
            x: 184; width: parent.width - x - 160; height: 110; y: parent.height - 158; verticalAlignment: Text.AlignVCenter
            text: root.who.name.toUpperCase(); color: "#F4F4F4"
            font.family: "Anton"; font.pixelSize: 96; fontSizeMode: Text.HorizontalFit; minimumPixelSize: 40
        }
    }
    Item { id: hole; anchors.fill: parent; visible: false; layer.enabled: true; Lean { inset: 20; color: "black" } }
}
