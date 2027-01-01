pragma ComponentBehavior: Bound

import QtQuick
import inir.services

Rectangle {
    id: root

    property var options: []
    property var current
    property string accessibleName: ""
    signal picked(var value)

    readonly property int at: root.options.findIndex(option => option.value === root.current)
    readonly property int inset: Lattice.space1
    // The same place for each, unless a word does not fit in its own: then each takes what it needs.
    readonly property var slots: {
        const room = Math.max(0, root.width - root.inset * 2)
        const needs = []
        for (let i = 0; i < words.count; i++) needs.push((words.itemAt(i)?.implicitWidth ?? 0) + (root.glyphs ? Lattice.iconSize + Lattice.space3 : 0) + Lattice.space4)
        const all = needs.reduce((sum, need) => sum + need, 0)
        return needs.map(need => needs.some(each => each > room / needs.length) ? room * need / all : room / needs.length)
    }
    readonly property bool glyphs: root.options.some(option => String(option?.glyph ?? "").length > 0)
    property int focusIndex: Math.max(0, root.at)

    implicitWidth: Math.max(Lattice.s(64), measure.implicitWidth + (root.glyphs ? Lattice.iconSize + Lattice.space3 : 0) + Lattice.space5 * 2) * Math.max(1, root.options.length) + root.inset * 2
    implicitHeight: Lattice.controlHeight
    radius: Lattice.radiusControl
    color: Lattice.layerQuiet
    border.width: 1
    border.color: Lattice.stroke
    opacity: root.enabled ? 1 : 0.5
    activeFocusOnTab: root.enabled
    Accessible.role: Accessible.PageTabList
    Accessible.name: root.accessibleName

    function step(by: int): void {
        if (!root.options.length) return
        const next = Lattice.clamp(Math.max(0, root.at) + by, 0, root.options.length - 1)
        if (next !== root.at) root.picked(root.options[next].value)
    }
    Keys.onLeftPressed: root.step(-1)
    Keys.onRightPressed: root.step(1)
    Keys.onPressed: event => {
        if (event.key === Qt.Key_Home) root.step(-root.options.length)
        else if (event.key === Qt.Key_End) root.step(root.options.length)
        else return
        event.accepted = true
    }

    Column {
        id: measure
        visible: false
        Repeater {
            id: words
            model: root.options
            LText {
                required property var modelData
                text: Translation.tr(String(modelData?.label ?? ""))
                strong: true
            }
        }
    }

    Rectangle {
        visible: root.at >= 0
        x: root.inset + root.slots.slice(0, Math.max(0, root.at)).reduce((sum, slot) => sum + slot, 0)
        y: root.inset
        width: root.slots[root.at] ?? 0
        height: root.height - root.inset * 2
        radius: Math.max(0, root.radius - root.inset)
        color: Lattice.dark ? Lattice.fillHover : Qt.rgba(1, 1, 1, 0.96)
        border.width: 1
        border.color: Lattice.strokeControl
        Behavior on x { NumberAnimation { duration: Lattice.calm; easing.type: Easing.BezierSpline; easing.bezierCurve: Lattice.glide } }

        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: Lattice.space1
            width: Lattice.s(16)
            height: Lattice.s(3)
            radius: height / 2
            color: Lattice.accent
        }
    }

    Row {
        x: root.inset
        y: root.inset
        Repeater {
            model: root.options
            Item {
                id: segment
                required property var modelData
                required property int index
                readonly property bool chosen: root.at === segment.index
                readonly property string glyph: String(segment.modelData?.glyph ?? "")
                width: root.slots[segment.index] ?? 0
                height: root.height - root.inset * 2
                Accessible.role: Accessible.PageTab
                Accessible.name: word.text
                Accessible.selected: segment.chosen

                Rectangle {
                    anchors.fill: parent
                    radius: Math.max(0, root.radius - root.inset)
                    color: !segment.chosen && hand.hovered ? Lattice.subtleHover : "transparent"
                }
                Row {
                    anchors.centerIn: parent
                    anchors.verticalCenterOffset: -Lattice.space1 / 2
                    spacing: Lattice.space3
                    LGlyph {
                        anchors.verticalCenter: parent.verticalCenter
                        visible: segment.glyph.length > 0
                        text: segment.glyph
                        filled: segment.chosen
                        color: word.color
                    }
                    LText {
                        id: word
                        anchors.verticalCenter: parent.verticalCenter
                        width: Math.min(implicitWidth, Math.max(0, segment.width - Lattice.space4 - (segment.glyph.length > 0 ? Lattice.iconSize + Lattice.space3 : 0)))
                        text: Translation.tr(String(segment.modelData?.label ?? ""))
                        strong: segment.chosen
                        color: segment.chosen ? Lattice.text : hand.held ? Lattice.textTertiary : Lattice.textSecondary
                    }
                }
                LPointer {
                    id: hand
                    anchors.fill: parent
                    enabled: root.enabled
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.picked(segment.modelData.value)
                }
            }
        }
    }

    LFocusRing { round: root.radius }
}
