pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import QtQuick.Controls
import QtQuick.Layouts
import inir.services
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.waffle.looks
import "../../../services/ryoku/HiddenSettings.js" as Hidden

// A group of settings. Open: a BodyStrong section header, then one sheet whose rows are told apart by fading hairlines.
// Collapsible: a SettingsExpander, one 68 px header card whose rows sit inside it, indented past its icon.
// Content that isn't a row (a preview, a button strip, a note) sits in the same sheet with the sheet's padding.
// An expander may carry a toggle in its header (`toggle`, as Windows' SettingsExpander with a ToggleSwitch): the
// header turns the thing on, the rows inside tune it and rest disabled while it is off.
Item {
    id: root

    property string title: ""
    property string icon: ""
    property string description: ""
    property bool expanded: true
    property bool collapsible: false
    // the section header above an expander (an open group's header is its title)
    property string section: ""
    property bool toggle: false
    property bool checked: false
    signal toggled(bool checked)
    default property alias content: contentColumn.data

    // Ryoku: its rows that are gone leave one link per Ryoku page; with nothing left at all the card goes too.
    // `setting` names the option a hand-built card stands for.
    property var setting: ""
    readonly property var ryokuForced: Hidden.pageOf(root.setting)
    readonly property var ryokuHeld: Hidden.scan(contentColumn)
    readonly property var ryokuPages: root.ryokuForced !== null ? (root.ryokuForced ? [root.ryokuForced] : []) : root.ryokuHeld.pages
    readonly property bool ryokuEmpty: root.ryokuForced !== null || root.ryokuHeld.hidden > 0 && root.ryokuHeld.kept === 0
    Binding { target: root; property: "visible"; value: false; when: root.ryokuEmpty && root.ryokuPages.length === 0 }

    readonly property bool expander: root.collapsible
    readonly property Item header: expanderHeader

    // a search that opened this expander lands on its row after the body has grown
    function landAfterOpen(row: Item): void {
        landTimer.row = row
        landTimer.restart()
    }
    Timer {
        id: landTimer
        property Item row: null
        interval: (Looks.transition.enabled ? Looks.transition.duration.medium : 0) + 60
        onTriggered: if (row) row.land()
    }
    // kept for pages that read them
    readonly property int cardRadius: Looks.settings.radiusSmall
    readonly property int cardPadding: Looks.settings.cardPadding

    Layout.fillWidth: true
    implicitHeight: mainColumn.implicitHeight

    // the loose content that needs a hairline above it; rows draw their own
    property var _blocks: []
    property bool _sheet: false
    function relayout(): void {
        const blocks = []
        const kids = contentColumn.children
        let first = null
        let sheet = root.expander
        for (let i = 0; i < kids.length && !first; ++i)
            if (kids[i].visible)
                first = kids[i]
        for (let i = 0; i < kids.length; ++i) {
            const c = kids[i]
            if (c.settingsCardRole === "row") {
                sheet = sheet || c.visible
                c.cardStyle = "item"
                c.hairline = root.expander || c !== first
                c.itemIndent = root.expander ? Looks.dp(58) : Looks.settings.cardPadding
                c.endInset = root.expander ? Looks.dp(44) : Looks.settings.cardPadding
                if (root.toggle)
                    c.enabled = Qt.binding(() => root.checked)
                continue
            }
            if (!c.visible || c.height <= 0 || c.Layout === undefined)
                continue
            // a note that brings its own plate (WSettingsInfoBar)
            if (c.radius !== undefined && c.color !== undefined && c.color.a > 0.02) {
                c.Layout.margins = kids.length > 1 ? Lattice.space3 : 0
                continue
            }
            // a plain line of text is a caption on the plate: it reads with the setting above it, so it keeps the
            // plate's side padding and closes the gap below (on top only when nothing stands above it)
            if (c.children.length === 0 && typeof c.text === "string") {
                c.Layout.leftMargin = root.expander ? Looks.dp(58) : Looks.settings.cardPadding
                c.Layout.rightMargin = root.expander ? Looks.dp(44) : Looks.settings.cardPadding
                c.Layout.topMargin = c === first ? Looks.dp(12) : 0
                c.Layout.bottomMargin = Looks.dp(12)
                continue
            }
            c.Layout.leftMargin = root.expander ? Looks.dp(58) : Looks.settings.cardPadding
            c.Layout.rightMargin = root.expander ? Looks.dp(44) : Looks.settings.cardPadding
            c.Layout.fillWidth = true
            c.Layout.topMargin = Looks.settings.cardPadding
            c.Layout.bottomMargin = Looks.settings.cardPadding
            blocks.push(c)
        }
        root._blocks = blocks
        root._sheet = sheet || blocks.length > 0
    }
    Component.onCompleted: Qt.callLater(root.relayout)
    // a group hidden while it loaded saw no visible children: it lays them out once it shows
    onVisibleChanged: if (visible) Qt.callLater(root.relayout)

    ColumnLayout {
        id: mainColumn
        anchors.left: parent.left
        anchors.right: parent.right
        spacing: 0

        // ── Open group: the section header ──
        ColumnLayout {
            visible: root.expander ? root.section !== "" : root.title !== ""
            Layout.fillWidth: true
            Layout.topMargin: Lattice.space6
            Layout.bottomMargin: Looks.dp(8)
            Layout.leftMargin: 0
            spacing: Looks.dp(2)

            WText {
                Layout.fillWidth: true
                text: root.expander ? root.section : root.title
                font.pixelSize: Lattice.body
                font.weight: Font.DemiBold
                elide: Text.ElideRight
                Accessible.role: Accessible.Heading
            }
            WText {
                visible: !root.expander && root.description !== ""
                Layout.fillWidth: true
                text: root.description
                font.pixelSize: Looks.settings.caption
                font.weight: Looks.font.weight.thin
                color: Looks.colors.subfg
                wrapMode: Text.WordWrap
            }
        }

        // ── Expander: the header card, a row of its own (search lands on it, keyboard reaches it) ──
        WSettingsRow {
            id: expanderHeader
            visible: root.expander && !root.ryokuEmpty
            enableSettingsSearch: root.expander && !root.ryokuEmpty
            Layout.fillWidth: true
            label: root.title
            icon: root.icon
            description: root.description
            clickable: true
            flatBottom: root.expanded
            endInset: Looks.dp(8)
            onClicked: root.expanded = !root.expanded
            control: Component {
                RowLayout {
                    spacing: Looks.dp(12)
                    WText {
                        visible: root.toggle
                        text: root.checked ? Translation.tr("On") : Translation.tr("Off")
                        font.pixelSize: Looks.settings.body
                        font.weight: Looks.font.weight.thin
                    }
                    WSwitch {
                        visible: root.toggle
                        checked: root.checked
                        Accessible.name: root.title
                        onClicked: root.toggled(!root.checked)
                    }
                    // the chevron sits in a 32 px button like the expander's toggle
                    Item {
                        Layout.leftMargin: Looks.dp(-8)
                        implicitWidth: Looks.dp(32)
                        implicitHeight: Looks.dp(32)
                        FluentIcon {
                            anchors.centerIn: parent
                            icon: "chevron-down"
                            implicitSize: Looks.dp(13)
                            color: Looks.colors.fg
                            rotation: root.expanded ? 180 : 0
                            Behavior on rotation {
                                animation: NumberAnimation { duration: Looks.transition.enabled ? Looks.transition.duration.medium : 0; easing.type: Easing.BezierSpline; easing.bezierCurve: Looks.transition.easing.bezierCurve.standard }
                            }
                        }
                    }
                }
            }
        }

        // ── The settings ──
        Item {
            id: body
            Layout.fillWidth: true
            implicitHeight: root.expanded ? contentColumn.implicitHeight : 0
            clip: root.expander
            visible: (implicitHeight > 0 || !root.expander) && !root.ryokuEmpty

            Behavior on implicitHeight {
                enabled: root.expander
                animation: NumberAnimation { duration: Looks.transition.enabled ? Looks.transition.duration.slow : 0; easing.type: Easing.BezierSpline; easing.bezierCurve: Looks.transition.easing.bezierCurve.arrive }
            }

            Rectangle {
                visible: root._sheet
                anchors.fill: parent
                anchors.topMargin: root.expander ? -1 : 0
                topLeftRadius: root.expander ? 0 : Looks.settings.radiusLarge
                topRightRadius: topLeftRadius
                bottomLeftRadius: Looks.settings.radiusLarge
                bottomRightRadius: Looks.settings.radiusLarge
                color: Looks.settings.card
                border.width: 1
                border.color: Looks.settings.cardStroke
            }

            Repeater {
                model: root._blocks
                delegate: Item {
                    id: plate
                    required property var modelData
                    readonly property Item block: plate.modelData
                    visible: plate.block && plate.block.visible
                    x: 0
                    y: plate.block ? plate.block.y - Looks.settings.cardPadding : 0
                    width: body.width
                    height: plate.block ? plate.block.height + Looks.settings.cardPadding * 2 : 0
                    LDivider {
                        visible: plate.y > 1
                        anchors.top: parent.top
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.leftMargin: Looks.settings.cardPadding
                    }
                }
            }

            ColumnLayout {
                id: contentColumn
                anchors.left: parent.left
                anchors.right: parent.right
                spacing: 0
                opacity: root.expanded ? 1 : 0
                onImplicitHeightChanged: Qt.callLater(root.relayout)
                onChildrenChanged: Qt.callLater(root.relayout)

                Behavior on opacity {
                    animation: NumberAnimation { duration: Looks.transition.enabled ? Looks.transition.duration.fast : 0; easing.type: Easing.OutQuad }
                }
            }
        }
        Repeater {
            model: root.ryokuPages
            WSettingsRow {
                required property string modelData
                label: Translation.tr(Hidden.title(modelData))
                description: Translation.tr("Set in Ryoku Settings")
                icon: "open"
                clickable: true
                showChevron: true
                searchKeywords: root.ryokuForced !== null ? [root.title] : root.ryokuHeld.names
                onClicked: Quickshell.execDetached(Hidden.command(modelData))
            }
        }
    }
}
