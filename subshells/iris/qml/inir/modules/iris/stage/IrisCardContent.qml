pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import QtQuick.Shapes
import Quickshell
import Quickshell.Services.SystemTray
import Quickshell.Bluetooth
import Quickshell.Widgets
import inir
import inir.services
import inir.services.deferred
import inir.modules.common
import inir.modules.common.functions
import inir.modules.common.widgets
import inir.modules.iris.style
import inir.modules.iris.components
import inir.modules.iris.pieces
import inir.modules.iris.bar
import inir.modules.iris.bar.island
import inir.modules.iris.sidebar
import inir.modules.iris.state

Item {
    id: root

    property string kind: ""
    property string screenName: ""
    property bool contentActive: true
    property date initialCalendarDate: DateTime.clock.date
    signal calendarDateSelected(date value)
    readonly property real d: IrisStyle.density
    // The card's body (IrisStage sets both): every plate on its edge rounds by what the inset leaves of the body's corner,
    // so the band between them is as wide round the curve as along the sides (DI29).
    property real bodyRadius: IrisStyle.radiusSheet
    property real bodyInset: IrisStyle.cardPad
    // The holder already keeps bodyInset round what would otherwise reach the body's edge (an Island page).
    property bool inset: false
    readonly property real edgeInset: root.bleeds && !root.inset ? 0 : root.bodyInset
    readonly property real plateRadius: IrisStyle.concentric(root.bodyRadius, root.edgeInset, IrisStyle.radiusRow)
    // The pickers' rows reach 6 px past the content's edge.
    readonly property real listRadius: IrisStyle.concentric(root.bodyRadius, root.edgeInset - 6 * root.d, IrisStyle.radiusRow)
    // Album sets a card on the page: no plate in it, lines between its parts.
    readonly property bool flat: IrisDesign.wears("cards")
    // A card drawn by the Design keeps no room of its own, so the body keeps it.
    readonly property bool bleeds: body.designUrl.length === 0 && (["weather", "notifications", "media", "visualizer"].includes(root.kind)
        || root.kind === "media" || root.kind === "calendar")
    readonly property real contentHeight: body.item?.implicitHeight ?? 0
    readonly property color light: {
        switch (root.kind) {
        case "weather": return IrisStyle.skyLight(Icons.getWeatherIcon(Weather.data.wCode, Weather.isNightNow()) ?? "")
        case "sound": return IrisStyle.identity.indigo
        case "mic": return IrisStyle.identity.orange
        case "tools": return IrisStyle.secondaryAccent
        case "tray": return IrisStyle.identity.teal
        case "calendar": return IrisStyle.identity.red
        case "media":
        case "visualizer": return "transparent"
        case "network": return IrisStyle.identity.blue
        case "bluetooth": return IrisStyle.identity.sky
        case "vitals": return IrisStyle.identity.teal
        case "workspaces": return IrisStyle.identity.purple
        case "updates": return IrisStyle.secondaryAccent
        case "anime": return IrisStyle.identity.pink
        case "watching": return IrisStyle.identity.pink
        case "shellUpdate": return IrisStyle.secondaryAccent
        case "vpn": return IrisStyle.identity.green
        default: return IrisStyle.wallpaperLight
        }
    }
    signal navigate()
    function close(): void { root.navigate() }

    implicitHeight: root.contentHeight

    Loader {
        id: body
        width: root.width
        active: root.kind.length > 0
        // A Design may draw a whole card its own way (its part `cardWeather`, `cardVitals`…); it reads `card`.
        readonly property string designUrl: root.kind.length > 0 ? IrisDesign.skin("card" + root.kind.charAt(0).toUpperCase() + root.kind.slice(1)) : ""
        sourceComponent: {
            if (body.designUrl.length > 0) return designCard
            switch (root.kind) {
            case "weather": return weatherCard
            case "notifications": return notificationsCard
            case "calendar": return calendarCard
            case "sound": return soundCard
            case "mic": return micCard
            case "tools": return toolsCard
            case "tray": return trayCard
            case "media":
            case "visualizer": return mediaCard
            case "network": return networkCard
            case "bluetooth": return bluetoothCard
            case "vitals": return vitalsCard
            case "workspaces": return workspacesCard
            case "updates": return updatesCard
            case "anime": return animeCard
            case "watching": return watchingCard
            case "shellUpdate": return shellUpdateCard
            case "vpn": return vpnCard
            default: return null
            }
        }
    }

    // In a Loader of its own: one that has both a `source` and a `sourceComponent` empties itself when both turn at once.
    Component {
        id: designCard
        Loader {
            source: body.designUrl
            onLoaded: item.card = root
        }
    }

    component VpnRow: MouseArea {
        id: vpnRow
        property string label: ""
        property string detail: ""
        property bool on: false
        property string connection: ""
        readonly property var choice: Vpn.choices.find(entry => entry.id === vpnRow.connection) ?? null
        readonly property bool told: ["busy", "failed"].includes(vpnRow.choice?.state ?? "")
        signal toggled()
        implicitHeight: Math.round(42 * root.d)
        cursorShape: Qt.PointingHandCursor
        hoverEnabled: true
        // While one connects its own row gives up; the others wait.
        enabled: !Vpn.busy || vpnRow.choice?.state === "busy"
        Accessible.role: Accessible.CheckBox
        Accessible.name: vpnRow.label
        Accessible.checked: vpnRow.on
        onClicked: vpnRow.toggled()
        Rectangle {
            anchors.fill: parent
            radius: root.plateRadius
            color: vpnRow.containsMouse ? IrisStyle.fillHover : IrisStyle.fillQuiet
            Behavior on color { enabled: !Recolour.moving; ColorAnimation { duration: IrisStyle.duration(120); easing.type: IrisStyle.feedbackEasing } }
        }
        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: Math.round(12 * root.d)
            anchors.rightMargin: Math.round(10 * root.d)
            spacing: 10 * root.d
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0
                IrisText {
                    Layout.fillWidth: true
                    text: vpnRow.label
                    elide: Text.ElideRight
                    // On, the connection's name reads first; off, it steps back (SYSTEM.md §4). Green stays on the switch.
                    color: vpnRow.on ? IrisStyle.text : IrisStyle.textSecondary
                    font.pixelSize: IrisStyle.typeLabel
                    font.weight: IrisStyle.weight(vpnRow.on ? Font.DemiBold : Font.Medium)
                }
                IrisText {
                    Layout.fillWidth: true
                    visible: text.length > 0
                    text: vpnRow.told ? vpnRow.choice.note : vpnRow.detail
                    color: vpnRow.choice?.state === "failed" ? IrisStyle.danger : IrisStyle.textSecondary
                    elide: Text.ElideRight
                    font.pixelSize: IrisStyle.typeFootnote
                }
            }
            IrisSwitch {
                on: vpnRow.on
                name: vpnRow.label
                enabled: vpnRow.enabled
                onToggled: vpnRow.toggled()
            }
        }
    }

    // One fact of a connection: its name quiet on the left, the value on the right; a tap copies it.
    component VpnFact: MouseArea {
        id: fact
        property string label: ""
        property string value: ""
        property string shown: fact.value
        property string glyph: "content_copy"
        signal copy(string value)
        implicitHeight: Math.round(28 * root.d)
        hoverEnabled: true
        cursorShape: fact.value.length > 0 ? Qt.PointingHandCursor : Qt.ArrowCursor
        visible: fact.value.length > 0
        onClicked: fact.copy(fact.value)
        Accessible.role: Accessible.Button
        Accessible.name: fact.label + " " + fact.shown
        Rectangle {
            anchors.fill: parent
            radius: IrisStyle.concentric(root.plateRadius, 4 * root.d, IrisStyle.radiusChip)
            color: fact.containsMouse ? IrisStyle.fillHover : ColorUtils.applyAlpha(IrisStyle.fillHover, 0)
            Behavior on color { enabled: !Recolour.moving; ColorAnimation { duration: IrisStyle.duration(120); easing.type: IrisStyle.feedbackEasing } }
        }
        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: Math.round(10 * root.d)
            anchors.rightMargin: Math.round(8 * root.d)
            spacing: Math.round(8 * root.d)
            IrisText {
                text: fact.label
                color: IrisStyle.muted
                font.pixelSize: IrisStyle.typeMeta
            }
            IrisText {
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignRight
                text: fact.shown
                elide: Text.ElideMiddle
                font.pixelSize: IrisStyle.typeMeta
                font.features: ({ "tnum": 1 })
            }
            MaterialSymbol {
                visible: fact.glyph.length > 0
                text: fact.glyph
                iconSize: Math.round(14 * root.d)
                color: IrisStyle.muted
                opacity: fact.containsMouse ? 1 : 0
                Behavior on opacity { NumberAnimation { duration: IrisStyle.duration(120); easing.type: IrisStyle.feedbackEasing } }
            }
        }
    }
    // A connection's facts rest on one quiet fill under its row.
    component VpnFacts: Rectangle {
        default property alias facts: factColumn.data
        implicitHeight: factColumn.implicitHeight + Math.round(8 * root.d)
        radius: root.plateRadius
        color: IrisStyle.fillQuiet
        ColumnLayout {
            id: factColumn
            anchors.fill: parent
            anchors.margins: Math.round(4 * root.d)
            spacing: 0
        }
    }

    component SectionCard: IrisSidebarSection {
        bare: true
        plateRadius: root.plateRadius
        pad: root.inset && root.bleeds ? 0 : Math.round(14 * root.d)
        expanded: true
        contentActive: root.contentActive
        onNavigate: root.close()
    }


    readonly property var cardOptions: Config.options?.iris?.appearance?.surfaces?.cards ?? ({})
    component LevelCard: ColumnLayout {
        id: level
        property bool input: false
        readonly property bool muted: level.input ? Audio.micMuted : (Audio.sink?.audio?.muted ?? false)
        readonly property real value: Math.max(0, Math.min(1, (level.input ? Audio.micVolume : Audio.value) ?? 0))
        readonly property string device: Audio.friendlyDeviceName(level.input ? Audio.source : Audio.defaultSink)
        readonly property string name: level.input ? Translation.tr("Microphone") : Translation.tr("Sound")
        readonly property string glyph: level.input ? (level.muted ? "mic_off" : "mic")
            : level.muted ? "volume_off" : level.value < 0.34 ? "volume_mute" : level.value < 0.67 ? "volume_down" : "volume_up"
        spacing: Math.round(12 * root.d)
        CardHeader {
            visible: root.cardOptions?.header ?? true
            glyph: level.input ? "mic" : "volume_up"
            tint: IrisStyle.accent
            title: level.name
            detail: level.device
        }
        IrisPlate {
            Layout.fillWidth: true
            implicitHeight: levelContent.implicitHeight + (root.flat ? 0 : Math.round(24 * root.d))
            radius: root.plateRadius
            color: root.flat ? "transparent" : IrisStyle.fillQuiet
            ColumnLayout {
                id: levelContent
                anchors.fill: parent
                anchors.margins: root.flat ? 0 : Math.round(12 * root.d)
                spacing: Math.round(10 * root.d)
                RowLayout {
                    Layout.fillWidth: true
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: Math.round(2 * root.d)
                        IrisText {
                            text: level.input ? Translation.tr("Microphone") : Translation.tr("Volume")
                            role: IrisText.Meta
                        }
                        IrisNumber {
                            text: Math.round(level.value * 100) + "%"
                            pixelSize: Math.round(IrisStyle.typeTitleLarge * 1.5)
                            weight: IrisStyle.figureWeight
                            color: level.muted ? IrisStyle.textTertiary : IrisStyle.text
                        }
                    }
                    IrisIconButton {
                        // On the page the line under it carries the same key.
                        visible: !root.flat
                        materialIcon: level.glyph
                        selected: !level.muted
                        implicitWidth: Math.round(44 * root.d)
                        implicitHeight: implicitWidth
                        Accessible.name: level.input ? Translation.tr("Microphone") : Translation.tr("Volume")
                        tooltip: Accessible.name
                        onClicked: level.input ? Audio.toggleMicMute() : Audio.toggleMute()
                    }
                }
                IrisCapsuleSlider {
                    Layout.fillWidth: true
                    implicitHeight: Math.round(38 * root.d)
                    muted: level.muted
                    icon: level.glyph
                    value: level.value
                    Accessible.name: level.input ? Translation.tr("Microphone") : Translation.tr("Volume")
                    onMoved: next => level.input ? Audio.setSourceVolume(next) : Audio.setSinkVolume(next)
                    onIconClicked: level.input ? Audio.toggleMicMute() : Audio.toggleMute()
                }
            }
        }
        IrisDeviceList {
            rowRadius: root.listRadius
            visible: root.cardOptions?.devices ?? true
            Layout.fillWidth: true
            headings: true
            outputs: !level.input
            inputs: level.input
        }
    }

    Component {
        id: weatherCard
        SectionCard { kind: "weather" }
    }
    Component {
        id: notificationsCard
        SectionCard { kind: "notifications" }
    }
    Component {
        id: calendarCard
        SectionCard {
            kind: "calendar"
            initialCalendarDate: root.initialCalendarDate
            onCalendarDateSelected: value => root.calendarDateSelected(value)
        }
    }
    Component {
        id: soundCard
        ColumnLayout {
            spacing: 6 * root.d
            LevelCard { Layout.fillWidth: true }
            SectionCard {
                visible: root.cardOptions?.mixer ?? true
                Layout.fillWidth: true
                Layout.leftMargin: -14 * root.d
                Layout.rightMargin: -14 * root.d
                plateRadius: IrisStyle.concentric(root.bodyRadius, root.edgeInset - 14 * root.d, IrisStyle.radiusRow)
                kind: "mixer"
            }
        }
    }
    Component {
        id: micCard
        LevelCard { input: true }
    }
    Component {
        id: toolsCard
        ColumnLayout {
            spacing: 14 * root.d
            CardHeader {
                glyph: "timer"
                tint: IrisStyle.identity.orange
                title: Translation.tr("Timers")
                detail: TimerService.countdownRunning || TimerService.pomodoroRunning || TimerService.stopwatchRunning
                    ? Translation.tr("Running") : Translation.tr("Tap a dial to start, scroll to adjust")
            }
            IrisTools {
                Layout.fillWidth: true
                onActivityRequested: { root.close(); IrisState.islandPageRequest = "activity" }
            }
        }
    }
    Component {
        id: trayCard
        ColumnLayout {
            id: tray
            readonly property var items: SystemTray.items.values.filter(item => item && item.id
                && (!(Config.options?.iris?.tray?.hidePassive ?? false) || item.status !== Status.Passive))
            spacing: 12 * root.d
            CardHeader {
                glyph: "apps"
                tint: IrisStyle.identity.teal
                title: Translation.tr("Tray")
                detail: tray.items.length > 0 ? Translation.tr("%1 background apps").arg(tray.items.length) : Translation.tr("Background apps")
            }
            IrisTray { Layout.fillWidth: true; showHeader: false; items: tray.items }
        }
    }

    Component {
        id: networkCard
        ColumnLayout {
            spacing: 10 * root.d
            CardHeader {
                glyph: Network.ethernet ? "lan" : Network.wifiEnabled ? "wifi" : "wifi_off"
                tint: IrisStyle.identity.blue
                title: Translation.tr("Network")
                detail: Network.ethernet ? Translation.tr("Ethernet")
                    : !Network.wifiEnabled ? Translation.tr("Wi-Fi off")
                    : Network.networkName.length > 0 ? Network.networkName : Translation.tr("Not connected")
                IrisIconButton {
                    materialIcon: "refresh"
                    enabled: Network.wifiEnabled
                    Accessible.name: Translation.tr("Scan for networks")
                    onClicked: Network.rescanWifi()
                }
                IrisIconButton {
                    materialIcon: Network.wifiEnabled ? "wifi" : "wifi_off"
                    selected: Network.wifiEnabled
                    Accessible.name: Translation.tr("Wi-Fi")
                    onClicked: Network.toggleWifi()
                }
            }
            IrisNetworkList {
                rowRadius: root.listRadius
                Layout.fillWidth: true
                Layout.leftMargin: -6 * root.d
                Layout.rightMargin: -6 * root.d
            }
        }
    }
    Component {
        id: bluetoothCard
        ColumnLayout {
            spacing: 10 * root.d
            CardHeader {
                glyph: BluetoothStatus.enabled ? "bluetooth" : "bluetooth_disabled"
                tint: IrisStyle.identity.sky
                title: Translation.tr("Bluetooth")
                detail: BluetoothStatus.activeDeviceSummary() || (BluetoothStatus.enabled
                    ? Translation.tr("Nothing connected") : Translation.tr("Off"))
                IrisIconButton {
                    materialIcon: BluetoothStatus.enabled ? "bluetooth" : "bluetooth_disabled"
                    selected: BluetoothStatus.enabled
                    enabled: BluetoothStatus.available
                    Accessible.name: Translation.tr("Bluetooth")
                    onClicked: if (Bluetooth.defaultAdapter) Bluetooth.defaultAdapter.enabled = !Bluetooth.defaultAdapter.enabled
                }
            }
            // What is connected and has a battery, as a headset's controllers show theirs: an open gauge each, the
            // device inside it, its charge in figures under it, red once it runs low.
            RowLayout {
                id: charges
                readonly property var devices: (Bluetooth.devices?.values ?? []).filter(device => device?.connected && device?.batteryAvailable).slice(0, 4)
                function glyphOf(icon: string): string {
                    return /headset|headphone|audio-card|earbud/i.test(icon) ? "headphones"
                        : /mouse/i.test(icon) ? "mouse" : /keyboard/i.test(icon) ? "keyboard"
                        : /phone/i.test(icon) ? "smartphone" : /gaming|joystick|gamepad/i.test(icon) ? "sports_esports"
                        : /watch/i.test(icon) ? "watch" : /speaker/i.test(icon) ? "speaker" : "bluetooth"
                }
                visible: charges.devices.length > 0
                Layout.fillWidth: true
                Layout.topMargin: 2 * root.d
                spacing: 8 * root.d
                Repeater {
                    model: charges.devices
                    ColumnLayout {
                        id: charge
                        required property var modelData
                        readonly property real level: Math.max(0, Math.min(1, Number(charge.modelData.battery) || 0))
                        readonly property color tint: charge.level <= 0.2 ? IrisStyle.danger : IrisStyle.identity.purple
                        Layout.fillWidth: true
                        spacing: 2 * root.d
                        Accessible.name: String(charge.modelData.name ?? "") + ", " + Math.round(charge.level * 100) + "%"
                        ProgressRing {
                            Layout.alignment: Qt.AlignHCenter
                            Layout.preferredWidth: Math.round(66 * root.d)
                            Layout.preferredHeight: Layout.preferredWidth
                            sweep: 270
                            stroke: Math.max(4, 6 * root.d)
                            tint: charge.tint
                            progress: charge.level
                            Behavior on progress { NumberAnimation { duration: IrisStyle.morphDuration; easing.type: Easing.OutCubic } }
                            MaterialSymbol {
                                anchors.centerIn: parent
                                text: charges.glyphOf(String(charge.modelData.icon ?? ""))
                                fill: 1
                                iconSize: Math.round(26 * root.d)
                                color: IrisStyle.text
                            }
                        }
                        Metric {
                            Layout.alignment: Qt.AlignHCenter
                            Layout.topMargin: -12 * root.d
                            value: Math.round(charge.level * 100)
                            unit: "%"
                            pixelSize: IrisStyle.typeHeadline
                            weight: IrisStyle.figureWeight
                            color: IrisStyle.text
                        }
                        IrisText {
                            Layout.fillWidth: true
                            horizontalAlignment: Text.AlignHCenter
                            text: String(charge.modelData.name ?? "")
                            color: IrisStyle.textTertiary
                            font.pixelSize: IrisStyle.typeFootnote
                            elide: Text.ElideRight
                        }
                    }
                }
            }
            IrisBluetoothList {
                rowRadius: root.listRadius
                Layout.fillWidth: true
                Layout.leftMargin: -6 * root.d
                Layout.rightMargin: -6 * root.d
            }
        }
    }
    Component {
        id: vitalsCard
        ColumnLayout {
            id: vitalsBody
            spacing: 12 * root.d
            ResourceUsageMonitor { target: vitalsBody; active: root.contentActive }
            CardHeader {
                glyph: "monitor_heart"
                tint: IrisStyle.accent
                title: Translation.tr("Vitals")
                detail: ResourceUsage.cpuFrequencyMhz > 0
                    ? Translation.tr("%1 cores · %2 GHz").arg(ResourceUsage.cpuCoreUsage.length).arg((ResourceUsage.cpuFrequencyMhz / 1000).toFixed(1))
                    : Translation.tr("What this machine is doing")
            }
            // The processor over the last minute (Stats' and iStat's way): the figure large, its average beside it in
            // grey, one line in the accent over its own glow, the average dashed. Red only past its warning.
            Item {
                id: chart
                readonly property var history: Array.from(ResourceUsage.cpuUsageHistory ?? [])
                readonly property real now: Math.round(ResourceUsage.cpuUsage * 100)
                readonly property real average: chart.history.length > 0 ? chart.history.reduce((a, b) => a + b, 0) / chart.history.length : 0
                readonly property color ink: ResourceUsage.cpuUsage >= 0.85 ? IrisStyle.danger : IrisStyle.accent
                Layout.fillWidth: true
                implicitHeight: chartHead.implicitHeight + (chart.history.length > 2 ? Math.round(68 * root.d) : 0)
                RowLayout {
                    id: chartHead
                    width: parent.width
                    spacing: 10 * root.d
                    IrisNumber {
                        Layout.alignment: Qt.AlignBaseline
                        text: chart.now + "%"
                        pixelSize: IrisStyle.typeTitleLarge * 1.35
                        weight: IrisStyle.figureWeight
                    }
                    IrisText {
                        Layout.alignment: Qt.AlignBaseline
                        text: Translation.tr("Processor")
                        color: IrisStyle.textSecondary
                        font.pixelSize: IrisStyle.typeMeta
                        font.weight: IrisStyle.weight(Font.Medium)
                    }
                    Item { Layout.fillWidth: true }
                    Tabular {
                        Layout.alignment: Qt.AlignBaseline
                        visible: chart.history.length > 2
                        text: Translation.tr("avg %1%").arg(Math.round(chart.average * 100))
                        color: IrisStyle.textTertiary
                        font.pixelSize: IrisStyle.typeFootnote
                        font.weight: IrisStyle.weight(Font.Medium)
                    }
                }
                Shape {
                    id: line
                    visible: chart.history.length > 2
                    anchors.top: chartHead.bottom
                    anchors.topMargin: 6 * root.d
                    width: parent.width
                    height: Math.max(0, parent.height - chartHead.height - 6 * root.d)
                    preferredRendererType: Shape.CurveRenderer
                    function px(i: int): real { return i / Math.max(1, chart.history.length - 1) * line.width }
                    // Scaled to the minute's own peak (never under a quarter), so a quiet machine still draws its shape.
                    readonly property real ceiling: Math.max(0.25, Math.min(1, Math.max(...chart.history, 0) * 1.3))
                    function py(v: real): real { return line.height * (1 - Math.max(0, Math.min(1, v / line.ceiling))) * 0.92 + 2 }
                    readonly property string trace: {
                        let d = ""
                        for (let i = 0; i < chart.history.length; i++)
                            d += (i === 0 ? "M " : " L ") + line.px(i) + " " + line.py(chart.history[i])
                        return d
                    }
                    ShapePath {
                        strokeColor: "transparent"
                        fillGradient: LinearGradient {
                            x1: 0; y1: 0; x2: 0; y2: line.height
                            GradientStop { position: 0; color: IrisStyle.trackOf(chart.ink) }
                            GradientStop { position: 1; color: ColorUtils.applyAlpha(chart.ink, 0) } // iris-literal: the glow fades to nothing in its own hue
                        }
                        PathSvg { path: line.trace.length > 0 ? line.trace + " L " + line.width + " " + line.height + " L 0 " + line.height + " Z" : "" }
                    }
                    ShapePath {
                        strokeColor: IrisStyle.textTertiary
                        strokeWidth: Math.max(1, root.d)
                        strokeStyle: ShapePath.DashLine
                        dashPattern: [2, 4]
                        fillColor: "transparent"
                        PathMove { x: 0; y: line.py(chart.average) }
                        PathLine { x: line.width; y: line.py(chart.average) }
                    }
                    ShapePath {
                        strokeColor: chart.ink
                        strokeWidth: Math.max(2, 2 * root.d)
                        fillColor: "transparent"
                        joinStyle: ShapePath.RoundJoin
                        capStyle: ShapePath.RoundCap
                        PathSvg { path: line.trace }
                    }
                }
            }
            ColumnLayout {
                id: meters
                readonly property bool gpu: ResourceUsage.gpuPollingAllowed && ResourceUsage.gpuDevicePath.length > 0
                readonly property var vitals: [
                    { label: Translation.tr("Memory"), glyph: "memory_alt", level: ResourceUsage.memoryUsedPercentage, value: Math.round(ResourceUsage.memoryUsedPercentage * 100), unit: "%",
                        detail: ResourceUsage.kbToGbString(ResourceUsage.memoryUsed) + " / " + ResourceUsage.maxAvailableMemoryString, warn: 0.85 },
                    { label: Translation.tr("Heat"), glyph: "device_thermostat", level: ResourceUsage.tempPercentage, value: ResourceUsage.maxTemp, unit: "°C",
                        detail: Translation.tr("Warns at %1°").arg(ResourceUsage.tempWarningThreshold), warn: ResourceUsage.tempWarningThreshold / 100 },
                    { label: Translation.tr("Disk"), glyph: "hard_drive", level: ResourceUsage.diskUsedPercentage, value: Math.round(ResourceUsage.diskUsedPercentage * 100), unit: "%",
                        detail: Translation.tr("%1 GB free").arg(Math.round((ResourceUsage.diskTotal - ResourceUsage.diskUsed) / 1e9)), warn: 0.9 },
                    meters.gpu
                        ? { label: Translation.tr("Graphics"), glyph: "developer_board", level: ResourceUsage.gpuUsage, value: Math.round(ResourceUsage.gpuUsage * 100), unit: "%",
                            detail: ResourceUsage.gpuTemp > 0 ? ResourceUsage.gpuTemp + "°C" : "", warn: 0.9 }
                        : { label: Translation.tr("Swap"), glyph: "swap_horiz", level: ResourceUsage.swapUsedPercentage, value: Math.round(ResourceUsage.swapUsedPercentage * 100), unit: "%",
                            detail: ResourceUsage.kbToGbString(ResourceUsage.swapUsed) + " / " + ResourceUsage.maxAvailableSwapString, warn: 0.85 }
                ]
                Layout.fillWidth: true
                spacing: 0
                Repeater {
                    model: meters.vitals
                    ColumnLayout {
                        id: meter
                        required property var modelData
                        required property int index
                        readonly property color ink: meter.modelData.level >= meter.modelData.warn ? IrisStyle.danger : IrisStyle.accent
                        Layout.fillWidth: true
                        spacing: 0
                        IrisHairline {
                            visible: meter.index > 0
                            Layout.fillWidth: true
                        }
                        RowLayout {
                            Layout.fillWidth: true
                            Layout.topMargin: IrisStyle.spaceSmall
                            Layout.bottomMargin: IrisStyle.spaceSmall
                            spacing: IrisStyle.spaceSmall
                            MaterialSymbol {
                                text: meter.modelData.glyph
                                color: meter.ink
                                iconSize: IrisStyle.typeTitle
                            }
                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 0
                                IrisText {
                                    Layout.fillWidth: true
                                    text: meter.modelData.label
                                    font.pixelSize: IrisStyle.typeLabel
                                    elide: Text.ElideRight
                                }
                                IrisText {
                                    Layout.fillWidth: true
                                    visible: text.length > 0
                                    text: meter.modelData.detail
                                    color: IrisStyle.textSecondary
                                    font.pixelSize: IrisStyle.typeFootnote
                                    elide: Text.ElideRight
                                }
                            }
                            IrisNumber {
                                text: meter.modelData.value + meter.modelData.unit
                                pixelSize: IrisStyle.typeTitle
                                weight: IrisStyle.figureWeight
                                color: meter.modelData.level >= meter.modelData.warn ? IrisStyle.danger : IrisStyle.text
                            }
                        }
                    }
                }
            }
        }
    }
    Component {
        id: workspacesCard
        ColumnLayout {
            id: workspaceBody
            readonly property var workspaces: (NiriService.allWorkspaces ?? [])
                .filter(ws => ws.output === root.screenName && !MinimizedWindows.isStashWorkspace(ws.id))
                .slice().sort((a, b) => Number(a.idx ?? 0) - Number(b.idx ?? 0))
            readonly property var windows: (NiriService.windows ?? [])
                .filter(window => workspaceBody.workspaces.some(ws => ws.id === window.workspace_id))
            spacing: 10 * root.d
            CardHeader {
                glyph: "grid_view"
                tint: IrisStyle.identity.purple
                title: Translation.tr("Workspaces")
                detail: Translation.tr("%1 workspaces · %2 windows").arg(workspaceBody.workspaces.length).arg(workspaceBody.windows.length)
                IrisIconButton {
                    materialIcon: "space_dashboard"
                    Accessible.name: Translation.tr("Open overview")
                    onClicked: { root.close(); NiriService.toggleOverview() }
                }
            }
            Repeater {
                model: workspaceBody.workspaces
                RowLayout {
                    id: workspaceRow
                    required property var modelData
                    Layout.fillWidth: true
                    spacing: 8 * root.d
                    Rectangle {
                        Layout.preferredWidth: Math.round(44 * root.d)
                        Layout.preferredHeight: Layout.preferredWidth
                        radius: IrisStyle.tileRadius(width)
                        color: workspaceRow.modelData.is_active ? IrisStyle.tintFill(IrisStyle.accent) : IrisStyle.fillQuiet
                        IrisText {
                            anchors.centerIn: parent
                            text: workspaceRow.modelData.idx ?? "–"
                            color: workspaceRow.modelData.is_active ? IrisStyle.accent : IrisStyle.text
                            font.family: IrisStyle.fontNumbers
                            font.features: ({ "tnum": 1 })
                            font.pixelSize: IrisStyle.typeBody
                            font.weight: IrisStyle.weight(Font.Bold)
                        }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                root.close()
                                NiriService.switchToWorkspaceById(workspaceRow.modelData.id)
                            }
                        }
                    }
                    IrisColumnStrip {
                        Layout.fillWidth: true
                        Layout.preferredHeight: Math.round(44 * root.d)
                        workspaceId: workspaceRow.modelData.id
                        windows: workspaceBody.windows
                        outputName: root.screenName
                        active: workspaceRow.modelData.is_active ?? false
                        onWindowActivated: windowId => { root.close(); NiriService.focusWindow(windowId) }
                    }
                }
            }
        }
    }
    Component {
        id: updatesCard
        ColumnLayout {
            spacing: 10 * root.d
            CardHeader {
                glyph: Updates.count > 0 ? "deployed_code_update" : "task_alt"
                tint: Updates.count > 0 ? IrisStyle.secondaryAccent : IrisStyle.identity.green
                title: Translation.tr("Updates")
                detail: Updates.count > 0
                    ? Translation.tr("%1 packages waiting").arg(Updates.count)
                    : Translation.tr("Everything is up to date")
                IrisIconButton {
                    materialIcon: "refresh"
                    Accessible.name: Translation.tr("Check again")
                    onClicked: Updates.refresh()
                }
            }
            IrisNumber {
                Layout.alignment: Qt.AlignHCenter
                text: Updates.count
                // The card's own figure: the hero size, in the highlight only while something waits.
                pixelSize: IrisStyle.typeHero
                weight: IrisStyle.figureWeight
                color: Updates.count > 0 ? IrisStyle.secondaryAccent : IrisStyle.text
            }
            IrisButton {
                Layout.fillWidth: true
                visible: Updates.count > 0
                text: Translation.tr("Update now")
                buttonRadius: root.plateRadius
                implicitHeight: Math.round(38 * root.d)
                onClicked: {
                    root.close()
                    PackageSearch.runConfiguredUpdate()
                }
            }
        }
    }
    Component {
        id: vpnCard
        ColumnLayout {
            id: vpn
            spacing: 8 * root.d
            Component.onCompleted: Vpn.keepAlive()
            Component.onDestruction: Vpn.releaseKeepAlive()
            // Hides addresses and the account for a screenshot; the values still copy whole.
            property bool masked: true
            property bool copied: false
            // A window the card hands off to (a file chooser, NetworkManager's editor, a terminal) opens with the card gone.
            Connections {
                target: Vpn
                function onHandOff(): void { IrisState.bubbleCard = null }
            }
            Timer { id: copiedTimer; interval: 1400; onTriggered: vpn.copied = false }
            function copy(value: string): void {
                Quickshell.clipboardText = value
                vpn.copied = true
                copiedTimer.restart()
            }
            function hide(value: string): string {
                if (!vpn.masked || value.length === 0) return value
                if (/^\d+\.\d+\.\d+\.\d+/.test(value)) return value.replace(/^(\d+\.\d+)\.\d+\.\d+/, "$1.•••.•••")
                if (value.includes("@")) return value.slice(0, 2) + "•••" + value.slice(value.indexOf("@"))
                if (value.includes(":")) return value.split(":")[0] + ":••••:••••"
                return value.split(".")[0] + ".•••"
            }
            function rate(bytes: real): string {
                return bytes >= 1048576 ? (bytes / 1048576).toFixed(1) + " MB/s"
                    : bytes >= 1024 ? (bytes / 1024).toFixed(1) + " KB/s" : Math.round(bytes) + " B/s"
            }
            function traffic(dev: string): string {
                const r = Vpn.rates[dev]
                return r ? "↓ " + vpn.rate(r.down) + "   ↑ " + vpn.rate(r.up) : ""
            }
            CardHeader {
                glyph: Vpn.connected ? "vpn_lock" : "vpn_key_off"
                tint: Vpn.connected ? IrisStyle.identity.green : IrisStyle.muted
                title: Translation.tr("VPN")
                detail: vpn.copied ? Translation.tr("Copied")
                    : Vpn.busy ? Translation.tr("Working…")
                    : Vpn.connected ? Translation.tr("On through %1").arg(Vpn.activeName)
                    : Translation.tr("Not connected")
                IrisIconButton {
                    visible: Vpn.details
                    materialIcon: vpn.masked ? "visibility_off" : "visibility"
                    selected: vpn.masked
                    Accessible.name: vpn.masked ? Translation.tr("Show addresses") : Translation.tr("Hide addresses")
                    onClicked: vpn.masked = !vpn.masked
                }
                IrisIconButton {
                    materialIcon: "info"
                    selected: Vpn.details
                    Accessible.name: Vpn.details ? Translation.tr("Hide details") : Translation.tr("Show details")
                    onClicked: Vpn.setDetails(!Vpn.details)
                }
                IrisIconButton {
                    materialIcon: "refresh"
                    Accessible.name: Translation.tr("Check again")
                    onClicked: Vpn.refresh()
                }
            }
            IrisText {
                Layout.fillWidth: true
                visible: Vpn.profiles.length === 0
                text: Vpn.available
                    ? Translation.tr("OpenVPN and WireGuard profiles you add in NetworkManager show up here too.")
                    : Translation.tr("No VPN yet. Import the .conf or .ovpn file your provider gives you, or install Tailscale.")
                color: IrisStyle.textSecondary
                wrapMode: Text.WordWrap
                font.pixelSize: IrisStyle.typeMeta
            }
            VpnRow {
                Layout.fillWidth: true
                visible: Vpn.tailscaleInstalled
                label: "Tailscale"
                connection: "tailscale"
                detail: Vpn.tailscaleUp ? vpn.hide(Vpn.tailscaleAddress)
                    : Vpn.tailscaleSignedOut ? Translation.tr("Signed out") : Translation.tr("Off")
                on: Vpn.tailscaleUp
                onToggled: Vpn.choose("tailscale")
            }
            IrisButton {
                Layout.fillWidth: true
                visible: Vpn.tailscaleSignedOut
                enabled: !Vpn.signingIn
                emphasized: true
                text: Vpn.signingIn ? Translation.tr("Finish in your browser…") : Translation.tr("Sign in to Tailscale")
                buttonRadius: root.plateRadius
                implicitHeight: Math.round(34 * root.d)
                onClicked: Vpn.signInTailscale()
            }
            VpnFacts {
                Layout.fillWidth: true
                visible: Vpn.details && Vpn.tailscaleInstalled && Vpn.tailscaleAddress.length > 0
                VpnFact { Layout.fillWidth: true; label: Translation.tr("IPv4"); value: Vpn.tailscaleAddress; shown: vpn.hide(value); onCopy: value => vpn.copy(value) }
                VpnFact { Layout.fillWidth: true; label: Translation.tr("IPv6"); value: Vpn.tailscaleAddress6; shown: vpn.hide(value); onCopy: value => vpn.copy(value) }
                VpnFact { Layout.fillWidth: true; label: Translation.tr("Name"); value: Vpn.tailscaleDns; shown: vpn.hide(value); onCopy: value => vpn.copy(value) }
                VpnFact { Layout.fillWidth: true; label: Translation.tr("Account"); value: Vpn.tailscaleAccount; shown: vpn.hide(value); onCopy: value => vpn.copy(value) }
                VpnFact { Layout.fillWidth: true; label: Translation.tr("Exit node"); value: Vpn.tailscaleExitName.length > 0 ? Vpn.tailscaleExitName : Translation.tr("None, direct"); onCopy: value => vpn.copy(value) }
                VpnFact { Layout.fillWidth: true; label: Translation.tr("Traffic"); value: Vpn.tailscaleUp ? vpn.traffic("tailscale0") : ""; onCopy: value => vpn.copy(value) }
            }
            ColumnLayout {
                Layout.fillWidth: true
                visible: Vpn.details && Vpn.tailscaleDevices.length > 0
                spacing: Math.round(2 * root.d)
                IrisText {
                    Layout.leftMargin: Math.round(4 * root.d)
                    Layout.topMargin: Math.round(4 * root.d)
                    text: Translation.tr("Devices · %1 of %2 online").arg(Vpn.tailscaleOnline).arg(Vpn.tailscaleDevices.length)
                    color: IrisStyle.muted
                    font.pixelSize: IrisStyle.typeFootnote
                    font.weight: IrisStyle.weight(Font.Medium)
                }
                Repeater {
                    model: Vpn.tailscaleDevices.slice(0, 6)
                    MouseArea {
                        id: device
                        required property var modelData
                        Layout.fillWidth: true
                        implicitHeight: Math.round(36 * root.d)
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: vpn.copy(device.modelData.address)
                        Accessible.role: Accessible.Button
                        Accessible.name: device.modelData.name
                        Rectangle {
                            anchors.fill: parent
                            radius: root.plateRadius
                            color: device.containsMouse ? IrisStyle.fillHover : ColorUtils.applyAlpha(IrisStyle.fillHover, 0)
                            Behavior on color { enabled: !Recolour.moving; ColorAnimation { duration: IrisStyle.duration(120); easing.type: IrisStyle.feedbackEasing } }
                        }
                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: Math.round(10 * root.d)
                            anchors.rightMargin: Math.round(8 * root.d)
                            spacing: Math.round(10 * root.d)
                            Rectangle {
                                implicitWidth: Math.round(8 * root.d)
                                implicitHeight: implicitWidth
                                radius: IrisStyle.capsule(width)
                                color: device.modelData.online ? IrisStyle.identity.green : IrisStyle.fillActive
                            }
                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 0
                                IrisText {
                                    Layout.fillWidth: true
                                    text: device.modelData.name
                                    elide: Text.ElideRight
                                    font.pixelSize: IrisStyle.typeLabel
                                    color: device.modelData.online ? IrisStyle.text : IrisStyle.textSecondary
                                }
                                IrisText {
                                    Layout.fillWidth: true
                                    text: [vpn.hide(device.modelData.address), device.modelData.os].filter(part => part.length > 0).join(" · ")
                                    elide: Text.ElideRight
                                    color: IrisStyle.muted
                                    font.pixelSize: IrisStyle.typeFootnote
                                    font.features: ({ "tnum": 1 })
                                }
                            }
                            IrisChip {
                                visible: Vpn.tailscaleUp && (device.modelData.exitOption || device.modelData.exitNode)
                                selected: device.modelData.exitNode
                                glyph: "logout"
                                label: device.modelData.exitNode ? Translation.tr("Exit node") : Translation.tr("Use as exit")
                                Accessible.name: device.modelData.exitNode ? Translation.tr("Stop using %1 as exit node").arg(device.modelData.name)
                                    : Translation.tr("Send traffic through %1").arg(device.modelData.name)
                                onClicked: Vpn.setExitNode(device.modelData.exitNode ? "" : device.modelData.address)
                            }
                        }
                    }
                }
                IrisText {
                    Layout.leftMargin: Math.round(10 * root.d)
                    visible: Vpn.tailscaleDevices.length > 6
                    text: Translation.tr("+%1 more").arg(Vpn.tailscaleDevices.length - 6)
                    color: IrisStyle.muted
                    font.pixelSize: IrisStyle.typeFootnote
                }
            }
            Repeater {
                model: Vpn.profiles
                ColumnLayout {
                    id: profile
                    required property var modelData
                    readonly property var facts: Vpn.profileDetails[profile.modelData.uuid] ?? null
                    Layout.fillWidth: true
                    spacing: Math.round(4 * root.d)
                    VpnRow {
                        Layout.fillWidth: true
                        label: profile.modelData.name
                        connection: profile.modelData.uuid
                        detail: profile.modelData.active && profile.facts?.address ? profile.modelData.type + " · " + vpn.hide(profile.facts.address) : profile.modelData.type
                        on: profile.modelData.active
                        onToggled: Vpn.choose(profile.modelData.uuid)
                    }
                    VpnFacts {
                        Layout.fillWidth: true
                        visible: Vpn.details && profile.modelData.active && profile.facts !== null
                        VpnFact { Layout.fillWidth: true; label: Translation.tr("Address"); value: profile.facts?.address ?? ""; shown: vpn.hide(value); onCopy: value => vpn.copy(value) }
                        VpnFact { Layout.fillWidth: true; label: Translation.tr("Gateway"); value: profile.facts?.gateway ?? ""; shown: vpn.hide(value); onCopy: value => vpn.copy(value) }
                        VpnFact { Layout.fillWidth: true; label: Translation.tr("DNS"); value: profile.facts?.dns ?? ""; shown: vpn.hide(value); onCopy: value => vpn.copy(value) }
                        VpnFact { Layout.fillWidth: true; label: Translation.tr("Interface"); value: profile.facts?.device ?? ""; onCopy: value => vpn.copy(value) }
                        VpnFact { Layout.fillWidth: true; label: Translation.tr("Traffic"); value: vpn.traffic(profile.facts?.device ?? ""); onCopy: value => vpn.copy(value) }
                    }
                    VpnFacts {
                        Layout.fillWidth: true
                        visible: Vpn.details
                        VpnFact {
                            Layout.fillWidth: true
                            label: Translation.tr("Connect automatically")
                            glyph: ""
                            value: profile.modelData.autoconnect ? Translation.tr("On") : Translation.tr("Off")
                            onCopy: Vpn.setAutoconnect(profile.modelData.uuid, !profile.modelData.autoconnect)
                        }
                        VpnFact {
                            Layout.fillWidth: true
                            visible: Vpn.canCreate
                            label: Translation.tr("Settings")
                            glyph: "open_in_new"
                            value: Vpn.hasEditor ? Translation.tr("NetworkManager") : "nmtui"
                            onCopy: Vpn.editProfile(profile.modelData.uuid)
                        }
                    }
                }
            }
            IrisText {
                Layout.fillWidth: true
                visible: Vpn.errorText.length > 0
                text: Vpn.errorText
                color: IrisStyle.danger
                wrapMode: Text.WordWrap
                maximumLineCount: 3
                elide: Text.ElideRight
                font.pixelSize: IrisStyle.typeMeta
            }
            IrisButton {
                Layout.fillWidth: true
                visible: Vpn.needsSecrets && Vpn.failed.length > 0
                text: Translation.tr("Type the password")
                buttonRadius: root.plateRadius
                implicitHeight: Math.round(34 * root.d)
                onClicked: Vpn.askSecrets(Vpn.failed)
            }
            IrisText {
                Layout.fillWidth: true
                visible: Vpn.hasNmcli && !Vpn.canCreate
                text: Vpn.missingEditorText
                color: IrisStyle.muted
                wrapMode: Text.WordWrap
                font.pixelSize: IrisStyle.typeMeta
            }
            IrisActionRow {
                Layout.fillWidth: true
                visible: Vpn.hasNmcli
                spacing: Math.round(6 * root.d)
                IrisButton {
                    Layout.fillWidth: true
                    visible: Vpn.canCreate
                    enabled: !Vpn.busy
                    text: Vpn.hasEditor ? Translation.tr("New WireGuard…") : Translation.tr("New VPN…")
                    buttonRadius: root.plateRadius
                    onClicked: Vpn.newProfile("wireguard")
                }
                IrisButton {
                    Layout.fillWidth: true
                    visible: Vpn.hasEditor && Vpn.hasVpnPlugins
                    enabled: !Vpn.busy
                    text: Translation.tr("Other VPN…")
                    buttonRadius: root.plateRadius
                    onClicked: Vpn.newProfile("vpn")
                }
                IrisButton {
                    Layout.fillWidth: true
                    enabled: !Vpn.busy
                    text: Translation.tr("Import a file…")
                    buttonRadius: root.plateRadius
                    onClicked: Vpn.chooseProfileFile()
                }
            }
            IrisButton {
                Layout.fillWidth: true
                visible: Vpn.needsTailscaleOperator
                enabled: !Vpn.busy
                text: Translation.tr("Let me control Tailscale")
                buttonRadius: root.plateRadius
                implicitHeight: Math.round(34 * root.d)
                onClicked: Vpn.fixTailscaleOperator()
            }
        }
    }
    Component {
        id: shellUpdateCard
        ColumnLayout {
            id: updateCard
            readonly property bool dotted: IrisStyle.lookOf(updateCard) === "nothing"
            spacing: 10 * root.d
            CardHeader {
                glyph: "rocket_launch"
                tint: IrisStyle.secondaryAccent
                title: ShellUpdates.remoteVersion.length > 0
                    ? "Ryoku " + ShellUpdates.remoteVersion : Translation.tr("New Ryoku version")
                detail: ShellUpdates.repoDiverged
                    ? Translation.tr("Upstream history changed; your local work is kept")
                    : ShellUpdates.commitsBehind > 0
                        ? Translation.tr("%1 commits behind").arg(ShellUpdates.commitsBehind)
                        : Translation.tr("Ready to update")
            }
            IrisText {
                Layout.fillWidth: true
                visible: !ShellUpdates.isUpdating && ShellUpdates.trouble.length > 0
                text: ShellUpdates.trouble
                color: IrisStyle.danger
                wrapMode: Text.WordWrap
                font.pixelSize: IrisStyle.typeMeta
            }
            Item {
                Layout.fillWidth: true
                visible: !ShellUpdates.isUpdating && ShellUpdates.newsRows.length > 0
                implicitHeight: Math.min(newsList.implicitHeight, Math.round(280 * root.d))
                Flickable {
                    id: newsFlick
                    anchors.fill: parent
                    contentHeight: newsList.implicitHeight
                    boundsBehavior: Flickable.StopAtBounds
                    clip: true
                    ColumnLayout {
                        id: newsList
                        width: newsFlick.width
                        spacing: 0
                        Repeater {
                            model: ShellUpdates.newsRows
                            RowLayout {
                                id: newsRow
                                required property var modelData
                                required property int index
                                readonly property string row: newsRow.modelData.row
                                Layout.fillWidth: true
                                Layout.topMargin: newsRow.index === 0 ? 0 : Math.round((newsRow.row === "release" ? 16 : newsRow.row === "note" || newsRow.row === "summary" ? 4 : 10) * root.d)
                                spacing: IrisStyle.spaceSmall
                                IrisText {
                                    visible: newsRow.row === "note" && newsRow.modelData.columns
                                    Layout.preferredWidth: Math.round(62 * root.d)
                                    Layout.alignment: Qt.AlignTop
                                    text: newsRow.modelData.area ?? ""
                                    color: IrisStyle.subtext
                                    font.pixelSize: IrisStyle.typeMeta
                                    elide: Text.ElideRight
                                }
                                IrisText {
                                    readonly property bool names: newsRow.row !== "note" && newsRow.row !== "summary"
                                    Layout.fillWidth: true
                                    text: newsRow.modelData.text
                                    wrapMode: Text.WordWrap
                                    color: newsRow.row === "summary" ? IrisStyle.subtext : IrisStyle.text
                                    font.pixelSize: newsRow.row === "release" ? IrisStyle.typeHeadline : IrisStyle.typeMeta
                                    font.weight: IrisStyle.weight(names ? Font.DemiBold : Font.Normal)
                                }
                            }
                        }
                    }
                }
                IrisScrollEdge { anchors.fill: newsFlick; flick: newsFlick; blurs: false }
            }
            RowLayout {
                Layout.fillWidth: true
                visible: ShellUpdates.isUpdating
                spacing: IrisStyle.spaceSmall
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 0
                    IrisText {
                        Layout.fillWidth: true
                        text: ShellUpdates.updateStage
                        font.pixelSize: IrisStyle.typeLabel
                        elide: Text.ElideRight
                    }
                    IrisText {
                        Layout.fillWidth: true
                        visible: text.length > 0
                        text: ShellUpdates.updateDetail
                        color: IrisStyle.subtext
                        font.pixelSize: IrisStyle.typeFootnote
                        elide: Text.ElideMiddle
                    }
                }
                IrisNumber {
                    text: ShellUpdates.progressText
                    pixelSize: IrisStyle.typeTitleLarge
                    weight: IrisStyle.figureWeight
                    color: IrisStyle.text
                }
            }
            Item {
                Layout.fillWidth: true
                visible: ShellUpdates.isUpdating
                implicitHeight: Math.round((updateCard.dotted ? 5 : 3) * root.d)
                IrisDotStrip {
                    visible: updateCard.dotted
                    anchors.fill: parent
                    value: ShellUpdates.updateProgress
                    indeterminate: ShellUpdates.updateTotalSteps === 0
                }
                Rectangle {
                    visible: !updateCard.dotted
                    anchors.fill: parent
                    radius: height / 2
                    color: IrisStyle.fill
                    Rectangle {
                        height: parent.height
                        width: Math.round(parent.width * ShellUpdates.updateProgress)
                        radius: height / 2
                        color: IrisStyle.secondaryAccent
                        Behavior on width { NumberAnimation { duration: IrisStyle.morphDuration; easing.type: Easing.OutCubic } }
                    }
                }
            }
            RowLayout {
                Layout.fillWidth: true
                visible: !ShellUpdates.isUpdating
                spacing: IrisStyle.spaceSmall
                IrisButton {
                    Layout.fillWidth: true
                    quiet: true
                    text: Translation.tr("Not now")
                    buttonRadius: root.plateRadius
                    implicitHeight: Math.round(36 * root.d)
                    onClicked: { root.close(); ShellUpdates.dismiss() }
                }
                IrisButton {
                    Layout.fillWidth: true
                    visible: ShellUpdates.selfUpdateSupported
                    emphasized: true
                    text: ShellUpdates.actionLabel
                    buttonRadius: root.plateRadius
                    implicitHeight: Math.round(36 * root.d)
                    // Without a terminal this card is where the update is followed.
                    onClicked: { if (ShellUpdates.opensTerminal) root.close(); ShellUpdates.performUpdate() }
                }
            }
        }
    }
    Component {
        id: animeCard
        ColumnLayout {
            id: airing
            readonly property var shows: IrisPieces.animeUpcoming.slice(0,
                Math.max(3, Math.min(8, Number(Config.options?.iris?.anime?.shows ?? 5))))
            readonly property var next: IrisPieces.animeNext
            spacing: 8 * root.d
            Component.onCompleted: AnimeService.fetchTopAiring()
            CardHeader {
                glyph: IrisPieces.glyphOf("anime", "")
                tint: IrisStyle.identity.pink
                title: Translation.tr("Airing")
                detail: airing.next
                    ? Translation.tr("Ep %1 in %2").arg(airing.next.nextEpisode).arg(IrisPieces.animeWait(airing.next.airingAt))
                    : !Network.online ? Network.offlineReason
                    : AnimeService.lastError.length > 0 && !AnimeService.loading ? Translation.tr("AniList didn't answer (´・ω・`)")
                    : Translation.tr("Nothing scheduled yet")
                IrisIconButton {
                    enabled: Network.online
                    materialIcon: "refresh"
                    Accessible.name: Translation.tr("Check again")
                    onClicked: { AnimeService.invalidateTopCache(); AnimeService.fetchTopAiring() }
                }
            }
            Repeater {
                model: airing.shows
                MouseArea {
                    id: showRow
                    required property var modelData
                    readonly property bool followed: IrisPieces.animeFollows(showRow.modelData.id)
                    Layout.fillWidth: true
                    implicitHeight: Math.round(46 * root.d)
                    cursorShape: Qt.PointingHandCursor
                    hoverEnabled: true
                    Accessible.role: Accessible.CheckBox
                    Accessible.checked: showRow.followed
                    Accessible.name: Translation.tr("Follow %1").arg(showRow.modelData.title)
                    onClicked: IrisPieces.animeToggleFollow(showRow.modelData.id)
                    Rectangle {
                        anchors.fill: parent
                        radius: root.plateRadius
                        color: showRow.containsMouse ? IrisStyle.fillHover : "transparent"
                        Behavior on color { enabled: !Recolour.moving; ColorAnimation { duration: IrisStyle.duration(120); easing.type: IrisStyle.feedbackEasing } }
                    }
                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: Math.round(6 * root.d)
                        anchors.rightMargin: Math.round(8 * root.d)
                        spacing: 10 * root.d
                        ClippingRectangle {
                            implicitWidth: Math.round(28 * root.d)
                            implicitHeight: Math.round(38 * root.d)
                            radius: IrisStyle.tileRadius(width)
                            color: IrisStyle.fillQuiet
                            IrisImage {
                                anchors.fill: parent
                                source: typeof AnimeService.coverSource === "function" ? AnimeService.coverSource(String(showRow.modelData.imageSmall || showRow.modelData.image || "")) : ""
                            }
                        }
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 0
                            IrisText {
                                Layout.fillWidth: true
                                text: showRow.modelData.title
                                elide: Text.ElideRight
                                font.pixelSize: IrisStyle.typeLabel
                                font.weight: showRow.followed ? IrisStyle.weight(Font.DemiBold) : IrisStyle.weight(Font.Normal)
                            }
                            IrisText {
                                Layout.fillWidth: true
                                text: Translation.tr("Ep %1").arg(showRow.modelData.nextEpisode)
                                color: IrisStyle.muted
                                elide: Text.ElideRight
                                font.pixelSize: IrisStyle.typeFootnote
                            }
                        }
                        IrisText {
                            text: IrisPieces.animeWait(showRow.modelData.airingAt)
                            color: showRow.followed ? IrisStyle.identity.pink : IrisStyle.subtext
                            font.family: IrisStyle.fontNumbers
                            font.features: ({ "tnum": 1 })
                            font.pixelSize: IrisStyle.typeMeta
                            font.weight: IrisStyle.weight(Font.DemiBold)
                        }
                        MaterialSymbol {
                            opacity: showRow.followed ? 1 : showRow.containsMouse ? 0.5 : 0
                            text: "bookmark"
                            fill: showRow.followed ? 1 : 0
                            iconSize: Math.round(15 * root.d)
                            color: showRow.followed ? IrisStyle.identity.pink : IrisStyle.subtext
                            Behavior on opacity { NumberAnimation { duration: IrisStyle.duration(120); easing.type: IrisStyle.feedbackEasing } }
                        }
                    }
                }
            }
            IrisText {
                Layout.fillWidth: true
                visible: airing.shows.length > 0
                text: IrisPieces.animeFollowing.length > 0
                    ? Translation.tr("The bubble shows what you follow first")
                    : Translation.tr("Tap a show to follow it")
                color: IrisStyle.muted
                font.pixelSize: IrisStyle.typeMeta
                horizontalAlignment: Text.AlignHCenter
            }
        }
    }
    Component {
        id: watchingCard
        IrisWatchingCard {
            plateRadius: root.plateRadius
            onCloseRequested: root.close()
        }
    }
    Component {
        id: mediaCard
        Item {
            id: player
            ColorQuantizer {
                id: tintQuantizer
                source: MediaArtwork.displaySource
                depth: 2
                rescaleSize: 48
            }
            readonly property color tint: IrisStyle.artTintOf(tintQuantizer.colors)
            // The artwork is the card's material, edge to edge in its own contour; the player sits on it at the card's margin.
            readonly property real inset: Math.max(0, IrisStyle.cardPad - Math.round(14 * root.d))
            // Without artwork the card's own body is the material (solid, glass or blur, one silhouette when it joins the
            // Island): a lighter plate here was a second material, a seam against the Island and the frame.
            implicitHeight: card.implicitHeight + player.inset * 2
            Loader {
                id: artLoader
                anchors.fill: parent
                active: (Config.options?.iris?.player?.artworkBackground ?? true)
                    && MediaArtwork.displaySource.length > 0
                sourceComponent: Item {
                    IrisMediaBackdrop { anchors.fill: parent; source: MediaArtwork.displaySource; strength: 0.9 }
                    Rectangle {
                        anchors.fill: parent
                        gradient: Gradient {
                            orientation: Gradient.Horizontal
                            GradientStop { position: 0; color: IrisStyle.tintFill(player.tint) }
                            GradientStop { position: 1; color: "transparent" }
                        }
                    }
                }
            }
            IrisMediaCard {
                id: card
                bleed: card.contentPadding + player.inset
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: player.inset
                showBackground: false
                active: root.contentActive
                tint: player.tint
            }
        }
    }
}
