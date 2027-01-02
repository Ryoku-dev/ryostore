pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import "kit"

// The keys and mouse actions of a drawer: its own, then those they all have.
// F1 or Ctrl+/ opens it; so does the `?` button. Up and Down scroll it.
//
// own: [[title, [[keys, what they do], ...]], ...]
FocusScope {
    id: root

    required property var ctl
    property var own: []
    readonly property var cfg: root.ctl.cfg
    readonly property real fs: root.cfg.fontSize

    readonly property var sections: root.own.concat([
        ["Drawer", [
            ["Click elsewhere", "close it"],
            ["The pin, Ctrl+P", "keep it open, or not"],
            ["F1, Ctrl+/", "these keys"],
            ["Ctrl+,", "settings"],
            ["Escape", "go back, then close"]
        ]],
        ["Settings", [
            ["Up / Down, Tab, Ctrl+K / Ctrl+J", "move between settings"],
            ["Left / Right, Ctrl+H / Ctrl+L", "change the setting"],
            ["Enter, Space", "flip a switch, the next choice, or type"]
        ]]
    ])

    Keys.onPressed: event => {
        const step = root.fs * 2, ctrl = event.modifiers === Qt.ControlModifier;
        if (event.key === Qt.Key_Down || (ctrl && event.key === Qt.Key_J)) flick.contentY = Math.min(flick.contentY + step, Math.max(0, flick.contentHeight - flick.height));
        else if (event.key === Qt.Key_Up || (ctrl && event.key === Qt.Key_K)) flick.contentY = Math.max(0, flick.contentY - step);
        else return;
        event.accepted = true;
    }

    PageHeader { id: head; ctl: root.ctl; title: "Keys" }

    Card {
        cfg: root.cfg
        sheet: true
        pad: 4
        anchors.top: head.bottom
        anchors.topMargin: 8
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        Flickable {
            id: flick
            anchors.fill: parent
            contentHeight: body.implicitHeight
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            ScrollBar.vertical: ScrollBar { policy: flick.contentHeight > flick.height ? ScrollBar.AsNeeded : ScrollBar.AlwaysOff }
    
            Column {
                id: body
                width: flick.width - 6
                spacing: 2
                Repeater {
                    model: root.sections
                    delegate: Column {
                        id: sec
                        required property var modelData
                        width: body.width
                        spacing: 2
                        SectionLabel {
                            cfg: root.cfg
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
                                    cfg: root.cfg
                                    width: parent.width * 0.42
                                    text: row.modelData[0]
                                    wrapMode: Text.Wrap
                                    color: Theme.bright
                                    fs: root.fs - 1
                                    strong: true
                                }
                                PlainLabel {
                                    id: what
                                    cfg: root.cfg
                                    anchors.left: keyText.right
                                    anchors.leftMargin: 8
                                    anchors.right: parent.right
                                    text: row.modelData[1]
                                    wrapMode: Text.Wrap
                                    color: Theme.dim
                                    fs: root.fs - 1
                                }
                            }
                        }
                    }
                }
                Item { width: 1; height: 8 }
            }
        }
    }
}
