import QtQuick
import inir.services
import inir.modules.iris.prism.core
import inir.modules.iris.prism.model

// One of a few (B · Carpeta): the names on a dark track, the chosen one on a white thumb that glides there. Past four
// choices or past its room it folds to a value pill, the chosen name and the up and down marks; `open` then asks the
// row to lay the choices out under it, in place.
Item {
    id: root
    property var choices: []
    property var current
    property real room: PrismTheme.dp(360)
    property bool open: false
    // How many choices stand side by side before they fold to a pill.
    property int most: 4
    signal picked(var value)
    signal toggleOpen()

    readonly property var names: root.choices.map(choice => Translation.tr(choice.label))
    readonly property real slotPad: PrismTheme.dp(13)
    readonly property real wanted: {
        let sum = 0
        const _ = metrics.font
        for (const name of root.names) sum += metrics.advanceWidth(name) + root.slotPad * 2
        return sum + PrismTheme.dp(6)
    }
    readonly property bool folded: root.choices.length > root.most || root.wanted > root.room
    readonly property int chosen: root.choices.findIndex(choice => PrismModel.same(choice.value, root.current))

    function step(from: int, by: int): void {
        const to = from + by
        if (to < 0 || to >= root.choices.length) return
        root.picked(root.choices[to].value)
        names.itemAt(to)?.forceActiveFocus(Qt.TabFocusReason)
    }

    implicitHeight: PrismTheme.dp(30)
    readonly property string chosenName: root.chosen >= 0 ? root.names[root.chosen] : String(root.current ?? "")
    implicitWidth: root.folded ? Math.min(root.room, metrics.advanceWidth(root.chosenName) + PrismTheme.dp(46)) : root.wanted

    FontMetrics { id: metrics; font.family: PrismTheme.fontMain; font.pixelSize: PrismTheme.small; font.weight: Font.DemiBold }

    Rectangle {
        visible: !root.folded
        anchors.fill: parent
        radius: height / 2
        color: PrismTheme.track
    }
    Rectangle {
        visible: root.folded
        anchors.fill: parent
        radius: height / 2
        color: foldArea.containsMouse || root.open ? PrismTheme.keyHover(PrismTheme.keyQuiet) : PrismTheme.keyQuiet
        Behavior on color { ColorAnimation { duration: PrismTheme.ms(120); easing.type: Easing.OutCubic } }
    }

    // Unfolded: the segments, a white thumb sliding under the chosen one.
    Item {
        id: segments
        visible: !root.folded
        anchors.fill: parent
        anchors.margins: PrismTheme.dp(3)
        readonly property var widths: root.names.map(name => metrics.font && metrics.advanceWidth(name) + root.slotPad * 2)
        readonly property var starts: { let at = 0; return widths.map(w => { const s = at; at += w; return s }) }
        readonly property real scaleX: widths.length > 0 ? width / widths.reduce((a, b) => a + b, 0) : 1
        Rectangle {
            id: thumb
            visible: root.chosen >= 0
            x: (segments.starts[root.chosen] ?? 0) * segments.scaleX
            width: (segments.widths[root.chosen] ?? 0) * segments.scaleX
            height: parent.height
            radius: height / 2
            color: PrismTheme.solid
            Behavior on x { NumberAnimation { duration: PrismTheme.ms(240); easing.type: Easing.OutCubic } }
            Behavior on width { NumberAnimation { duration: PrismTheme.ms(240); easing.type: Easing.OutCubic } }
        }
        Repeater {
            id: names
            model: root.folded ? [] : root.names
            delegate: Item {
                required property int index
                required property string modelData
                x: segments.starts[index] * segments.scaleX
                width: segments.widths[index] * segments.scaleX
                height: segments.height
                activeFocusOnTab: activeFocus || index === root.chosen || (root.chosen < 0 && index === 0)
                Accessible.role: Accessible.RadioButton
                Accessible.name: root.Accessible.name.length > 0 ? root.Accessible.name + ", " + modelData : modelData
                Accessible.checkable: true
                Accessible.checked: index === root.chosen
                Accessible.onPressAction: if (root.enabled) root.picked(root.choices[index].value)
                Keys.onSpacePressed: root.picked(root.choices[index].value)
                Keys.onReturnPressed: root.picked(root.choices[index].value)
                Keys.onLeftPressed: root.step(index, -1)
                Keys.onRightPressed: root.step(index, 1)
                Rectangle {
                    visible: parent.activeFocus
                    anchors.fill: parent
                    radius: height / 2
                    color: "transparent"
                    border.width: PrismTheme.dp(2)
                    border.color: PrismTheme.accent
                }
                PrismText {
                    anchors.centerIn: parent
                    text: parent.modelData
                    font.pixelSize: PrismTheme.small
                    font.weight: Font.DemiBold
                    color: parent.index === root.chosen ? PrismTheme.inkSolid : segArea.containsMouse ? PrismTheme.ink : PrismTheme.ink2
                }
                MouseArea {
                    id: segArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.picked(root.choices[parent.index].value)
                }
            }
        }
    }

    // Folded: the chosen name and the up and down marks.
    Row {
        id: foldRow
        visible: root.folded
        anchors.centerIn: parent
        width: Math.max(0, root.width - PrismTheme.dp(24))
        spacing: PrismTheme.dp(6)
        PrismText {
            id: foldName
            width: Math.max(0, foldRow.width - foldGlyph.width - foldRow.spacing)
            anchors.verticalCenter: parent.verticalCenter
            text: root.chosenName
            elide: Text.ElideRight
            font.pixelSize: PrismTheme.small
            font.weight: Font.DemiBold
        }
        PrismGlyph {
            id: foldGlyph
            anchors.verticalCenter: parent.verticalCenter
            text: root.open ? "unfold_less" : "unfold_more"
            iconSize: PrismTheme.dp(16)
            color: PrismTheme.ink2
        }
    }
    MouseArea {
        id: foldArea
        visible: root.folded
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        activeFocusOnTab: activeFocus || root.folded && root.visible
        Accessible.role: Accessible.ComboBox
        Accessible.name: root.Accessible.name.length > 0 ? root.Accessible.name : foldName.text
        Accessible.description: foldName.text
        Accessible.onPressAction: if (root.enabled) root.toggleOpen()
        Keys.onSpacePressed: root.toggleOpen()
        Keys.onReturnPressed: root.toggleOpen()
        onClicked: root.toggleOpen()
        Rectangle {
            visible: foldArea.activeFocus
            anchors.fill: parent
            radius: height / 2
            color: "transparent"
            border.width: PrismTheme.dp(2)
            border.color: PrismTheme.accent
        }
    }
}
