pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import inir
import inir.services
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.iris.components
import inir.modules.iris.style
import inir.modules.iris.widgets

// A daybook inside the Island, not a second panel. The host owns scrolling;
// the board publishes its natural height and keeps each tile in the native kit.
Item {
    id: root
    required property var island
    readonly property real d: IrisStyle.density
    readonly property var kinds: ["weather", "profile", "clock", "calendar", "resources", "media"]
    readonly property var cards: {
        const chosen = Array.from(root.island.options?.dashboardCards ?? root.kinds)
            .filter((kind, index, all) => root.kinds.includes(kind) && all.indexOf(kind) === index)
        return chosen
    }
    readonly property bool wide: width >= Math.round(740 * root.d)
    readonly property bool defaultOrder: root.cards.join() === root.kinds.join()
    readonly property bool composed: root.wide && root.defaultOrder
    readonly property int columns: root.composed ? 3 : width >= Math.round(540 * root.d) ? 2 : 1
    readonly property var orderedCards: !root.composed && root.defaultOrder
        ? (root.columns === 2 ? ["clock", "weather", "profile", "resources", "calendar", "media"]
            : ["clock", "weather", "profile", "calendar", "media", "resources"])
        : root.cards
    readonly property real gap: Math.round(12 * root.d)
    readonly property real cardPadding: Math.round(12 * root.d)
    property real bodyRadius: IrisStyle.radiusPanel
    property real bodyInset: Math.round(16 * root.d)
    readonly property real cardRadius: IrisStyle.concentric(bodyRadius, bodyInset, IrisStyle.radiusCard)
    readonly property bool active: root.island.expanded && root.island.effectivePage === "desktop"
    property date selectedDate: root.island.dashboardSelectedDate ?? DateTime.clock.date
    function selectDate(value): void {
        if (root.island.dashboardSelectedDate !== undefined) root.island.dashboardSelectedDate = value
        else root.selectedDate = value
    }
    implicitHeight: root.cards.length ? board.implicitHeight : Math.round(136 * root.d)
    readonly property real contentHeight: implicitHeight

    function go(page: string): void {
        root.island.pinned = true
        root.island.page = page
    }

    IrisButton {
        visible: root.cards.length === 0
        anchors.centerIn: parent
        text: Translation.tr("Customize dashboard")
        onClicked: GlobalStates.openSettingsAt("iris", "bar/Dashboard")
    }

    function cell(kind: string, index: int): var {
        if (!root.composed) return { row: Math.floor(index / root.columns), column: index % root.columns, rows: 1, span: 1 }
        // Three readable columns: date/context, calendar/vitals, and playback.
        // A customized ordering falls back to the regular two/one-column flow.
        return ({ clock: { row: 0, column: 0, rows: 1, span: 1 },
            weather: { row: 1, column: 0, rows: 1, span: 1 },
            profile: { row: 2, column: 0, rows: 1, span: 1 },
            calendar: { row: 0, column: 1, rows: 2, span: 1 },
            resources: { row: 2, column: 1, rows: 1, span: 1 },
            media: { row: 0, column: 2, rows: 3, span: 1 } })[kind]
    }

    component CardHeading: RowLayout {
        id: heading
        property string title: ""
        property string glyph: ""
        property string destination: ""
        property color ink: IrisStyle.text
        spacing: IrisStyle.spaceSmall
        MaterialSymbol {
            visible: heading.glyph.length > 0
            text: heading.glyph
            iconSize: Math.round(17 * root.d)
            color: heading.ink
        }
        IrisText {
            Layout.fillWidth: true
            text: heading.title
            role: IrisText.Name
            color: heading.ink
            font.weight: IrisStyle.weight(Font.DemiBold)
            elide: Text.ElideRight
        }
        IrisIconButton {
            visible: heading.destination.length > 0
            implicitWidth: Math.round(32 * root.d)
            implicitHeight: implicitWidth
            materialIcon: "arrow_outward"
            Accessible.name: heading.title
            tooltip: Accessible.name
            onClicked: root.go(heading.destination)
        }
    }

    GridLayout {
        id: board
        width: root.width
        columns: root.columns
        rowSpacing: root.gap
        columnSpacing: root.gap
        Repeater {
            model: root.orderedCards
            IrisPlate {
                id: card
                required property string modelData
                required property int index
                readonly property var place: root.cell(modelData, index)
                Layout.row: place.row
                Layout.column: place.column
                Layout.rowSpan: place.rows
                Layout.columnSpan: place.span
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.preferredWidth: !root.composed ? 1 : (place.column === 0 ? 220 : place.column === 1 ? 306 : 254) * root.d
                Layout.minimumWidth: !root.composed ? 0 : (place.column === 0 ? 178 : place.column === 1 ? 244 : 205) * root.d
                Layout.minimumHeight: implicitHeight
                implicitHeight: Math.max((modelData === "calendar" ? 212 : modelData === "media" && root.composed ? 318
                    : modelData === "clock" ? 100 : 108) * root.d,
                    (content.item?.implicitHeight ?? 0) + 2 * root.cardPadding)
                radius: root.cardRadius
                // The clock reads like typography on the chassis. The other
                // cards are quiet native plates; only the record owns artwork.
                color: modelData === "clock" ? IrisStyle.fillQuiet : IrisStyle.islandPlate
                Loader {
                    id: content
                    anchors.fill: parent
                    anchors.margins: root.cardPadding
                    sourceComponent: card.modelData === "weather" ? weather
                        : card.modelData === "profile" ? profile
                        : card.modelData === "clock" ? clock
                        : card.modelData === "calendar" ? calendar : card.modelData === "resources" ? resources : media
                }
            }
        }
    }

    Component {
        id: weather
        ColumnLayout {
            id: sky
            readonly property bool ready: Weather.enabled && !String(Weather.data?.temp ?? "--").startsWith("--")
            readonly property string glyph: Weather.enabled ? Icons.getWeatherIcon(Weather.data?.wCode, Weather.isNightNow()) ?? "partly_cloudy_day" : "cloud_off"
            spacing: IrisStyle.spaceSmall
            CardHeading {
                Layout.fillWidth: true
                title: Weather.enabled && Weather.showVisibleCity ? Weather.visibleCity : Translation.tr("Weather")
                glyph: sky.glyph
                destination: Weather.enabled ? "weather" : ""
            }
            RowLayout {
                visible: sky.ready
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: IrisStyle.spaceSmall
                IrisNumber {
                    text: String(Weather.data?.temp ?? "")
                    pixelSize: Math.round(IrisStyle.typeTitleLarge * 1.3)
                    weight: IrisStyle.figureWeight
                    color: IrisStyle.text
                }
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2 * root.d
                    IrisText {
                        Layout.fillWidth: true
                        text: Weather.withRain(Weather.data?.description, true)
                        role: IrisText.Name
                        elide: Text.ElideRight
                    }
                    IrisText {
                        Layout.fillWidth: true
                        text: Translation.tr("Feels like %1").arg(Weather.data?.tempFeelsLike ?? "—")
                        role: IrisText.Meta
                        elide: Text.ElideRight
                    }
                }
            }
            IrisText {
                Layout.fillWidth: true
                Layout.fillHeight: true
                verticalAlignment: Text.AlignVCenter
                visible: !sky.ready
                role: IrisText.Meta
                text: Weather.enabled ? Translation.tr("Weather") : Translation.tr("Disabled")
            }
            IrisChip {
                visible: !Weather.enabled
                Layout.alignment: Qt.AlignLeft
                glyph: "settings"
                label: Translation.tr("Set up weather")
                labelCap: Math.max(0, sky.width - 42 * root.d)
                onClicked: GlobalStates.openSettingsAt("iris", "sources/Weather")
            }
        }
    }
    Component {
        id: profile
        ColumnLayout {
            spacing: IrisStyle.spaceSmall
            RowLayout {
                Layout.fillWidth: true
                spacing: IrisStyle.spaceSmall
                FaceAvatar { Layout.preferredWidth: Math.round(42 * root.d); Layout.preferredHeight: Layout.preferredWidth }
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2 * root.d
                    IrisText {
                        Layout.fillWidth: true
                        text: SystemInfo.displayName || SystemInfo.username
                        role: IrisText.Name
                        font.weight: IrisStyle.weight(Font.DemiBold)
                        elide: Text.ElideRight
                    }
                    IrisText {
                        Layout.fillWidth: true
                        text: Translation.tr("On for %1").arg((DateTime.uptimeDisplay ?? DateTime.uptime) || "--")
                        role: IrisText.Meta
                        elide: Text.ElideRight
                    }
                }
            }
            Item { Layout.fillHeight: true }
            RowLayout {
                Layout.alignment: Qt.AlignHCenter
                spacing: IrisStyle.spaceSmall
                IrisIconButton {
                    quiet: false
                    materialIcon: "tune"
                    Accessible.name: Translation.tr("Quick controls")
                    tooltip: Accessible.name
                    onClicked: root.island.activateNav("controls")
                }
                IrisIconButton {
                    quiet: false
                    materialIcon: "palette"
                    Accessible.name: Translation.tr("Customize dashboard")
                    tooltip: Accessible.name
                    onClicked: GlobalStates.openSettingsAt("iris", "bar/Dashboard")
                }
                IrisIconButton {
                    quiet: false
                    materialIcon: "power_settings_new"
                    Accessible.name: Translation.tr("Session")
                    tooltip: Accessible.name
                    onClicked: { root.island.expanded = false; GlobalStates.sessionOpen = true }
                }
            }
        }
    }
    Component {
        id: clock
        ColumnLayout {
            id: clockFace
            spacing: 4 * root.d
            Item { Layout.fillHeight: true }
            IrisText {
                Layout.fillWidth: true
                text: Translation.locale.toString(DateTime.clock.date, "dddd, MMM d")
                role: IrisText.Meta
                elide: Text.ElideRight
            }
            IrisClock {
                Layout.alignment: Qt.AlignLeft
                pixelSize: Math.max(IrisStyle.typeTitleLarge, Math.min(Math.round(IrisStyle.typeTitleLarge * 1.65), Math.floor(clockFace.width / 4.5)))
            }
            Item { Layout.fillHeight: true }
        }
    }
    Component {
        id: calendar
        ColumnLayout {
            spacing: IrisStyle.spaceSmall
            CardHeading {
                Layout.fillWidth: true
                title: Translation.tr("Calendar")
                glyph: "calendar_month"
                destination: "calendar"
            }
            RowLayout {
                Layout.fillWidth: true
                IrisIconButton {
                    implicitWidth: Math.round(30 * root.d)
                    implicitHeight: implicitWidth
                    materialIcon: "chevron_left"
                    Accessible.name: Translation.tr("Previous month")
                    tooltip: Accessible.name
                    onClicked: root.selectDate(new Date(root.selectedDate.getFullYear(), root.selectedDate.getMonth() - 1, 1))
                }
                IrisButton {
                    Layout.fillWidth: true
                    implicitHeight: Math.round(28 * root.d)
                    quiet: true
                    text: Translation.locale.toString(root.selectedDate, "MMMM yyyy")
                    Accessible.name: Translation.tr("Calendar") + ": " + text
                    onClicked: root.go("calendar")
                }
                IrisIconButton {
                    implicitWidth: Math.round(30 * root.d)
                    implicitHeight: implicitWidth
                    materialIcon: "today"
                    Accessible.name: Translation.tr("Today")
                    tooltip: Accessible.name
                    onClicked: root.selectDate(DateTime.clock.date)
                }
                IrisIconButton {
                    implicitWidth: Math.round(30 * root.d)
                    implicitHeight: implicitWidth
                    materialIcon: "chevron_right"
                    Accessible.name: Translation.tr("Next month")
                    tooltip: Accessible.name
                    onClicked: root.selectDate(new Date(root.selectedDate.getFullYear(), root.selectedDate.getMonth() + 1, 1))
                }
            }
            IrisMonthGrid {
                Layout.fillWidth: true
                selectedDate: root.selectedDate
                cellHeight: Math.round(23 * root.d)
                onDateSelected: value => root.selectDate(value)
            }

        }
    }
    Component {
        id: resources
        ColumnLayout {
            id: meters
            spacing: IrisStyle.spaceSmall
            ResourceUsageMonitor { target: meters; active: root.active }
            CardHeading {
                Layout.fillWidth: true
                title: Translation.tr("Performance")
                glyph: "monitor_heart"
                destination: "vitals"
            }
            RowLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: IrisStyle.spaceSmall
                Repeater {
                    model: ["cpu", "memory", "disk"]
                    ColumnLayout {
                        id: meter
                        required property string modelData
                        readonly property real value: modelData === "cpu" ? ResourceUsage.cpuUsage
                            : modelData === "memory" ? ResourceUsage.memoryUsedPercentage : ResourceUsage.diskUsedPercentage
                        readonly property string label: modelData === "cpu" ? Translation.tr("CPU")
                            : modelData === "memory" ? Translation.tr("RAM") : Translation.tr("Disk")
                        Layout.fillWidth: true
                        Layout.preferredWidth: 1
                        Layout.minimumWidth: Math.round(44 * root.d)
                        Layout.maximumWidth: Infinity
                        spacing: Math.round(4 * root.d)
                        ProgressRing {
                            Layout.alignment: Qt.AlignHCenter
                            Layout.preferredWidth: Math.round(44 * root.d)
                            Layout.preferredHeight: Layout.preferredWidth
                            progress: meter.value
                            tint: meter.value >= 0.85 ? IrisStyle.danger : IrisStyle.accent
                            stroke: Math.max(2, Math.round(3 * root.d))
                            IrisText {
                                anchors.centerIn: parent
                                text: Math.round(meter.value * 100) + "%"
                                font.pixelSize: IrisStyle.typeMeta
                                font.family: IrisStyle.fontNumbers
                                font.weight: IrisStyle.weight(Font.DemiBold)
                                font.features: ({ "tnum": 1 })
                            }
                        }
                        IrisText { Layout.alignment: Qt.AlignHCenter; text: meter.label; role: IrisText.Meta }
                        TapHandler { cursorShape: Qt.PointingHandCursor; onTapped: root.go("vitals") }
                    }
                }
            }
        }
    }
    Component {
        id: media
        Item {
            id: mediaTile
            implicitHeight: mediaBody.implicitHeight
            readonly property bool artwork: root.active && (Config.options?.iris?.player?.artworkBackground ?? true)
                && player.hasPlayer && player.playback.displayedArtFilePath.length > 0
            Loader {
                anchors.fill: parent
                anchors.margins: -root.cardPadding
                active: mediaTile.artwork
                sourceComponent: IrisMediaBackdrop {
                    source: player.playback.displayedArtFilePath
                    radius: root.cardRadius
                    strength: 0.62
                }
            }
            ColumnLayout {
                id: mediaBody
                anchors.fill: parent
                spacing: IrisStyle.spaceSmall
                CardHeading {
                    Layout.fillWidth: true
                    title: Translation.tr("Media")
                    glyph: "music_note"
                    destination: "media"
                    ink: mediaTile.artwork && !IrisStyle.light ? IrisStyle.onMedia : IrisStyle.text
                }
                Item { Layout.fillHeight: true }
                IrisMediaCard {
                    id: player
                    Layout.fillWidth: true
                    Layout.preferredHeight: implicitHeight
                    active: root.active
                    portrait: true
                    contentPadding: 0
                    showBackground: false
                    showPlayers: false
                    overMedia: mediaTile.artwork && !IrisStyle.light
                }
                Item { Layout.fillHeight: true }
            }
        }
    }
}
