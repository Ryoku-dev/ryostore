pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Mpris
import Quickshell.Services.SystemTray
import Quickshell.Bluetooth
import Quickshell.Widgets
import inir
import inir.modules.common
import inir.modules.common.widgets
import inir.services
import inir.modules.nihil.style
import inir.modules.nihil.state
import "BarParts.js" as Parts

// The bar: a strip of glass along one edge in five zones. Each part (NiHiL's key, the
// workspaces, the windows, what plays, the tray, the status, the clock and the power key) stands in the zone Settings
// gives it, or nowhere. The zones never overlap: the windows give up room first, and the tray keeps a few icons out
// and shows the rest behind one key.
Item {
    id: bar

    required property string output
    required property var screen

    readonly property var panel: Config.options?.nihil?.panel
    readonly property bool vertical: NihilStyle.barVertical
    readonly property string edge: NihilStyle.barEdge
    readonly property var workspaces: CompositorService.isJay ? CompositorService.jayWorkspacesOnOutput(bar.output) : NihilState.workspacesOn(bar.output)
    readonly property int at: CompositorService.isJay ? bar.workspaces.findIndex(ws => ws.is_active) : NihilState.activeIndexOn(bar.output)
    readonly property var windows: CompositorService.isJay ? [] : NihilState.windowsOn(bar.workspaces[bar.at]?.id)
    function activateWorkspace(ws: var): bool {
        if (CompositorService.isJay)
            return CompositorService.activateJayWorkspaceOnOutput(bar.output, ws.id)
        return NiriService.switchToWorkspaceById(ws.id)
    }
    readonly property real key: NihilStyle.barThickness - NihilStyle.s(12)
    readonly property real gap: NihilStyle.s(10)
    // What the pointer rests on: { text, item }, shown by the stage as a hint beside the bar.
    property var hint: null
    readonly property alias glass: body
    // In the overview the bar may drop its glass and keep only its keys.
    property bool clear: false
    // "islands": each zone on a pane of its own, as long as what it holds, the screen showing between them.
    readonly property bool islands: String(bar.panel?.style ?? "float") === "islands"
    readonly property var islandRegions: bar.islandItems.map(island => island.region)
    readonly property var islandItems: [startIsland, midStartIsland, centerIsland, midEndIsland, endIsland]

    readonly property var order: Parts.arranged(bar.panel?.order)
    function placeOf(part: string): string {
        return Parts.placeOf(bar.panel?.parts?.[part], part)
    }
    function partsIn(zone: string): var { return bar.order.filter(part => bar.placeOf(part) === zone) }
    readonly property var startParts: bar.partsIn("start")
    readonly property var centerParts: bar.partsIn("center")
    readonly property string clickAction: bar.panel?.clickAction ?? "none"
    readonly property bool clickable: bar.clickAction !== "none"
    readonly property bool unread: (bar.panel?.unread ?? true) && Notifications.unread > 0
        && NihilState.availablePage("today") && !NihilState.todayOpen
    readonly property string unreadHost: ["notifications", "clock", "logo", "power"].find(part => bar.placeOf(part) !== "off") ?? ""
    Rectangle {
        visible: bar.unread && !bar.unreadHost
        anchors { top: parent.top; right: parent.right; margins: NihilStyle.s(4) }
        width: NihilStyle.s(6)
        height: width
        radius: width / 2
        color: NihilStyle.accent
    }
    function sidebar(side: string): void {
        if (side === "focus" && NihilState.availablePage("focus")) GlobalStates.toggleSidebarLeft(bar.output)
        if (side === "today" && NihilState.availablePage("today")) GlobalStates.toggleSidebarRight(bar.output)
    }
    MouseArea {
        anchors.fill: parent
        enabled: bar.clickable
        cursorShape: Qt.PointingHandCursor
        onClicked: mouse => {
            const first = bar.vertical ? mouse.y < height / 2 : mouse.x < width / 2
            bar.sidebar(bar.clickAction === "split" ? (first ? "focus" : "today") : bar.clickAction)
        }
    }
    readonly property var endParts: bar.partsIn("end")

    function openPart(which: string, item: Item, section: string): void {
        const at = item.mapToItem(null, item.width / 2, item.height / 2)
        NihilState.fromBar(which, bar.output, bar.vertical ? at.y : at.x, section)
    }
    function selected(which: string, section: string): bool {
        return NihilState.page === which && NihilState.askedOn === bar.output
            && (which !== "control" || NihilState.controlSection === section || !NihilState.separatePanels)
    }

    function tell(item: var, text: string, on: bool): void {
        if (on) bar.hint = { text, item }
        else if (bar.hint?.item === item) bar.hint = null
    }

    NGlass {
        blurArea: "bar"
        id: body
        anchors.fill: parent
        radius: NihilStyle.barFloats ? Math.min(NihilStyle.r(26), NihilStyle.barThickness / 2) : 0
        shadow: NihilStyle.barFloats ? 1 : 0
        followPointer: true
        opacity: bar.clear || bar.islands ? 0 : 1
        visible: opacity > 0.01
        Behavior on opacity { NumberAnimation { duration: NihilStyle.durationMedium } }
    }

    // One island: the pane under one zone's parts, from its packed end to its last part. A zone packs one spacing
    // past its last part (the filler's), which the island leaves out.
    component Island: NGlass {
        blurArea: "bar"
        id: island
        required property Item zone
        readonly property real inset: NihilStyle.s(6)
        readonly property real room: bar.vertical ? island.zone.height : island.zone.width
        readonly property real span: island.zone.parts.length === 0 ? 0 : island.room
        readonly property real from: bar.vertical ? island.zone.y : island.zone.x
        x: bar.vertical ? 0 : track.x + island.from - island.inset
        y: bar.vertical ? track.y + island.from - island.inset : 0
        width: bar.vertical ? bar.width : island.span + island.inset * 2
        height: bar.vertical ? island.span + island.inset * 2 : bar.height
        radius: Math.min(NihilStyle.r(26), NihilStyle.barThickness / 2)
        followPointer: true
        opacity: bar.islands && !bar.clear && island.zone.visible && island.span > 0 ? 1 : 0
        visible: opacity > 0.01
        Behavior on opacity { NumberAnimation { duration: NihilStyle.durationMedium } }
        Behavior on x { enabled: island.visible; NumberAnimation { duration: NihilStyle.durationMedium; easing.type: Easing.OutCubic } }
        Behavior on y { enabled: island.visible; NumberAnimation { duration: NihilStyle.durationMedium; easing.type: Easing.OutCubic } }
        Behavior on width { enabled: island.visible; NumberAnimation { duration: NihilStyle.durationMedium; easing.type: Easing.OutCubic } }
        Behavior on height { enabled: island.visible; NumberAnimation { duration: NihilStyle.durationMedium; easing.type: Easing.OutCubic } }
    }
    Island { id: startIsland; zone: start }
    Island { id: midStartIsland; zone: midStart }
    Island { id: centerIsland; zone: center }
    Island { id: midEndIsland; zone: midEnd }
    Island { id: endIsland; zone: end }

    // A round key: quiet glass, a brighter plate under the pointer, solid accent when on.
    component BarKey: MouseArea {
        id: k
        property string glyph: ""
        property string part: ""
        readonly property string chosen: k.part ? String(bar.panel?.icons?.[k.part] ?? "") : ""
        readonly property bool custom: k.chosen.length > 0
        property string name: ""
        property bool highlighted: false
        readonly property color foreground: k.highlighted ? NihilStyle.accentText : NihilStyle.text
        default property alias inner: holder.data
        implicitWidth: bar.key
        implicitHeight: bar.key
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
        Accessible.role: Accessible.Button
        Accessible.name: k.name
        onContainsMouseChanged: bar.tell(k, k.name, k.containsMouse)
        Rectangle {
            anchors.fill: parent
            radius: Math.min(width, height) / 2
            color: k.highlighted ? NihilStyle.accent : k.pressed ? NihilStyle.fillPressed : k.containsMouse ? NihilStyle.fillHover : "transparent"
            scale: k.pressed ? 0.94 : 1
            Behavior on color { ColorAnimation { duration: NihilStyle.durationShort } }
            Behavior on scale { NumberAnimation { duration: NihilStyle.durationShort; easing.type: Easing.OutCubic } }
        }
        NIcon {
            anchors.centerIn: parent
            visible: k.chosen !== "distro" && (k.custom || k.glyph.length > 0)
            text: k.chosen || k.glyph
            size: NihilStyle.s(19)
            color: k.foreground
        }
        Loader {
            anchors.centerIn: parent
            active: k.chosen === "distro"
            sourceComponent: DistributionMark { size: NihilStyle.s(21); ink: k.foreground }
        }
        Item { id: holder; anchors.fill: parent; visible: !k.custom }
        Rectangle {
            visible: bar.unread && k.part.length > 0 && k.part === bar.unreadHost
            // On the glyph's shoulder; the clock has none, so on its corner.
            x: k.part === "clock" ? parent.width - width - NihilStyle.s(3) : Math.round(parent.width / 2) + NihilStyle.s(4)
            y: k.part === "clock" ? NihilStyle.s(3) : Math.round(parent.height / 2) - NihilStyle.s(11)
            width: NihilStyle.s(6)
            height: width
            radius: width / 2
            color: k.highlighted ? NihilStyle.accentText : NihilStyle.accent
        }
    }

    // A hairline that parts two groups.
    component Parting: Rectangle {
        implicitWidth: bar.vertical ? NihilStyle.s(18) : 1
        implicitHeight: bar.vertical ? 1 : NihilStyle.s(18)
        color: NihilStyle.border
    }

    // One zone: its parts packed towards its own end of the bar.
    component Zone: GridLayout {
        id: zone
        property var parts: []
        required property int slotIndex
        readonly property int springs: zone.parts.filter(id => id.startsWith("spacer")).length
        readonly property real natural: bar.vertical ? implicitHeight : implicitWidth
        readonly property var placement: track.runs[slotIndex]
        x: bar.vertical ? 0 : zone.placement.pos
        y: bar.vertical ? zone.placement.pos : 0
        width: bar.vertical ? track.width : zone.placement.size
        height: bar.vertical ? zone.placement.size : track.height
        clip: zone.placement.size < zone.natural
        flow: bar.vertical ? GridLayout.TopToBottom : GridLayout.LeftToRight
        rows: bar.vertical ? -1 : 1
        columns: bar.vertical ? 1 : -1
        rowSpacing: NihilStyle.s(4)
        columnSpacing: NihilStyle.s(4)
        Repeater {
            model: zone.parts
            Loader {
                id: slot
                required property string modelData
                readonly property bool spring: slot.modelData.startsWith("spacer")
                readonly property bool windowsPart: slot.modelData === "windows"
                Layout.alignment: Qt.AlignCenter
                // The windows take what room is left and no more than they need.
                Layout.fillWidth: (slot.windowsPart || slot.spring) && !bar.vertical
                Layout.fillHeight: (slot.windowsPart || slot.spring) && bar.vertical
                Layout.minimumWidth: slot.windowsPart && !bar.vertical ? 0 : -1
                Layout.minimumHeight: slot.windowsPart && bar.vertical ? 0 : -1
                Layout.maximumWidth: slot.windowsPart && !bar.vertical ? slot.implicitWidth : Number.POSITIVE_INFINITY
                Layout.maximumHeight: slot.windowsPart && bar.vertical ? slot.implicitHeight : Number.POSITIVE_INFINITY
                visible: slot.modelData === "weather" ? Weather.enabled
                    : slot.modelData === "update" ? ShellUpdates.showUpdate || ShellUpdates.isUpdating
                    : slot.modelData === "notifications" ? NihilState.availablePage("today")
                    : slot.modelData === "media" ? (!!MprisController.activePlayer || NihilState.separatePanels) && (Config.options?.nihil?.modules?.media ?? true)
                    : slot.modelData === "focus" ? (Config.options?.nihil?.modules?.focus ?? true)
                    : slot.modelData === "calculator" ? (Config.options?.nihil?.modules?.calculator ?? true)
                    : slot.modelData === "clipboard" ? (Config.options?.enabledPanels ?? []).includes("nClipboard")
                    : slot.modelData === "wallpapers" ? (Config.options?.enabledPanels ?? []).includes("nWallpapers") : true
                sourceComponent: slot.spring ? spacerPart : ({ weather: weatherPart, notifications: notificationsPart, logo: logoPart, workspaces: workspacesPart, windows: windowsPart, media: mediaPart,
                                    tray: trayPart, update: updatePart, status: statusPart, clock: clockPart, power: powerPart, focus: focusPart, calculator: calculatorPart, clipboard: clipboardPart, wallpapers: wallpapersPart })[slot.modelData] ?? null
            }
        }
    }

    Item {
        id: track
        anchors.fill: parent
        anchors.margins: NihilStyle.s(6)
        readonly property real length: bar.vertical ? track.height : track.width
        readonly property var zones: [start, midStart, center, midEnd, end]
        readonly property var runs: BarGeometry.arrange(track.length, track.zones.map(zone => zone.natural),
            track.zones.map(zone => zone.springs), bar.islands ? NihilStyle.s(18) : bar.gap)
        Zone { id: start; slotIndex: 0; parts: bar.startParts }
        Zone { id: midStart; slotIndex: 1; parts: bar.partsIn("centerLeft") }
        Zone { id: center; slotIndex: 2; parts: bar.centerParts }
        Zone { id: midEnd; slotIndex: 3; parts: bar.partsIn("centerRight") }
        Zone { id: end; slotIndex: 4; parts: bar.endParts }
    }

    Component {
        id: spacerPart
        Item { implicitWidth: NihilStyle.s(4); implicitHeight: implicitWidth }
    }
    Component {
        id: weatherPart
        BarKey {
            id: weatherKey
            part: "weather"
            name: [Weather.showVisibleCity ? Weather.visibleCity : "", Weather.data?.temp, Weather.data?.description].filter(Boolean).join(" · ") || Translation.tr("Weather")
            readonly property string sky: Icons.getWeatherIcon(Weather.data?.wCode ?? "113", Weather.isNightNow()) || "cloud"
            readonly property string degrees: String(Weather.data?.temp ?? "")
            readonly property bool wide: !bar.vertical && !weatherKey.custom && weatherKey.degrees.length > 0
            glyph: weatherKey.wide ? "" : weatherKey.sky
            implicitWidth: weatherKey.wide ? reading.implicitWidth + NihilStyle.s(20) : bar.key
            highlighted: bar.selected("weather", "")
            onClicked: bar.openPart("weather", weatherKey, "")
            Row {
                id: reading
                anchors.centerIn: parent
                visible: weatherKey.wide
                spacing: NihilStyle.s(7)
                NIcon {
                    anchors.verticalCenter: parent.verticalCenter
                    text: weatherKey.sky
                    size: NihilStyle.s(17)
                    color: weatherKey.foreground
                }
                NText {
                    anchors.verticalCenter: parent.verticalCenter
                    text: weatherKey.degrees
                    figures: true
                    color: weatherKey.foreground
                }
            }
        }
    }
    Component {
        id: notificationsPart
        BarKey {
            part: "notifications"
            name: Translation.tr("Notifications")
            glyph: Notifications.silent ? "bell_off" : "bell"
            highlighted: bar.selected("today", "")
            onClicked: bar.sidebar("today")
        }
    }

    Component {
        id: logoPart
        BarKey {
            id: logoKey
            part: "logo"
            name: Translation.tr("Dashboard")
            highlighted: NihilState.dashboardOpen && !NihilState.individual && NihilState.askedOn === bar.output
            onClicked: mouse => {
                if (mouse.button === Qt.RightButton) NihilState.toggleOverview("windows")
                else bar.openPart("dashboard", logoKey, "")
            }
            NLogo {
                anchors.centerIn: parent
                size: NihilStyle.s(22)
                ink: logoKey.highlighted ? NihilStyle.accentText : "transparent"
            }
        }
    }

    // The workspaces: as dots (the one on show a long light, those holding windows brighter) or as numbers.
    Component {
        id: workspacesPart
        GridLayout {
            id: spaces
            readonly property bool numbers: (bar.panel?.workspaceStyle ?? "dots") === "numbers"
            flow: bar.vertical ? GridLayout.TopToBottom : GridLayout.LeftToRight
            rows: bar.vertical ? -1 : 1
            columns: bar.vertical ? 1 : -1
            rowSpacing: spaces.numbers ? NihilStyle.s(2) : 0
            columnSpacing: spaces.numbers ? NihilStyle.s(2) : 0
            Repeater {
                model: bar.workspaces
                MouseArea {
                    id: space
                    required property var modelData
                    required property int index
                    readonly property bool active: space.index === bar.at
                    readonly property int count: CompositorService.isJay
                        ? (CompositorService.jayWorkspaceWindows(bar.output, space.modelData.id)?.length ?? 0)
                        : NihilState.windowsOn(space.modelData.id).length
                    readonly property real across: spaces.numbers ? NihilStyle.s(30) : space.active ? NihilStyle.s(40) : NihilStyle.s(18)
                    Layout.alignment: Qt.AlignCenter
                    implicitWidth: bar.vertical ? bar.key : space.across
                    implicitHeight: bar.vertical ? space.across : bar.key
                    hoverEnabled: true
                    cursorShape: CompositorService.isJay && !space.modelData.canActivate ? Qt.ArrowCursor : Qt.PointingHandCursor
                    Accessible.role: Accessible.Button
                    Accessible.name: Translation.tr("Workspace %1").arg(space.index + 1)
                    onContainsMouseChanged: bar.tell(space, space.count > 0
                        ? Translation.tr("Workspace %1 · %2 windows").arg(space.index + 1).arg(space.count)
                        : Translation.tr("Workspace %1").arg(space.index + 1), space.containsMouse)
                    onClicked: bar.activateWorkspace(space.modelData)
                    Behavior on implicitHeight { NumberAnimation { duration: NihilStyle.durationMedium; easing.type: Easing.OutCubic } }
                    Behavior on implicitWidth { NumberAnimation { duration: NihilStyle.durationMedium; easing.type: Easing.OutCubic } }
                    Rectangle {
                        anchors.centerIn: parent
                        readonly property real thin: spaces.numbers ? NihilStyle.s(26)
                            : space.active ? NihilStyle.s(6) : space.containsMouse ? NihilStyle.s(8) : space.count > 0 ? NihilStyle.s(6) : NihilStyle.s(5)
                        readonly property real long_: spaces.numbers ? NihilStyle.s(26) : space.active ? NihilStyle.s(28) : thin
                        width: bar.vertical ? thin : long_
                        height: bar.vertical ? long_ : thin
                        radius: Math.min(width, height) / 2
                        color: space.active ? NihilStyle.accent
                            : spaces.numbers ? (space.containsMouse ? NihilStyle.fillHover : "transparent")
                            : Qt.alpha(NihilStyle.text, space.containsMouse ? 0.9 : space.count > 0 ? 0.66 : 0.26)
                        Behavior on width { NumberAnimation { duration: NihilStyle.durationMedium; easing.type: Easing.OutCubic } }
                        Behavior on height { NumberAnimation { duration: NihilStyle.durationMedium; easing.type: Easing.OutCubic } }
                        Behavior on color { ColorAnimation { duration: NihilStyle.durationShort } }
                        NText {
                            anchors.centerIn: parent
                            visible: spaces.numbers
                            text: String(space.index + 1)
                            figures: true
                            font.pixelSize: NihilStyle.textSmall
                            font.weight: space.active ? Font.DemiBold : Font.Medium
                            color: space.active ? NihilStyle.accentText : space.count > 0 ? NihilStyle.text : NihilStyle.textTertiary
                        }
                    }
                }
            }
            WheelHandler {
                acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                onWheel: event => NihilState.stepWorkspace(bar.output, event.angleDelta.y > 0 ? -1 : 1)
            }
        }
    }

    // The windows of the workspace on show, as many as fit: the focused one sits on a plate, marked on the outer side.
    Component {
        id: windowsPart
        Item {
            id: list
            readonly property real step: bar.key + NihilStyle.s(2)
            readonly property real lead: NihilStyle.s(10)
            readonly property int wanted: Math.min(bar.windows.length, bar.panel?.windowsMax ?? 8)
            readonly property real room: bar.vertical ? list.height : list.width
            readonly property int fits: Math.max(0, Math.min(list.wanted, Math.floor((list.room - list.lead) / list.step)))
            visible: list.wanted > 0
            implicitWidth: bar.vertical ? bar.key : list.lead + list.wanted * list.step
            implicitHeight: bar.vertical ? list.lead + list.wanted * list.step : bar.key
            Parting {
                x: bar.vertical ? (parent.width - width) / 2 : NihilStyle.s(4)
                y: bar.vertical ? NihilStyle.s(4) : (parent.height - height) / 2
            }
            Grid {
                x: bar.vertical ? 0 : list.lead
                y: bar.vertical ? list.lead : 0
                columns: bar.vertical ? 1 : -1
                rows: bar.vertical ? -1 : 1
                spacing: NihilStyle.s(2)
                Repeater {
                    model: bar.windows.slice(0, list.fits)
                    BarKey {
                        id: win
                        required property var modelData
                        name: (AppSearch.lookupDesktopEntry(win.modelData.app_id ?? "")?.name ?? String(win.modelData.app_id ?? ""))
                            + (String(win.modelData.title ?? "").length > 0 ? " · " + win.modelData.title : "")
                        onClicked: mouse => {
                            if (mouse.button === Qt.MiddleButton) NiriService.closeWindow(win.modelData.id)
                            else if (mouse.button === Qt.RightButton) MinimizedWindows.minimize(win.modelData.id)
                            else NiriService.focusWindow(win.modelData.id)
                        }
                        Rectangle {
                            anchors.fill: parent
                            radius: width / 2
                            color: win.modelData.is_focused ? NihilStyle.fillHover : "transparent"
                        }
                        NAppIcon {
                            anchors.centerIn: parent
                            appId: win.modelData.app_id ?? ""
                            size: NihilStyle.s(24)
                            opacity: win.modelData.is_focused || win.containsMouse ? 1 : 0.72
                        }
                        Rectangle {
                            visible: win.modelData.is_focused
                            width: bar.vertical ? NihilStyle.s(3) : NihilStyle.s(14)
                            height: bar.vertical ? NihilStyle.s(14) : NihilStyle.s(3)
                            radius: NihilStyle.s(2)
                            color: NihilStyle.accent
                            // On the plate's side towards the screen's edge.
                            x: bar.vertical ? (bar.edge === "left" ? NihilStyle.s(1) : parent.width - width - NihilStyle.s(1)) : (parent.width - width) / 2
                            y: bar.vertical ? (parent.height - height) / 2 : (bar.edge === "top" ? NihilStyle.s(1) : parent.height - height - NihilStyle.s(1))
                        }
                    }
                }
            }
        }
    }

    // What plays: its cover and title on a horizontal bar, the cover alone on a vertical one. Click opens Media, the
    // middle button plays or pauses, the right one skips; the wheel sets the volume.
    Component {
        id: mediaPart
        BarKey {
            id: media
            part: "media"
            readonly property var player: MprisController.activePlayer
            readonly property string title: MprisController.titleOf(media.player) || (media.player?.identity ?? "")
            readonly property string artist: MprisController.artistOf(media.player)
            readonly property string art: MprisController.artUrlOf(media.player) || (media.player?.trackArtUrl ?? "")
            name: media.artist.length > 0 ? media.title + " · " + media.artist : media.title || Translation.tr("Media")
            highlighted: bar.selected("media", "")
            implicitWidth: bar.vertical || media.custom ? bar.key : Math.min(NihilStyle.s(300), line.implicitWidth + NihilStyle.s(16))
            onClicked: mouse => {
                if (mouse.button === Qt.MiddleButton) media.player?.togglePlaying()
                else if (mouse.button === Qt.RightButton) media.player?.next()
                else bar.openPart("media", media, "")
            }
            onWheel: wheel => {
                const sink = Audio.sink?.audio
                if (sink) sink.volume = NihilStyle.clamp(sink.volume + (wheel.angleDelta.y > 0 ? 0.05 : -0.05), 0, 1)
            }
            Row {
                id: line
                anchors.verticalCenter: parent.verticalCenter
                x: bar.vertical ? (parent.width - cover.width) / 2 : NihilStyle.s(6)
                spacing: NihilStyle.s(9)
                ClippingRectangle {
                    id: cover
                    width: bar.key - NihilStyle.s(10)
                    height: width
                    radius: width / 2
                    color: media.highlighted ? Qt.alpha(NihilStyle.accentText, 0.15) : NihilStyle.fillHover
                    NIcon {
                        anchors.centerIn: parent
                        visible: coverArt.status !== Image.Ready
                        text: !media.player || media.player.isPlaying ? "music" : "pause"
                        size: NihilStyle.s(14)
                        color: media.foreground
                    }
                    Image {
                        id: coverArt
                        anchors.fill: parent
                        source: media.art
                        sourceSize: Qt.size(width * 2, height * 2)
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                        opacity: media.player?.isPlaying ? 1 : 0.5
                    }
                }
                NText {
                    visible: !bar.vertical
                    anchors.verticalCenter: parent.verticalCenter
                    width: Math.min(implicitWidth, NihilStyle.s(240))
                    text: media.title || Translation.tr("Media")
                    font.weight: Font.Medium
                    color: media.foreground
                }
            }
        }
    }

    // The tray, a few icons on the bar and the rest behind one key: left opens the app (or its menu when that is all it
    // has), middle its second action, right its menu.
    Component {
        id: trayPart
        GridLayout {
            id: tray
            readonly property var items: [...TrayService.pinnedItems, ...TrayService.unpinnedItems]
            readonly property int most: Math.max(1, bar.panel?.trayMax ?? 6)
            readonly property bool crowded: tray.items.length > tray.most
            property bool spread: false
            flow: bar.vertical ? GridLayout.TopToBottom : GridLayout.LeftToRight
            rows: bar.vertical ? -1 : 1
            columns: bar.vertical ? 1 : -1
            rowSpacing: 0
            columnSpacing: 0
            visible: tray.items.length > 0
            Repeater {
                model: tray.spread || !tray.crowded ? tray.items : tray.items.slice(0, tray.most - 1)
                BarKey {
                    id: trayItem
                    required property var modelData
                    Layout.alignment: Qt.AlignCenter
                    implicitHeight: bar.vertical ? NihilStyle.s(32) : bar.key
                    implicitWidth: bar.vertical ? bar.key : NihilStyle.s(32)
                    name: trayItem.modelData?.tooltipTitle || trayItem.modelData?.title || trayItem.modelData?.id || ""
                    function openMenu(): void {
                        const at = trayItem.mapToItem(null, trayItem.width / 2, trayItem.height / 2)
                        trayMenu.show(trayItem.modelData, bar.screen, Qt.point(at.x, at.y), bar.edge)
                    }
                    onClicked: mouse => {
                        const app = trayItem.modelData
                        if (!app) return
                        if (mouse.button === Qt.MiddleButton) app.secondaryActivate()
                        else if (mouse.button === Qt.RightButton || app.onlyMenu) {
                            if (app.hasMenu) trayItem.openMenu()
                            else app.secondaryActivate()
                        } else if (!TrayService.smartToggle(app)) app.activate()
                    }
                    onWheel: wheel => trayItem.modelData?.scroll(wheel.angleDelta.y || wheel.angleDelta.x, wheel.angleDelta.y === 0)
                    Image {
                        anchors.centerIn: parent
                        width: NihilStyle.s(17)
                        height: NihilStyle.s(17)
                        sourceSize: Qt.size(width * 2, height * 2)
                        source: trayItem.modelData ? TrayService.getSafeIcon(trayItem.modelData) : ""
                        opacity: trayItem.containsMouse || (trayMenu.open && trayMenu.item === trayItem.modelData) ? 1 : 0.66
                        Behavior on opacity { NumberAnimation { duration: NihilStyle.durationShort } }
                    }
                    Rectangle {
                        visible: trayItem.modelData?.status === Status.NeedsAttention
                        anchors.right: parent.right
                        anchors.top: parent.top
                        anchors.margins: NihilStyle.s(5)
                        width: NihilStyle.s(5)
                        height: width
                        radius: width / 2
                        color: NihilStyle.accent
                    }
                }
            }
            BarKey {
                visible: tray.crowded
                Layout.alignment: Qt.AlignCenter
                implicitHeight: bar.vertical ? NihilStyle.s(32) : bar.key
                implicitWidth: bar.vertical ? bar.key : NihilStyle.s(32)
                glyph: tray.spread ? "close" : "more_horiz"
                name: tray.spread ? Translation.tr("Fewer") : Translation.tr("%1 more").arg(tray.items.length - tray.most + 1)
                onClicked: tray.spread = !tray.spread
            }
        }
    }

    // The status: network, Bluetooth, sound and battery in one key that opens Control; the wheel sets the volume.
    Component {
        id: statusPart
        Item {
            id: statusContainer
            implicitWidth: bar.vertical ? bar.key : NihilState.separatePanels ? individualKeys.implicitWidth : status.implicitWidth
            implicitHeight: bar.vertical ? NihilState.separatePanels ? individualKeys.implicitHeight : status.implicitHeight : bar.key
            BarKey {
                id: status
            part: "status"
                anchors.fill: parent
                visible: !NihilState.separatePanels
                name: Translation.tr("Control")
                highlighted: bar.selected("control", "")
                implicitWidth: bar.vertical || status.custom ? bar.key : machine.implicitWidth + NihilStyle.s(20)
                implicitHeight: bar.vertical && !status.custom ? machine.implicitHeight + NihilStyle.s(20) : bar.key
                onClicked: bar.openPart("control", status, "")
                onWheel: wheel => {
                    const sink = Audio.sink?.audio
                    if (sink) sink.volume = NihilStyle.clamp(sink.volume + (wheel.angleDelta.y > 0 ? 0.05 : -0.05), 0, 1)
                }
                Grid {
                    id: machine
                    visible: !NihilState.separatePanels
                    x: Math.round((parent.width - width) / 2)
                    y: Math.round((parent.height - height) / 2)
                    flow: bar.vertical ? Grid.TopToBottom : Grid.LeftToRight
                    columns: bar.vertical ? -1 : 4
                    rows: bar.vertical ? 4 : -1
                    spacing: NihilStyle.s(9)
                    NIcon {
                        text: Network.ethernet ? "lan" : Network.wifiEnabled ? "wifi" : "wifi_off"
                        size: NihilStyle.s(18)
                        color: status.foreground
                    }
                    NIcon {
                        visible: Bluetooth.defaultAdapter?.enabled ?? false
                        text: BluetoothStatus.connected ? "bluetooth_connected" : "bluetooth"
                        size: NihilStyle.s(18)
                        color: status.foreground
                    }
                    NIcon {
                        text: (Audio.sink?.audio?.muted ?? false) ? "volume_mute" : "volume_up"
                        size: NihilStyle.s(18)
                        color: status.foreground
                    }
                    NIcon {
                        visible: Battery.available
                        readonly property int step: Math.min(6, Math.floor(Battery.percentage * 7))
                        text: Battery.isCharging ? "battery_charging_full" : Battery.percentage > 0.95 ? "battery_full" : "battery_" + step + "_bar"
                        size: NihilStyle.s(18)
                        color: Battery.isLowAndNotCharging && !status.highlighted ? NihilStyle.danger : status.foreground
                    }
                }
            }
            Grid {
                id: individualKeys
                anchors.centerIn: parent
                visible: NihilState.separatePanels
                columns: bar.vertical ? 1 : 5
                spacing: NihilStyle.s(2)
                Repeater {
                    model: ["network", "bluetooth", "output", "battery", "control"]
                    BarKey {
                        id: direct
                        part: modelData === "control" ? "status" : ""
                        required property string modelData
                        readonly property string section: modelData === "network" ? (Network.ethernet && !Network.wifiDevice ? "ethernet" : "wifi")
                            : modelData === "control" ? "" : modelData
                        visible: modelData === "bluetooth" ? BluetoothStatus.available : modelData === "battery" ? Battery.available : true
                        width: bar.vertical ? bar.key : NihilStyle.s(34)
                        height: bar.vertical ? NihilStyle.s(34) : bar.key
                        glyph: {
                            switch (modelData) {
                            case "network": return Network.ethernet ? "lan" : Network.wifiEnabled ? "wifi" : "wifi_off"
                            case "bluetooth": return BluetoothStatus.connected ? "bluetooth_connected" : BluetoothStatus.enabled ? "bluetooth" : "bluetooth_disabled"
                            case "output": return Audio.sink?.audio?.muted ? "volume_mute" : "volume_up"
                            case "battery": return Battery.isCharging ? "battery_charging_full" : Battery.percentage > 0.95 ? "battery_full" : "battery_" + Math.min(6, Math.floor(Battery.percentage * 7)) + "_bar"
                            default: return "tune"
                            }
                        }
                        name: modelData === "network" ? Translation.tr("Network")
                            : modelData === "bluetooth" ? Translation.tr("Bluetooth")
                            : modelData === "output" ? Translation.tr("Sound")
                            : modelData === "battery" ? Translation.tr("Battery") : Translation.tr("Control")
                        highlighted: bar.selected("control", direct.section)
                        onClicked: bar.openPart("control", direct, direct.section)
                        onWheel: wheel => {
                            if (direct.section === "output") {
                                const sink = Audio.sink?.audio
                                if (sink) sink.volume = NihilStyle.clamp(sink.volume + (wheel.angleDelta.y > 0 ? 0.05 : -0.05), 0, 1)
                            } else wheel.accepted = false
                        }
                    }
                }
            }
        }
    }

    Component {
        id: focusPart
        BarKey {
            id: focusKey
            part: "focus"
            glyph: "timer"
            name: Translation.tr("Focus")
            highlighted: bar.selected("focus", "")
            onClicked: bar.openPart("focus", focusKey, "")
        }
    }
    Component {
        id: calculatorPart
        BarKey {
            id: sumKey
            part: "calculator"
            glyph: "calculator"
            name: Translation.tr("Calculator")
            highlighted: bar.selected("calculator", "")
            onClicked: bar.openPart("calculator", sumKey, "")
        }
    }
    Component {
        id: clipboardPart
        BarKey {
            id: clipKey
            part: "clipboard"
            glyph: "clipboard"
            name: Translation.tr("Clipboard")
            highlighted: bar.selected("clipboard", "")
            onClicked: bar.openPart("clipboard", clipKey, "")
        }
    }
    Component {
        id: wallpapersPart
        BarKey {
            id: wallKey
            part: "wallpapers"
            glyph: "image"
            name: Translation.tr("Wallpapers")
            highlighted: bar.selected("wallpapers", "")
            onClicked: bar.openPart("wallpapers", wallKey, "")
        }
    }

    // The time: hours over minutes on a vertical bar, the date and time in one line on a horizontal one. Opens Today; a
    // light marks notifications waiting.
    Component {
        id: clockPart
        BarKey {
            id: clock
            part: "clock"
            name: DateTime.date
            highlighted: bar.selected("today", "")
            readonly property var parts: String(DateTime.time).split(":")
            implicitWidth: bar.vertical || clock.custom ? bar.key : wide.implicitWidth + NihilStyle.s(24)
            implicitHeight: bar.vertical && !clock.custom ? tall.implicitHeight + NihilStyle.s(18) : bar.key
            onClicked: bar.openPart("today", clock, "")
            Column {
                id: tall
                anchors.centerIn: parent
                visible: bar.vertical
                spacing: -NihilStyle.s(2)
                NText {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: clock.parts[0] ?? ""
                    figures: true
                    font.pixelSize: NihilStyle.s(16)
                    font.weight: Font.DemiBold
                    color: clock.foreground
                }
                NText {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: String(clock.parts.slice(1).join(":")).replace(/\s.*$/, "")
                    figures: true
                    font.pixelSize: NihilStyle.s(16)
                    font.weight: Font.Light
                    color: clock.highlighted ? clock.foreground : NihilStyle.textSecondary
                }
            }
            Row {
                id: wide
                anchors.centerIn: parent
                visible: !bar.vertical
                spacing: NihilStyle.s(8)
                NText {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: bar.panel?.date ?? true
                    text: DateTime.date
                    color: clock.highlighted ? clock.foreground : NihilStyle.textSecondary
                }
                NText {
                    anchors.verticalCenter: parent.verticalCenter
                    text: DateTime.time
                    figures: true
                    font.pixelSize: NihilStyle.s(16)
                    font.weight: Font.DemiBold
                    color: clock.foreground
                }
            }
        }
    }

    // iNiR's own update, its mark lit as far as it goes. Right click leaves it for later.
    Component {
        id: updatePart
        BarKey {
            id: renewal
            name: ShellUpdates.headline + " · " + (ShellUpdates.isUpdating && ShellUpdates.updateStage.length > 0 ? ShellUpdates.updateStage + " " + ShellUpdates.progressText : ShellUpdates.standing)
            highlighted: ShellUpdates.overlayOpen
            onClicked: mouse => {
                if (mouse.button !== Qt.RightButton) ShellUpdates.openOverlay()
                else if (!ShellUpdates.isUpdating) ShellUpdates.dismiss()
            }
            UpdateMark {
                anchors.centerIn: parent
                size: NihilStyle.s(17)
                ink: renewal.foreground
                accent: renewal.highlighted ? NihilStyle.accentText : NihilStyle.accent
                track: Qt.alpha(ink, 0.24)
                progress: ShellUpdates.isUpdating ? ShellUpdates.updateProgress : 1
            }
        }
    }

    Component {
        id: powerPart
        BarKey {
            part: "power"
            glyph: "power"
            name: Translation.tr("Power")
            highlighted: NihilState.powerOpen
            onClicked: { NihilState.askedOn = bar.output; NihilState.toggle("power") }
        }
    }

    NihilTrayMenu { id: trayMenu }
}
