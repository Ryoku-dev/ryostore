pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import inir.services
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.iris.components
import inir.modules.iris.style

// A panel's sections read as Settings rows: the section's mark and name, a switch, and for what is shown the order
// steps beside it. Shown sections lead in their order; the rest follow, quiet, one switch away.
Rectangle {
    id: root
    property string side: root.spec?.side ?? "left"
    // Settings' row hands its spec here; the row's plate is then the only one.
    property var spec: null
    // The group's fill: none in a Settings row, the panel's quiet fill inside the panel itself.
    property color plate: "transparent"
    // The room a row keeps at both ends: none where the panel already keeps it.
    property real inset: Math.round(14 * root.d)
    readonly property real d: IrisStyle.density
    readonly property var sections: Config.options?.iris?.sidebars?.[root.side]?.sections ?? []
    readonly property var catalog: IrisSidebarSections.catalog
    property var order: []
    function syncOrder(): void {
        const kept = root.order.filter(id => root.sections.includes(id))
        // The order always holds the whole catalogue: with every section off it was empty and kept nothing to switch on.
        if (root.order.length === root.catalog.length && kept.length === root.sections.length
            && kept.every((id, i) => id === root.sections[i])) return
        root.order = root.sections.concat(root.catalog.map(s => s.id).filter(id => !root.sections.includes(id)))
    }
    onSectionsChanged: root.syncOrder()
    Component.onCompleted: root.syncOrder()
    readonly property var ordered: root.order.map(id => root.catalog.find(s => s.id === id)).filter(Boolean)

    function write(order: var): void {
        root.order = order
        Config.setNestedValue("iris.sidebars." + root.side + ".sections", order.filter(id => root.sections.includes(id)))
    }
    function toggle(id: string): void {
        const on = root.sections.includes(id)
        Config.setNestedValue("iris.sidebars." + root.side + ".sections",
            root.order.filter(s => s === id ? !on : root.sections.includes(s)))
    }
    function move(id: string, delta: int): void {
        const enabled = root.order.filter(s => root.sections.includes(s))
        const index = enabled.indexOf(id)
        const other = enabled[index + delta]
        if (index < 0 || other === undefined) return
        const next = [...root.order]
        const a = next.indexOf(id)
        const b = next.indexOf(other)
        next[a] = other
        next[b] = id
        root.write(next)
    }

    implicitHeight: list.implicitHeight
    radius: IrisStyle.radiusTile
    color: root.plate

    Column {
        id: list
        width: root.width
        Repeater {
            model: root.ordered
            Item {
                id: row
                required property var modelData
                required property int index
                readonly property int position: root.sections.indexOf(row.modelData.id)
                readonly property bool shown: row.position >= 0
                width: list.width
                height: Math.round(46 * root.d)

                // The section's glyph in its colour, no tile under it: the same mark Settings gives its areas and links.
                MaterialSymbol {
                    id: mark
                    anchors.left: parent.left
                    anchors.leftMargin: root.inset
                    anchors.verticalCenter: parent.verticalCenter
                    width: Math.round(26 * root.d)
                    horizontalAlignment: Text.AlignHCenter
                    text: row.modelData.icon
                    iconSize: Math.round(19 * root.d)
                    color: IrisStyle.iconColour === "mono" ? IrisStyle.textSecondary : IrisStyle.iconHue(IrisStyle.accent)
                    opacity: row.shown ? 1 : 0.4
                    Behavior on opacity { NumberAnimation { duration: IrisStyle.duration(140); easing.type: IrisStyle.feedbackEasing } }
                }
                IrisText {
                    anchors.left: mark.right
                    anchors.leftMargin: Math.round(12 * root.d)
                    anchors.right: steps.left
                    anchors.rightMargin: Math.round(8 * root.d)
                    anchors.verticalCenter: parent.verticalCenter
                    text: Translation.tr(row.modelData.label)
                    color: row.shown ? IrisStyle.text : IrisStyle.muted
                    font.pixelSize: IrisStyle.typeLabel
                    font.weight: IrisStyle.weight(Font.Medium)
                    elide: Text.ElideRight
                }
                Row {
                    id: steps
                    anchors.right: toggle.left
                    anchors.rightMargin: Math.round(8 * root.d)
                    anchors.verticalCenter: parent.verticalCenter
                    visible: row.shown
                    width: visible ? implicitWidth : 0
                    spacing: 0
                    IrisIconButton {
                        implicitWidth: Math.round(30 * root.d)
                        iconSize: Math.round(18 * root.d)
                        materialIcon: "keyboard_arrow_up"
                        enabled: row.position > 0
                        opacity: enabled ? 1 : 0.3
                        Accessible.name: Translation.tr("Move up")
                        onClicked: root.move(row.modelData.id, -1)
                    }
                    IrisIconButton {
                        implicitWidth: Math.round(30 * root.d)
                        iconSize: Math.round(18 * root.d)
                        materialIcon: "keyboard_arrow_down"
                        enabled: row.position < root.sections.length - 1
                        opacity: enabled ? 1 : 0.3
                        Accessible.name: Translation.tr("Move down")
                        onClicked: root.move(row.modelData.id, 1)
                    }
                }
                IrisSwitch {
                    id: toggle
                    anchors.right: parent.right
                    anchors.rightMargin: root.inset
                    anchors.verticalCenter: parent.verticalCenter
                    on: row.shown
                    name: Translation.tr(row.modelData.label)
                    onToggled: root.toggle(row.modelData.id)
                }
                IrisHairline {
                    anchors.left: parent.left
                    anchors.leftMargin: root.inset + Math.round(38 * root.d)
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    visible: row.index < root.ordered.length - 1
                }
            }
        }
    }
}
