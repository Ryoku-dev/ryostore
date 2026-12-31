import QtQuick

// A line to write on, with a hand-drawn rule under it.
Item {
    id: root
    property alias text: input.text
    property alias input: input
    property string hint: ""
    property string icon: "search"
    property real size: 15
    implicitWidth: Look.px(280); implicitHeight: Look.px(36)
    Icon { id: glyph; visible: root.icon !== ""; name: root.icon; size: 18; color: Look.ash; anchors.verticalCenter: parent.verticalCenter }
    TextInput {
        id: input
        anchors { fill: parent; leftMargin: root.icon ? Look.px(28) : 0 }
        verticalAlignment: TextInput.AlignVCenter; clip: true
        color: Look.paper; selectionColor: Look.paper; selectedTextColor: Look.ground
        font.family: Look.f1.name; font.variableAxes: ({ "wdth": 100, "wght": 560 }); font.pixelSize: Look.px(root.size)
        activeFocusOnTab: true
        Accessible.role: Accessible.EditableText; Accessible.name: root.hint
        cursorDelegate: Rectangle { width: Look.px(2); color: Look.paper; visible: input.cursorVisible }
        Say { visible: input.text === ""; anchors.verticalCenter: parent.verticalCenter; size: root.size; color: Look.dim; text: root.hint }
    }
    Scrawl { kind: "line"; thick: Look.px(1.8); width: parent.width; height: Look.px(8); anchors.bottom: parent.bottom; anchors.bottomMargin: -Look.px(3); hot: input.activeFocus && input.text !== ""; seed: 8 }
}
