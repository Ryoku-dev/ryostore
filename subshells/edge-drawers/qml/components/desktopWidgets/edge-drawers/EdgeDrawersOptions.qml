pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Lithic
import "../../../set"
import "../../../drawers"
import "../../../drawers/shared.js" as Shared

// The tile's settings, in Ryoku's own pane for a widget. It holds nothing itself:
// it shows the set of drawers and changes it. Ryoku makes a tab of every heading.
Column {
    id: pane

    property string widget: ""           // set by Ryoku
    property var config: null
    property string faceId: ""
    readonly property bool openFirst: true
    property var set: DrawerSet
    readonly property var tile: pane.set.cfg.tile
    property alias browser: files.item

    width: parent ? parent.width : 0
    spacing: LithicTokens.space.s2

    function save(key, value) { pane.set.set(key, value); pane.set.commit(); }

    component Heading: Label {
        readonly property bool ryoSection: true
        property string label: ""
        readonly property string gloss: ""
        text: label
        typeRole: "detail"
    }
    component Told: Label { width: pane.width; wrapMode: Text.Wrap; typeRole: "detail"; visible: text !== "" }
    component Switch: Item {
        id: sw
        property string label: ""
        property bool on: false
        property string name: ""
        signal flipped(bool on)
        width: pane.width
        height: Math.max(flip.height, said.height)
        Label { id: said; anchors { left: parent.left; right: flip.left; rightMargin: LithicTokens.space.s2; verticalCenter: parent.verticalCenter } text: sw.label; wrapMode: Text.Wrap }
        Toggle {
            id: flip
            objectName: sw.name
            anchors { right: parent.right; verticalCenter: parent.verticalCenter }
            Accessible.name: sw.label
            // a click sets `checked` itself, which would end a plain binding
            Binding on checked { value: sw.on; restoreMode: Binding.RestoreNone }
            onToggled: sw.flipped(flip.checked)
        }
    }
    component Amount: Item {
        id: am
        required property var row
        readonly property real value: pane.set.cfg.shared[am.row.key]
        width: pane.width
        height: named.height + slide.height
        Label { id: named; text: am.row.label }
        Label { anchors.right: parent.right; typeRole: "detail"; text: am.value + am.row.suffix }
        Slider {
            id: slide
            objectName: "set-" + am.row.key
            y: named.height
            width: parent.width
            accessibleName: am.row.label
            from: am.row.from; to: am.row.to; stepSize: am.row.step
            Binding on value { value: am.value; restoreMode: Binding.RestoreNone }
            // shown while it is dragged, saved when it is let go
            onMoved: { pane.set.set(am.row.key, slide.value); if (!slide.pressed) pane.save(am.row.key, slide.value); }
            onPressedChanged: if (!slide.pressed) pane.save(am.row.key, slide.value)
        }
    }
    component Options: Column {
        id: op
        required property var row
        objectName: "set-" + op.row.key
        width: pane.width
        spacing: LithicTokens.space.s1
        Label { text: op.row.label }
        Flow {
            width: parent.width
            spacing: LithicTokens.space.s1
            Repeater {
                model: op.row.options || []
                delegate: Plaque {
                    required property var modelData
                    objectName: "set-" + op.row.key + "-" + modelData[0]
                    small: true
                    kind: pane.set.cfg.shared[op.row.key] === modelData[0] ? "gold" : "tonal"
                    text: modelData[1]
                    onClicked: pane.save(op.row.key, modelData[0])
                }
            }
        }
    }
    component Shareds: Column {
        id: rows
        required property string group
        readonly property var list: Shared.rows(pane.set.cfg.shared).filter(r => r.group === rows.group)
        width: pane.width
        spacing: LithicTokens.space.s2
        Repeater {
            model: rows.list.length      // by number, so that a change does not rebuild a slider being dragged
            delegate: Loader {
                id: slot
                required property int index
                readonly property var row: rows.list[slot.index]
                visible: !slot.row.hidden
                sourceComponent: slot.row.type === "toggle" ? toggle : slot.row.type === "choice" ? choice : step
                Component { id: toggle; Switch { name: "set-" + slot.row.key; label: slot.row.label; on: pane.set.cfg.shared[slot.row.key]; onFlipped: on => pane.save(slot.row.key, on) } }
                Component { id: choice; Options { row: slot.row } }
                Component { id: step; Amount { row: slot.row } }
            }
        }
        Plaque {
            readonly property var keys: rows.list.map(r => r.key)
            objectName: "reset-" + rows.group
            kind: "tonal"
            small: true
            text: "Reset"
            enabled: keys.some(k => pane.set.cfg.shared[k] !== pane.set.defaults.shared[k])
            onClicked: { pane.set.resetShared(keys); pane.set.commit(); }
        }
    }

    // above the first heading Ryoku shows nothing, so this is under it
    Heading { label: "Drawers" }
    Told { objectName: "problem"; text: pane.set.problem }
    CutRect {
        objectName: "waiting"
        visible: pane.set.pluginOn
        width: pane.width
        height: wait.height + 2 * LithicTokens.space.s4
        part: "card"
        fill: Lithic.paint("card")
        Column {
            id: wait
            anchors { left: parent.left; right: parent.right; top: parent.top; margins: LithicTokens.space.s4 }
            spacing: LithicTokens.space.s2
            Label { width: parent.width; wrapMode: Text.Wrap; text: "These drawers are waiting" }
            Label { width: parent.width; wrapMode: Text.Wrap; typeRole: "detail"; text: "The old Edge drawers plugin is on, and what you see on the edges is its. Nothing you change here shows until you switch over. Its tasks and notes stay in the plugin." }
            Plaque { objectName: "switch-over"; small: true; text: "Turn the plugin off and use these"; onClicked: pane.set.replacePlugin() }
        }
    }
    Repeater {
        model: pane.set.drawers
        delegate: Column {
            id: row
            required property var modelData
            Switch {
                name: "on-" + row.modelData.drawerId
                label: row.modelData.title
                on: row.modelData.isOn
                onFlipped: on => pane.set.turn(row.modelData.drawerId, on)
            }
            Told { objectName: "failed-" + row.modelData.drawerId; text: row.modelData.failed && row.modelData.isOn ? "This drawer could not be loaded." : "" }
        }
    }
    Plaque {
        objectName: "arrange"
        text: "Arrange drawers"
        small: true
        enabled: pane.set.drawing
        onClicked: pane.set.arrange()
    }
    Told { objectName: "about-style"; text: "How they look is Ryoku's own setting: Style, under Look. Ryoku follows your desktop's style, and Original is the drawers' own." }

    Heading { label: "Strips" }
    Shareds { group: "Strips" }
    Heading { label: "Opening" }
    Shareds { group: "Opening" }

    Heading { label: "Tile" }
    Switch { name: "tile-shown"; label: "Show on the desktop"; on: pane.tile.shown; onFlipped: on => pane.save("tile/shown", on) }
    Column {
        visible: pane.tile.shown
        width: pane.width
        spacing: LithicTokens.space.s2
        Row {
            spacing: LithicTokens.space.s2
            Plaque { objectName: "tile-pick"; small: true; text: pane.tile.image === "" ? "Choose an image" : "Change the image"; onClicked: files.active = true }
            Plaque { objectName: "tile-clear"; small: true; visible: pane.tile.image !== ""; text: "Remove it"; onClicked: pane.save("tile/image", "") }
        }
        Told { text: pane.tile.image === "" ? "Without one it shows an icon." : pane.tile.image; elide: Text.ElideMiddle; wrapMode: Text.WrapAnywhere }
        Label { text: "A click opens" }
        // not a Picker: its list would hang out of the pane, where the editor takes no clicks
        Flow {
            id: click
            objectName: "tile-click"
            readonly property var opens: pane.set.drawer(pane.tile.click)
            width: pane.width
            spacing: LithicTokens.space.s1
            Repeater {
                model: [["settings", "These settings"], ["arrange", "Arrange view"]]
                    .concat(pane.set.drawers.map(d => [d.drawerId, d.title]), [["command", "A command"], ["none", "Nothing"]])
                delegate: Plaque {
                    required property var modelData
                    objectName: "click-" + modelData[0]
                    small: true
                    kind: pane.tile.click === modelData[0] ? "gold" : "tonal"
                    text: modelData[1]
                    onClicked: pane.save("tile/click", modelData[0])
                }
            }
        }
        Told { text: click.opens && !click.opens.isOn ? click.opens.title + " is turned off, so a click does nothing until you turn it on." : "" }
        TextField {
            id: command
            objectName: "tile-command"
            visible: pane.tile.click === "command"
            width: pane.width
            mono: true
            placeholderText: "Such as: kitty btop"
            Binding on text { value: pane.tile.command; restoreMode: Binding.RestoreNone }
            onEditingFinished: if (command.text !== pane.tile.command) pane.save("tile/command", command.text.trim())
        }
        Told { objectName: "about-shape"; text: "Its shape is Ryoku's own setting: Preset, under Look. In Ryoku's style, Card follows the corner radius there." }
    }
    LazyLoader {
        id: files
        active: false
        ImageBrowser {
            objectName: "tile-files"
            screen: Quickshell.screens.find(s => s.name === pane.set.focusedScreenName()) || null
            onPicked: path => { pane.save("tile/image", path); files.active = false; }
            onCanceled: files.active = false
        }
    }
}
