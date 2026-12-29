import QtQuick
import "KeySigns.js" as KeySigns

// Over a line of keys: each lights under the pointer and is pressed there.
Item {
    id: root
    property string words: ""
    property int lead: 0            // cells before the first
    signal hinted(string words, string sign)
    Repeater {
        model: root.visible ? KeySigns.pieces(root.words) : []
        THand {
            id: one
            required property var modelData
            x: (root.lead + one.modelData.at) * Tui.cw
            width: one.modelData.text.length * Tui.cw
            height: Tui.ch
            Accessible.role: Accessible.Button
            Accessible.name: one.modelData.words.slice(one.modelData.words.indexOf(" ") + 1)
            onClicked: root.hinted(one.modelData.words.toLowerCase(), one.modelData.sign.toLowerCase())    // a look may write in capitals
            Rectangle { anchors.fill: parent; visible: one.over; color: Tui.accent }
            TText { width: parent.width; visible: one.over; elide: Text.ElideNone; say: one.modelData.text; color: Tui.inkOnAccent }
        }
    }
}
