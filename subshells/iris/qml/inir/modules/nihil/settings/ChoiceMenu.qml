pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.modules.nihil.style

// Long choices are searched and virtualised, including time zones and icon themes.
FocusScope {
    id: root

    property var row: null
    property point at: Qt.point(0, 0)
    property string query: ""
    readonly property bool shown: root.row !== null
    readonly property var current: root.row?.value
    readonly property var choices: root.row?.choices ?? []
    readonly property bool searchable: root.choices.length > 12
    readonly property var found: {
        const words = root.query.toLowerCase().trim().split(/\s+/).filter(word => word.length)
        return root.choices.filter(choice => words.every(word => (String(choice.label) + " " + String(choice.value)).toLowerCase().includes(word)))
    }

    signal picked(var value)
    function show(row: var, anchor: Item): void {
        root.query = ""
        search.clear()
        root.row = row
        root.at = anchor.mapToItem(root, anchor.width, anchor.height + NihilStyle.s(4))
        openLater.restart()
    }
    function close(): void {
        root.row = null
        root.query = ""
    }
    function step(by: int): void {
        if (root.found.length === 0) return
        list.currentIndex = Math.max(0, Math.min(root.found.length - 1, list.currentIndex + by))
        list.positionViewAtIndex(list.currentIndex, ListView.Contain)
    }
    function choose(index: int): void {
        if (index < 0 || index >= root.found.length) return
        root.picked(root.found[index].value)
        root.close()
    }
    Timer {
        id: openLater
        interval: 0
        onTriggered: {
            if (!root.shown) return
            list.currentIndex = Math.max(0, root.found.findIndex(choice => String(choice.value) === String(root.current)))
            list.positionViewAtIndex(list.currentIndex, ListView.Contain)
            if (root.searchable) search.take()
            else list.forceActiveFocus()
        }
    }
    onQueryChanged: if (root.shown) list.currentIndex = 0

    visible: root.shown
    Keys.onEscapePressed: root.close()
    MouseArea { anchors.fill: parent; onClicked: root.close() }

    NGlass {
        id: sheet
        readonly property real pad: NihilStyle.s(8)
        width: Math.min(root.width - 2 * pad, NihilStyle.s(root.searchable ? 320 : 260))
        height: Math.min(root.height - 2 * pad, Math.max(NihilStyle.s(52),
            root.found.length * NihilStyle.s(38) + 2 * pad + (root.searchable ? NihilStyle.s(48) : 0)))
        x: NihilStyle.clamp(root.at.x - width, pad, root.width - width - pad)
        y: NihilStyle.clamp(root.at.y, pad, root.height - height - pad)
        radius: NihilStyle.radiusCard
        tint: NihilStyle.menuBackground
        MouseArea { anchors.fill: parent }

        NField {
            id: search
            x: sheet.pad
            y: sheet.pad
            width: parent.width - 2 * sheet.pad
            visible: root.searchable
            glyph: "search"
            clearable: true
            placeholder: Translation.tr("Search")
            value: root.query
            onEdited: text => root.query = text
            onStepped: by => root.step(by)
            onEntered: root.choose(list.currentIndex)
            Keys.onEscapePressed: root.close()
        }
        ListView {
            id: list
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            anchors.margins: sheet.pad
            anchors.topMargin: sheet.pad + (root.searchable ? NihilStyle.s(48) : 0)
            model: root.found
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            keyNavigationEnabled: false
            Keys.onUpPressed: root.step(-1)
            Keys.onDownPressed: root.step(1)
            Keys.onReturnPressed: root.choose(currentIndex)
            Keys.onSpacePressed: root.choose(currentIndex)
            delegate: MouseArea {
                id: row
                required property var modelData
                required property int index
                readonly property bool chosen: String(row.modelData.value) === String(root.current)
                width: list.width
                height: NihilStyle.s(38)
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                Accessible.role: Accessible.RadioButton
                Accessible.name: row.modelData.label
                Accessible.checked: row.chosen
                onClicked: root.choose(row.index)
                Rectangle {
                    anchors.fill: parent
                    radius: NihilStyle.radiusSmall
                    color: row.chosen ? NihilStyle.fillPressed
                        : row.containsMouse || list.currentIndex === row.index ? NihilStyle.fillHover : "transparent"
                }
                NText {
                    x: NihilStyle.s(12)
                    width: parent.width - NihilStyle.s(44)
                    anchors.verticalCenter: parent.verticalCenter
                    text: row.modelData.label
                    elide: Text.ElideRight
                    font.weight: row.chosen ? Font.DemiBold : Font.Normal
                    color: NihilStyle.text
                }
                NIcon {
                    anchors.right: parent.right
                    anchors.rightMargin: NihilStyle.s(10)
                    anchors.verticalCenter: parent.verticalCenter
                    visible: row.chosen
                    text: "check"
                    size: NihilStyle.s(16)
                    color: NihilStyle.accent
                }
            }
        }
        NLabel {
            anchors.centerIn: list
            visible: root.found.length === 0
            text: Translation.tr("No options available")
        }
    }
}
