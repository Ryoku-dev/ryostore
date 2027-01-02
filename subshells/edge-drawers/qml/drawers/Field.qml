import QtQuick
import QtQuick.Controls
import "kit"
import "look.js" as Look

// A line to type in. `key` comes before the field acts on a key, and keeps it
// when the event is accepted.
Item {
    id: field

    required property var cfg
    property string icon: ""
    property alias text: input.text
    property alias placeholder: input.placeholderText
    property alias maximumLength: input.maximumLength
    readonly property alias active: input.activeFocus
    signal accepted()
    signal edited()                 // by typing, not by setting `text`
    signal key(var event)
    function take() { input.forceActiveFocus(); }
    function selectAll() { input.selectAll(); }

    readonly property real fs: field.cfg.fontSize
    height: field.fs * 2.7
    Plate { anchors.fill: parent; style: field.cfg.stripStyle; part: "field"; chosen: input.activeFocus }
    Text {
        id: symbol
        anchors.left: parent.left
        anchors.leftMargin: 10
        anchors.verticalCenter: parent.verticalCenter
        visible: field.icon !== ""
        text: field.icon
        color: Theme.accent
        font.family: Theme.icons
        font.pixelSize: field.fs + 5
    }
    TextField {
        id: input
        anchors.left: symbol.visible ? symbol.right : parent.left
        anchors.leftMargin: symbol.visible ? 6 : 10
        anchors.right: parent.right
        anchors.rightMargin: 10
        anchors.verticalCenter: parent.verticalCenter
        background: null
        padding: 0
        placeholderTextColor: Theme.faint
        color: Theme.bright
        selectionColor: Theme.accent
        font.family: Look.font(field.cfg.stripStyle, Theme.font)
        font.pixelSize: field.fs
        onAccepted: field.accepted()
        onTextEdited: field.edited()
        Keys.onPressed: event => field.key(event)
    }
}
