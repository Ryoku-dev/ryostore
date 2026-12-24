pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import inir.services
import inir.modules.iris.components
import inir.modules.iris.style

// Named destinations are the primary navigation. Utilities keep their own
// native plate, and move below the rail only when there is not enough width.
Item {
    id: root
    required property var island
    readonly property real d: IrisStyle.density
    readonly property var tabs: [
        { value: "desktop", label: "Dashboard", glyph: "space_dashboard" },
        { value: "calendar", label: "Calendar", glyph: "calendar_month" },
        { value: "media", label: "Media", glyph: "music_note" },
        { value: "vitals", label: "Performance", glyph: "monitor_heart" },
        { value: "weather", label: "Weather", glyph: "partly_cloudy_day" }
    ]
    readonly property var primaryPages: root.tabs.map(tab => tab.value)
    readonly property var auxiliaryEntries: (root.island.navEntries ?? []).filter(entry =>
        entry.kind !== "|" && !root.primaryPages.includes(entry.page))
    readonly property real gap: IrisStyle.spaceSmall
    readonly property real primaryWidth: Math.max(340 * root.d, Math.ceil(tabs.needTotal + 2 * tabs.inset))
    readonly property bool singleRail: root.primaryWidth + utilities.implicitWidth + root.gap <= root.width
    implicitHeight: Math.ceil(rail.implicitHeight)
    implicitWidth: Math.ceil(root.primaryWidth + utilities.implicitWidth + root.gap)

    GridLayout {
        id: rail
        columns: root.singleRail ? 2 : 1
        width: Math.min(root.width, implicitWidth)
        anchors.horizontalCenter: parent.horizontalCenter
        rowSpacing: root.gap
        columnSpacing: root.gap
        IrisSegmented {
            id: tabs
            objectName: "islandDashboardTabs"
            accessibleName: Translation.tr("Dashboard")
            Layout.alignment: Qt.AlignHCenter
            Layout.preferredWidth: Math.min(root.width, root.primaryWidth)
            Layout.minimumWidth: Layout.preferredWidth
            Layout.preferredHeight: Math.max(implicitHeight, Math.round(36 * root.d))
            options: root.tabs
            current: root.island.effectivePage
            onPicked: value => { root.island.pinned = true; root.island.page = value }
        }
        Flickable {
            id: strip
            visible: root.auxiliaryEntries.length > 0
            Layout.alignment: Qt.AlignHCenter
            Layout.preferredWidth: Math.min(root.width, utilities.implicitWidth)
            Layout.preferredHeight: utilities.implicitHeight
            contentWidth: utilities.implicitWidth
            contentHeight: height
            interactive: contentWidth > width
            flickableDirection: Flickable.HorizontalFlick
            boundsBehavior: Flickable.StopAtBounds
            clip: interactive
            IrisControlPlate {
                id: utilities
                material: root.island.pagePlate ?? IrisStyle.controlPlate
                controlHeight: Math.round(36 * root.d)
                width: implicitWidth
                height: implicitHeight
                RowLayout {
                    spacing: Math.round(4 * root.d)
                    Repeater {
                        model: root.auxiliaryEntries
                        IrisIconButton {
                            id: action
                            required property var modelData
                            objectName: "islandDashboardAction_" + modelData.kind
                            materialIcon: modelData.glyph ?? "settings"
                            implicitWidth: utilities.controlHeight
                            implicitHeight: implicitWidth
                            buttonRadius: utilities.controlRadius
                            buttonRadiusPressed: buttonRadius
                            Accessible.name: Translation.tr(modelData.label)
                            tooltip: Accessible.name
                            selected: !!modelData.page && root.island.effectivePage === modelData.page
                            quiet: !selected
                            onClicked: {
                                root.island.pinned = true
                                if (modelData.kind === "settings") root.island.openSettingsFrom(action)
                                else root.island.activateNav(modelData.kind)
                            }
                            onActiveFocusChanged: if (activeFocus) {
                                const at = action.mapToItem(strip.contentItem, 0, 0).x
                                if (at < strip.contentX) strip.contentX = at
                                else if (at + width > strip.contentX + strip.width)
                                    strip.contentX = Math.min(strip.contentWidth - strip.width, at + width - strip.width)
                            }
                        }
                    }
                }
            }
        }
    }
}
