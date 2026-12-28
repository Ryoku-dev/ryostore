pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.modules.common.widgets
import inir.modules.iris.style
import inir.modules.iris.components

// Edit Mode's tools as a song's timeline: one thin line, and under it each tool's name with how it stands now. The part
// of the line over the open one is the part that plays; it runs along to the next. Short of room the tools give up how
// they stand, then their names for their glyphs.
Item {
    id: root

    // [{ value, label, glyph }], and by value how each stands now.
    property var pages: []
    property var notes: ({})
    property string page: ""
    property real room: 0
    property bool animate: true
    signal toggled(string page)
    readonly property real d: IrisStyle.density
    readonly property string form: root.room >= full.implicitWidth ? "full" : root.room >= names.implicitWidth ? "names" : "glyphs"
    // What a tool keeps clear at each side.
    readonly property real pad: Math.round((root.form === "full" ? 13 : root.form === "names" ? 11 : 9) * root.d)
    implicitWidth: shown.implicitWidth
    width: implicitWidth

    component Tool: MouseArea {
        id: tool
        required property var modelData
        required property int index
        property string form: "full"
        readonly property string standing: root.notes[tool.modelData.value] ?? ""
        readonly property bool open: root.page === tool.modelData.value
        readonly property real pad: Math.round((tool.form === "full" ? 13 : tool.form === "names" ? 11 : 9) * root.d)
        // The state's words never make a tool wider than this.
        readonly property real most: Math.round(104 * root.d)
        implicitWidth: 2 * tool.pad + Math.round(tool.form === "glyphs" ? 24 * root.d
            : Math.max(44 * root.d, Math.ceil(name.implicitWidth) + 1, tool.form === "full" ? Math.min(tool.most, Math.ceil(note.implicitWidth) + 1) : 0))
        width: implicitWidth
        height: root.height
        hoverEnabled: true
        activeFocusOnTab: visible && enabled
        cursorShape: Qt.PointingHandCursor
        onClicked: root.toggled(tool.modelData.value)
        Keys.onReturnPressed: root.toggled(tool.modelData.value)
        Keys.onSpacePressed: root.toggled(tool.modelData.value)
        Accessible.role: Accessible.Button
        Accessible.name: tool.modelData.label + (tool.standing.length > 0 ? ", " + tool.standing : "")
        Accessible.checkable: true
        Accessible.checked: tool.open
        Accessible.onPressAction: root.toggled(tool.modelData.value)
        Rectangle {
            anchors.fill: parent
            anchors.topMargin: Math.round(12 * root.d)
            anchors.leftMargin: Math.round(4 * root.d)
            anchors.rightMargin: Math.round(4 * root.d)
            visible: tool.activeFocus
            radius: IrisStyle.radiusChip
            color: "transparent"
            border.width: 2
            border.color: IrisTone.ink
        }
        Column {
            x: tool.pad
            y: Math.round((tool.form === "full" ? 14 : 19) * root.d)
            width: parent.width - 2 * tool.pad
            spacing: Math.round(2 * root.d)
            IrisText {
                id: name
                visible: tool.form !== "glyphs"
                text: tool.modelData.label
                color: tool.open || tool.containsMouse || root.page.length === 0 ? IrisTone.ink : IrisTone.ink2
                Behavior on color { enabled: !Recolour.moving; ColorAnimation { duration: IrisStyle.duration(140); easing.type: IrisStyle.feedbackEasing } }
                font.pixelSize: IrisStyle.typeBody
                font.weight: IrisStyle.weight(Font.Bold)
            }
            IrisText {
                id: note
                visible: tool.form === "full"
                width: parent.width
                text: tool.standing
                elide: Text.ElideRight
                color: IrisTone.ink2
                font.pixelSize: IrisStyle.typeFootnote
            }
            MaterialSymbol {
                visible: tool.form === "glyphs"
                text: tool.modelData.glyph
                fill: tool.open ? 1 : 0
                iconSize: Math.round(21 * root.d)
                color: IrisTone.ink
            }
        }
        Loader {
            anchors.fill: parent
            active: tool.form === "glyphs"
            sourceComponent: StyledToolTip { text: tool.modelData.label; position: "top"; extraVisibleCondition: tool.containsMouse }
        }
    }

    // What each form needs, whether or not it is the one shown.
    Row { id: full; visible: false; Repeater { model: root.pages; delegate: Tool { enabled: false } } }
    Row { id: names; visible: false; Repeater { model: root.pages; delegate: Tool { form: "names"; enabled: false } } }
    Row {
        id: shown
        height: parent.height
        Repeater { id: tools; model: root.pages; delegate: Tool { form: root.form } }
    }

    // ── The line ──
    readonly property int at: root.pages.findIndex(entry => entry.value === root.page)
    // Read through the row's width: the tools' places are only right once it is laid out.
    readonly property Item open: shown.implicitWidth > 0 && root.at >= 0 ? tools.itemAt(root.at) : null
    // Where it was stays under it while it goes out.
    property real openX: 0
    property real openWidth: 0
    readonly property rect openAt: root.open ? Qt.rect(root.open.x + root.open.pad, 0, root.open.width - 2 * root.open.pad, 0) : Qt.rect(0, 0, 0, 0)
    onOpenAtChanged: if (root.openAt.width > 0) { root.openX = root.openAt.x; root.openWidth = root.openAt.width }
    IrisSpring { id: headX; surface: "panels"; intent: "move"; epsilon: 0.2; animate: root.animate && played.opacity > 0.05; to: root.openX }
    IrisSpring { id: headWidth; surface: "panels"; intent: "move"; epsilon: 0.2; animate: root.animate && played.opacity > 0.05; to: root.openWidth }
    Rectangle {
        id: rail
        x: root.pad
        y: Math.round(4 * root.d)
        width: parent.width - 2 * root.pad
        height: Math.round(2 * root.d)
        radius: height / 2
        color: IrisTone.line
        Rectangle {
            id: played
            x: Math.round(headX.value) - rail.x
            anchors.verticalCenter: parent.verticalCenter
            width: Math.max(height, Math.round(headWidth.value))
            height: Math.round(4 * root.d)
            radius: height / 2
            color: IrisTone.ink
            opacity: root.open ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: IrisStyle.duration(180); easing.type: IrisStyle.feedbackEasing } }
        }
    }
}
