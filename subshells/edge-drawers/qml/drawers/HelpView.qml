pragma ComponentBehavior: Bound
import QtQuick
import "kit"
import "keys.js" as Keymap

// The keys and mouse actions of a drawer: its own, then those they all have.
// F1 or Ctrl+/ opens it; so does the `?` button. `sections` are as in keys.js.
Page {
    id: root

    title: "Keys"
    spacing: 2
    required property var sections
    readonly property var keys: [["This page", [
        { keys: "Up / Down, Ctrl+K / Ctrl+J", does: "scroll", run: at => root.flick.scroll(root.fs * (at ? 2 : -2)) }
    ]]]
    Keys.onPressed: event => Keymap.handle(event, root.keys)

    Repeater {
        model: root.sections
        delegate: Column {
            id: sec
            required property var modelData
            width: parent ? parent.width : 0
            spacing: 2
            SectionLabel {
                base: root.fs
                topPadding: 10
                bottomPadding: 2
                text: sec.modelData[0]
            }
            Repeater {
                model: sec.modelData[1]
                delegate: Item {
                    id: row
                    required property var modelData
                    width: sec.width
                    height: Math.max(keyText.implicitHeight, what.implicitHeight) + 6
                    PlainLabel {
                        id: keyText
                        width: parent.width * 0.42
                        text: Keymap.shown(row.modelData)
                        wrapMode: Text.Wrap
                        color: Theme.bright
                        fs: root.fs - 1
                        strong: true
                    }
                    PlainLabel {
                        id: what
                        anchors.left: keyText.right
                        anchors.leftMargin: 8
                        anchors.right: parent.right
                        text: row.modelData.does
                        wrapMode: Text.Wrap
                        color: Theme.dim
                        fs: root.fs - 1
                    }
                }
            }
        }
    }
}
