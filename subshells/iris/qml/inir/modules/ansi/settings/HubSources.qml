pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.modules.ansi.style

// Where the Hub's list comes from, and whether this computer counts in its votes.
FocusScope {
    id: root
    Column {
        x: Tui.cw
        width: parent.width - Tui.cw * 2
        TText { label: true; say: Translation.tr("Sources"); font.bold: true; color: Tui.accent }
        TText {
            width: parent.width
            wrapMode: Text.Wrap
            say: Translation.tr("Everything in the official hub is reviewed before it is published. Other sources are not: add only the ones you trust.")
            color: Tui.soft
        }
        Item { width: 1; height: Tui.ch }
        Repeater {
            model: Hub.sources
            Item {
                id: source
                required property var modelData
                readonly property bool own: Hub.extraSources.includes(source.modelData.source)
                width: parent.width
                height: Tui.ch * 2
                TText { width: parent.width - remove.width; say: source.modelData.name || source.modelData.source }
                TText { y: Tui.ch; width: parent.width; say: source.modelData.error || source.modelData.source; color: source.modelData.error ? Tui.red : Tui.dim }
                TButton { id: remove; anchors.right: parent.right; visible: source.own; danger: true; label: Translation.tr("Remove"); onClicked: Hub.removeSource(source.modelData.source) }
            }
        }
        Item { width: 1; height: Tui.ch }
        TField {
            id: address
            width: parent.width
            focus: true
            prompt: "+ "
            placeholder: Translation.tr("Address of an index.json, or a folder")
            input.activeFocusOnTab: true
            onEntered: if (text.trim().length > 0) { Hub.addSource(text); clear() }
        }
        Item { width: 1; height: Tui.ch }
        TCheck { focusable: true; held: Hub.sharing; words: Translation.tr("Count my votes and installs"); onClicked: Hub.setSharing(!Hub.sharing) }
        TText { x: Tui.cw * 5; width: parent.width - x; wrapMode: Text.Wrap; say: Translation.tr("Without your name, from a key kept on this computer"); color: Tui.dim }
    }
}
