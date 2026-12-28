pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Effects
import Quickshell
import inir.services
import inir.modules.iris.components
import inir.modules.iris.style
import inir.modules.iris.prism.core
import inir.modules.iris.prism.controls

// A long page's own index: its parts by name on one line, the one being read lit. It stands under the page's picture and
// stays at the top once the page scrolls past it, level with the page's own edge, so every part is one press away. One Tab stop: the
// arrows walk the names, Enter goes there.
Item {
    id: root
    // [{ title, groups }]: a part's name, and the groups it stands for.
    property var parts: []
    property var reading: []
    signal picked(string group)

    readonly property int here: root.parts.findIndex(part => part.groups.some(group => root.reading.includes(group)))
    property int keyed: Math.max(0, root.here)
    implicitHeight: PrismTheme.dp(34)

    function show(item: Item): void {
        if (!item) return
        const room = PrismTheme.dp(40)
        const to = item.x - room < flick.contentX ? item.x - room
            : item.x + item.width + room > flick.contentX + flick.width ? item.x + item.width + room - flick.width : flick.contentX
        const at = Math.max(0, Math.min(Math.max(0, flick.contentWidth - flick.width), to))
        if (Math.abs(at - flick.contentX) < 1) return
        slide.stop()
        slide.to = at
        slide.start()
    }
    function walk(to: int): void {
        if (to < 0 || to >= names.count) return
        root.keyed = to
        names.itemAt(to).forceActiveFocus(Qt.TabFocusReason)
    }
    onHereChanged: if (root.here >= 0) { root.keyed = root.here; root.show(names.itemAt(root.here)) }
    onPartsChanged: { slide.stop(); flick.contentX = 0 }
    NumberAnimation { id: slide; target: flick; property: "contentX"; duration: PrismTheme.ms(260); easing.type: Easing.OutCubic }

    Flickable {
        id: flick
        anchors.fill: parent
        contentWidth: Math.max(width, line.implicitWidth)
        flickableDirection: Flickable.HorizontalFlick
        boundsBehavior: Flickable.StopAtBounds
        clip: true
        layer.enabled: ends.active
        layer.effect: MultiEffect {
            maskEnabled: true
            maskSource: ends.mask
            maskThresholdMin: 0.5
            maskSpreadAtMin: 1
        }
        Row {
            id: line
            spacing: PrismTheme.dp(2)
            Repeater {
                id: names
                model: ScriptModel { objectProp: "title"; values: root.parts }
                delegate: Item {
                    id: part
                    required property var modelData
                    required property int index
                    readonly property bool here: part.index === root.here
                    width: word.implicitWidth + PrismTheme.dp(24)
                    height: root.implicitHeight
                    activeFocusOnTab: activeFocus || part.index === root.keyed
                    onActiveFocusChanged: if (part.activeFocus) { root.keyed = part.index; root.show(part) }
                    Accessible.role: Accessible.Link
                    Accessible.name: word.text
                    Accessible.selected: part.here
                    Accessible.onPressAction: part.go()
                    Keys.onReturnPressed: part.go()
                    Keys.onSpacePressed: part.go()
                    Keys.onLeftPressed: root.walk(part.index - 1)
                    Keys.onRightPressed: root.walk(part.index + 1)
                    function go(): void { root.picked(String(part.modelData.groups[0])) }
                    Rectangle {
                        anchors.fill: parent
                        anchors.topMargin: PrismTheme.dp(2)
                        anchors.bottomMargin: PrismTheme.dp(2)
                        radius: height / 2
                        color: area.pressed ? PrismTheme.fillPress : area.containsMouse ? PrismTheme.fill : "transparent"
                        border.width: part.activeFocus ? PrismTheme.dp(2) : 0
                        border.color: PrismTheme.ink
                        Behavior on color { enabled: !Recolour.moving; ColorAnimation { duration: PrismTheme.ms(160); easing.type: Easing.OutCubic } }
                    }
                    PrismText {
                        id: word
                        anchors.centerIn: parent
                        text: Translation.tr(String(part.modelData.title))
                        color: part.here ? PrismTheme.ink : area.containsMouse || part.activeFocus ? PrismTheme.ink : PrismTheme.ink2
                        font.weight: Font.DemiBold
                        Behavior on color { enabled: !Recolour.moving; ColorAnimation { duration: PrismTheme.ms(160); easing.type: Easing.OutCubic } }
                    }
                    MouseArea {
                        id: area
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: part.go()
                    }
                }
            }
        }
    }
    // A sideways wheel walks along the names; an upright one is the page's, under them.
    WheelHandler {
        enabled: flick.contentWidth > flick.width
        orientation: Qt.Horizontal
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        onWheel: event => {
            slide.stop()
            flick.contentX = Math.max(0, Math.min(flick.contentWidth - flick.width, flick.contentX - event.angleDelta.x))
        }
    }
    IrisScrollEdge {
        id: ends
        flick: flick
        anchors.fill: flick
        horizontal: true
        blurs: false
        reach: PrismTheme.dp(36)
    }
}
