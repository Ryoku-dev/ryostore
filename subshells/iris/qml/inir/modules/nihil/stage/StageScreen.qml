pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import inir
import inir.modules.common
import inir.modules.common.widgets
import inir.services
import inir.modules.nihil.style
import inir.modules.nihil.state
import inir.modules.nihil.bar
import inir.modules.nihil.dashboard
import inir.modules.nihil.osd
import inir.modules.nihil.power
import inir.modules.nihil.notifications

// What NiHiL stands on one screen: the bar along its edge, the dashboard beside it while a page is open, the level and
// what just arrived as tags of glass, and the hint that names the key under the pointer. One layer surface; the room
// the bar takes is held by a surface of its own, so the dashboard can stand over the desktop without moving a window.
// The compositor blurs exactly the panes of glass on show.
Scope {
    id: stage

    required property var modelData
    readonly property string output: stage.modelData.name
    readonly property var nihil: Config.options?.nihil
    readonly property var panel: stage.nihil?.panel
    readonly property string edge: NihilStyle.barEdge
    readonly property bool vertical: NihilStyle.barVertical
    readonly property string visibility: stage.panel?.visibility ?? "always"
    readonly property var outputs: Array.from(stage.panel?.screenList ?? [])
    readonly property bool here: (GlobalStates.focusedScreen?.name ?? Quickshell.screens[0]?.name) === stage.output
    // A page opens where it was asked for: on the bar that was clicked, otherwise on the screen with the keys.
    readonly property bool asksHere: NihilState.askedOn.length > 0 ? NihilState.askedOn === stage.output : stage.here
    function panelOn(id: string): bool { return (Config.options?.enabledPanels ?? []).includes(id) }

    readonly property var workspace: NihilState.workspacesOn(stage.output).find(ws => ws.is_active)
    readonly property bool bare: NihilState.windowsOn(stage.workspace?.id).length === 0
    readonly property bool fullscreen: GameMode.hasFullscreenOnOutput(stage.output)
    readonly property bool barOn: stage.panelOn("nBar") && (stage.nihil?.modules?.panel ?? true) && (GlobalStates.barOpen ?? true)
        && (stage.outputs.length === 0 || stage.outputs.includes(stage.output))
    readonly property bool barWanted: stage.barOn && (!stage.fullscreen || NihilState.onStage)
        && stage.visibility !== "hidden" && !GlobalStates.widgetEditMode
        && (stage.visibility === "always" || NihilState.overviewOpen || NihilState.dashboardOpen
            || (stage.visibility === "desktop" && stage.bare))
    readonly property bool clear: NihilState.overviewOpen && (stage.panel?.overviewStyle ?? "same") === "transparent"

    // The page stays on the screen it opened on.
    readonly property string asked: NihilState.page
    property string page: ""
    property bool individual: false
    property string sidebar: ""
    property real barAnchor: -1
    property string section: ""
    function followPresentation(): void {
        if (!stage.page.length || !NihilState.page.length) return
        stage.individual = NihilState.individual
        stage.sidebar = NihilState.sidebar
        stage.barAnchor = NihilState.barAnchor
        stage.section = NihilState.controlSection
    }
    onPageChanged: stage.followPresentation()
    function followPage(): void {
        stage.page = stage.asked.length > 0 && (NihilState.askedOn.length > 0 ? stage.asksHere : stage.page.length > 0 || stage.asksHere) ? stage.asked : ""
    }
    onAskedChanged: stage.followPage()
    Connections {
        target: NihilState
        function onAskedOnChanged(): void { stage.followPage() }
        function onSidebarChanged(): void { stage.followPresentation() }
        function onIndividualChanged(): void { stage.followPresentation() }
        function onBarAnchorChanged(): void { stage.followPresentation() }
        function onControlSectionChanged(): void { stage.followPresentation() }
    }

    property bool powerHere: false
    readonly property bool powerAsked: NihilState.powerOpen && stage.panelOn("nPower")
    onPowerAskedChanged: stage.powerHere = stage.powerAsked && stage.asksHere

    readonly property bool interactive: stage.page.length > 0
    // The overview's keys stay on this surface, with no input taken from the pointer.
    readonly property bool overviewHere: NihilState.overviewOpen && NihilState.view === "windows" && stage.here
    onOverviewHereChanged: if (stage.overviewHere) overviewKeys.forceActiveFocus()
    // The sheet keeps one layer while it holds the overview's keys: a change of layer, or the compositor's own overview
    // closing over a sheet on the overlay, takes the keys away for a moment, and what is typed meanwhile reaches the
    // window under it. Only a fullscreen window lifts it to the overlay.
    readonly property bool overlaid: ((stage.interactive || stage.overviewHere || osd.wanted || banners.wanted) && stage.fullscreen
            && !(NiriService.inOverview && CompositorConfig.overviewTopTakesKeys))

    // Holds the bar's room while the surface itself stays clear of the desktop's layout.
    PanelWindow {
        screen: stage.modelData
        visible: stage.barOn && stage.visibility === "always" && !stage.fullscreen && !GlobalStates.widgetEditMode
        color: "transparent"
        exclusionMode: ExclusionMode.Normal
        exclusiveZone: NihilStyle.barSpace
        implicitWidth: 1
        implicitHeight: 1
        anchors {
            top: stage.edge === "top"
            bottom: stage.edge === "bottom"
            left: stage.edge === "left"
            right: stage.edge === "right"
        }
        WlrLayershell.layer: WlrLayer.Background
        WlrLayershell.namespace: "quickshell:nihil-reserve"
        mask: Region {}
    }

    PanelWindow {
        id: chassis

        screen: stage.modelData
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        exclusiveZone: 0
        anchors { top: true; bottom: true; left: true; right: true }
        WlrLayershell.namespace: "quickshell:nihil-sheet"
        WlrLayershell.layer: stage.overlaid ? WlrLayer.Overlay : WlrLayer.Top
        WlrLayershell.keyboardFocus: PolkitService.active || GlobalStates.filePickerOpen ? WlrKeyboardFocus.None
            : stage.interactive || stage.overviewHere ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
        mask: stage.interactive ? null : rest

        readonly property real gap: NihilStyle.s(10)
        readonly property real margin: NihilStyle.barFloats ? NihilStyle.barMargin : 0

        // Only what is on show takes the pointer: a tag that folded away keeps its last size, and held the windows under
        // it (the banner's last card at the top, the level at the bottom) until a page opened and closed again.
        readonly property Region rest: Region {
            Region { item: barBox.visible && (!bar.islands || bar.clickable) ? barBox : null }
            Region { item: barBox.visible && bar.islandItems[0].visible ? bar.islandItems[0] : null }
            Region { item: barBox.visible && bar.islandItems[1].visible ? bar.islandItems[1] : null }
            Region { item: barBox.visible && bar.islandItems[2].visible ? bar.islandItems[2] : null }
            Region { item: barBox.visible && bar.islandItems[3].visible ? bar.islandItems[3] : null }
            Region { item: barBox.visible && bar.islandItems[4].visible ? bar.islandItems[4] : null }
            Region { item: osdTag.visible ? osdTag : null }
            Region { item: bannerTag.visible ? bannerTag : null }
        }

        // Only the glass on show is blurred, each pane by its own region: it moves with the pane and stays a pixel inside it.
        BackgroundEffect.blurRegion: CompositorService.blurRegions && NihilStyle.nativeBlurAvailable ? glassZone : null
        Region {
            id: glassZone
            regions: [bar.glass.region].concat(bar.islandRegions, [dashboardShown.blurs ? (dashboardLoader.item?.glass?.region ?? null) : null, osdGlass.region, bannerGlass.region])
        }

        // The bar slides out of its edge and back.
        Loader {
            anchors.fill: parent
            active: (stage.panel?.vignette ?? 0) > 0 && !stage.fullscreen && !GlobalStates.screenLocked
            sourceComponent: ScreenVignette { strength: (stage.panel?.vignette ?? 0) / 100 }
        }
        NSpring { id: barShown; to: stage.barWanted ? 1 : 0; pace: 16 }
        readonly property real barSpace: NihilStyle.barSpace * barShown.value

        // A quiet dim behind the dashboard, so the page reads over anything.
        Rectangle {
            anchors.fill: parent
            color: "#000000"
            opacity: stage.individual ? 0 : dashboardShown.value * (stage.nihil?.dashboard?.dim ?? 0.22)
            visible: opacity > 0.002
        }

        // The overview on this screen reads its keys here; the first letter opens the launcher in this same surface.
        Item {
            id: overviewKeys
            Keys.onPressed: event => NihilState.overviewKey(stage.output, event)
        }

        // A click beside the dashboard closes it.
        MouseArea {
            anchors.fill: parent
            enabled: stage.interactive
            acceptedButtons: Qt.AllButtons
            onPressed: NihilState.dismiss()
        }

        Item {
            id: barBox
            readonly property real thick: NihilStyle.barThickness
            readonly property real away: (1 - barShown.value) * (thick + chassis.margin + NihilStyle.s(12))
            width: stage.vertical ? thick : chassis.width - chassis.margin * 2
            height: stage.vertical ? chassis.height - chassis.margin * 2 : thick
            x: stage.edge === "left" ? chassis.margin - barBox.away
                : stage.edge === "right" ? chassis.width - chassis.margin - width + barBox.away : chassis.margin
            y: stage.edge === "top" ? chassis.margin - barBox.away
                : stage.edge === "bottom" ? chassis.height - chassis.margin - height + barBox.away : chassis.margin
            visible: barShown.value > 0.01
            opacity: Math.min(1, barShown.value * 1.4)

            NihilBar {
                id: bar
                anchors.fill: parent
                output: stage.output
                screen: stage.modelData
                clear: stage.clear
            }
        }

        // The dashboard.
        NFold { id: dashboardShown; open: stage.page.length > 0; rolls: true }
        Item {
            id: dashboardBox
            readonly property real lead: chassis.barSpace + chassis.gap
            readonly property var dock: chassis.dockBody
            readonly property real roomLeft: Math.max(stage.edge === "left" ? dashboardBox.lead : chassis.gap,
                dashboardBox.dock && chassis.dockEdge === "left" ? dashboardBox.dock.x + dashboardBox.dock.w + chassis.gap : 0)
            readonly property real roomRight: Math.min(chassis.width - (stage.edge === "right" ? dashboardBox.lead : chassis.gap),
                dashboardBox.dock && chassis.dockEdge === "right" ? dashboardBox.dock.x - chassis.gap : chassis.width)
            readonly property real roomTop: stage.edge === "top" ? dashboardBox.lead : chassis.gap
            readonly property real roomBottom: Math.min(chassis.height - (stage.edge === "bottom" ? dashboardBox.lead : chassis.gap),
                dashboardBox.dock && chassis.dockEdge !== "left" && chassis.dockEdge !== "right" ? dashboardBox.dock.y - chassis.gap : chassis.height)
            readonly property real roomWidth: dashboardBox.roomRight - dashboardBox.roomLeft
            readonly property real roomHeight: dashboardBox.roomBottom - dashboardBox.roomTop
            width: Math.min(dashboardLoader.item?.implicitWidth ?? 0, dashboardBox.roomWidth)
            height: stage.sidebar.length ? dashboardBox.roomHeight : Math.min(dashboardLoader.item?.implicitHeight ?? 0, dashboardBox.roomHeight)
            readonly property real span: stage.vertical ? chassis.height : chassis.width
            readonly property string alignment: stage.nihil?.dashboard?.alignment ?? "center"
            readonly property real target: stage.individual && stage.barAnchor >= 0 ? stage.barAnchor
                : stage.individual || dashboardBox.alignment === "center" ? dashboardBox.span / 2
                : dashboardBox.alignment === "start" ? 0 : dashboardBox.span
            property real along: dashboardBox.target
            x: stage.sidebar === "focus" ? dashboardBox.roomLeft : stage.sidebar === "today" ? dashboardBox.roomRight - width
                : stage.edge === "left" ? dashboardBox.roomLeft : stage.edge === "right" ? dashboardBox.roomRight - width
                : Math.round(Math.max(dashboardBox.roomLeft, Math.min(dashboardBox.roomRight - width, along - width / 2)))
            y: stage.sidebar.length || stage.edge === "top" ? dashboardBox.roomTop : stage.edge === "bottom" ? dashboardBox.roomBottom - height
                : Math.round(Math.max(dashboardBox.roomTop, Math.min(dashboardBox.roomBottom - height, along - height / 2)))
            visible: dashboardShown.value > 0.01
            // A rising pane grows out of the bar's side and comes the last few pixels from it.
            opacity: dashboardShown.fade
            scale: dashboardShown.grow
            transformOrigin: stage.edge === "left" ? Item.Left : stage.edge === "right" ? Item.Right : stage.edge === "bottom" ? Item.Bottom : Item.Top
            transform: Translate {
                x: stage.edge === "left" ? -dashboardShown.lift : stage.edge === "right" ? dashboardShown.lift : 0
                y: stage.edge === "top" ? -dashboardShown.lift : stage.edge === "bottom" ? dashboardShown.lift : 0
            }
            Behavior on along { enabled: dashboardShown.value > 0.98; NumberAnimation { duration: NihilStyle.durationMedium; easing.type: Easing.OutCubic } }
            Behavior on width { enabled: dashboardShown.value > 0.98; NumberAnimation { duration: NihilStyle.durationMedium; easing.type: Easing.OutCubic } }
            Behavior on height { enabled: dashboardShown.value > 0.98; NumberAnimation { duration: NihilStyle.durationMedium; easing.type: Easing.OutCubic } }

            Loader {
                id: dashboardLoader
                anchors.fill: parent
                active: stage.page.length > 0 || dashboardShown.value > 0.01
                sourceComponent: NihilDashboard {
                    screen: stage.modelData
                    page: stage.page
                    individual: stage.individual
                    section: stage.section
                    open: stage.page.length > 0
                    // Under "unfold" it rolls out of the bar and its words come a beat after the glass.
                    unfold: dashboardShown.reach
                    arrive: dashboardShown.content
                    from: stage.edge
                    roomWidth: dashboardBox.roomWidth
                    roomHeight: dashboardBox.roomHeight
                    focus: true
                }
                onLoaded: dashboardLoader.item.forceActiveFocus()
            }
        }

        // A tag stands in its corner of the screen, clear of the bar, and clear of the dock where it rests (unless the
        // dock only comes to the pointer).
        readonly property var dockBody: (stage.nihil?.dock?.visibility ?? "desktop") === "hover" ? null
            : DesktopArrange.bodiesOf(stage.output).find(body => body.id === "@dock") ?? null
        readonly property string dockEdge: stage.nihil?.dock?.position ?? "bottom"
        function tagX(position: string, width: real): real {
            const dock = chassis.dockBody
            const left = Math.max(chassis.gap + (stage.edge === "left" ? chassis.barSpace : 0),
                dock && chassis.dockEdge === "left" ? dock.x + dock.w + chassis.gap : 0)
            const right = Math.min(chassis.width - chassis.gap - width - (stage.edge === "right" ? chassis.barSpace : 0),
                dock && chassis.dockEdge === "right" ? dock.x - chassis.gap - width : chassis.width)
            return position.endsWith("Left") ? left : position.endsWith("Right") ? right : (left + right) / 2
        }
        function tagY(position: string, height: real): real {
            const dock = chassis.dockBody
            const top = chassis.gap + (stage.edge === "top" ? chassis.barSpace : 0)
            const bottom = Math.min(chassis.height - chassis.gap - height - (stage.edge === "bottom" ? chassis.barSpace : 0),
                dock && chassis.dockEdge !== "left" && chassis.dockEdge !== "right" ? dock.y - chassis.gap - height : chassis.height)
            return position.startsWith("top") ? top : position.startsWith("bottom") ? bottom : (top + bottom) / 2
        }
        // Which way a tag arrives from: the edge it stands nearest.
        function tagFrom(position: string): real { return position.startsWith("bottom") ? 1 : position === "center" ? 0 : -1 }
        // While the dashboard is out, a tag that would fall on it takes the room left beside it, away from the bar, in
        // the same corner or middle: this is how far it moves, in step with the dashboard.
        function tagShift(position: string, width: real, height: real): point {
            const x = chassis.tagX(position, width)
            const y = chassis.tagY(position, height)
            const pane = dashboardBox
            const gap = chassis.gap
            const out = dashboardShown.value
            if (out < 0.01 || x >= pane.x + pane.width + gap || x + width <= pane.x - gap
                    || y >= pane.y + pane.height + gap || y + height <= pane.y - gap)
                return Qt.point(0, 0)
            if (stage.vertical) {
                let low = chassis.tagX("Left", width)
                let high = chassis.tagX("Right", width)
                if (stage.edge === "left") low = Math.min(Math.max(low, pane.x + pane.width + gap), high)
                else high = Math.max(Math.min(high, pane.x - gap - width), low)
                const to = Math.round(position.endsWith("Left") ? low : position.endsWith("Right") ? high : (low + high) / 2)
                return Qt.point((to - x) * out, 0)
            }
            let low = chassis.tagY("top", height)
            let high = chassis.tagY("bottom", height)
            if (stage.edge === "top") low = Math.min(Math.max(low, pane.y + pane.height + gap), high)
            else high = Math.max(Math.min(high, pane.y - gap - height), low)
            const to = Math.round(position.startsWith("top") ? low : position.startsWith("bottom") ? high : (low + high) / 2)
            return Qt.point(0, (to - y) * out)
        }
        // Once the dashboard is out, a tag that grows onto it or shrinks off it glides to its new room.
        readonly property bool tagsGlide: dashboardShown.open && dashboardShown.value > 0.98

        Item {
            id: osdTag
            readonly property string position: osd.position === "off" ? "bottom" : osd.position
            readonly property point shift: chassis.tagShift(osdTag.position, width, height)
            property real shiftX: osdTag.shift.x
            property real shiftY: osdTag.shift.y
            Behavior on shiftX { enabled: chassis.tagsGlide; NumberAnimation { duration: NihilStyle.durationMedium; easing.type: Easing.OutCubic } }
            Behavior on shiftY { enabled: chassis.tagsGlide; NumberAnimation { duration: NihilStyle.durationMedium; easing.type: Easing.OutCubic } }
            width: osd.implicitWidth
            height: osd.implicitHeight
            x: chassis.tagX(osdTag.position, width) + osdTag.shiftX
            y: chassis.tagY(osdTag.position, height) + osdTag.shiftY + (1 - osdTag.opacity) * NihilStyle.s(14) * chassis.tagFrom(osdTag.position)
            opacity: osd.wanted ? 1 : 0
            visible: opacity > 0.01
            Behavior on opacity { NumberAnimation { duration: osd.wanted ? NihilStyle.durationMedium : NihilStyle.durationLong; easing.type: Easing.OutCubic } }
            NGlass {
                id: osdGlass
                anchors.fill: parent
                blurred: osdTag.opacity > 0.6
                radius: Math.min(NihilStyle.r(26), height / 2)
                activeGlow: 0.35
            }
            NihilOsd {
                id: osd
                screen: stage.modelData
                here: stage.here && stage.panelOn("nOsd") && (stage.nihil?.modules?.osd ?? true)
            }
        }

        Item {
            id: bannerTag
            readonly property string position: banners.position
            readonly property point shift: chassis.tagShift(bannerTag.position, width, height)
            property real shiftX: bannerTag.shift.x
            property real shiftY: bannerTag.shift.y
            Behavior on shiftX { enabled: chassis.tagsGlide; NumberAnimation { duration: NihilStyle.durationMedium; easing.type: Easing.OutCubic } }
            Behavior on shiftY { enabled: chassis.tagsGlide; NumberAnimation { duration: NihilStyle.durationMedium; easing.type: Easing.OutCubic } }
            width: banners.implicitWidth
            height: banners.implicitHeight
            x: chassis.tagX(bannerTag.position, width) + bannerTag.shiftX
            y: chassis.tagY(bannerTag.position, height) + bannerTag.shiftY + (1 - bannerTag.opacity) * NihilStyle.s(18) * chassis.tagFrom(bannerTag.position)
            opacity: banners.wanted ? 1 : 0
            visible: opacity > 0.01
            Behavior on opacity { NumberAnimation { duration: NihilStyle.durationMedium; easing.type: Easing.OutCubic } }
            Behavior on height { NumberAnimation { duration: NihilStyle.durationMedium; easing.type: Easing.OutCubic } }
            NGlass {
                id: bannerGlass
                anchors.fill: parent
                blurred: bannerTag.opacity > 0.6
                radius: NihilStyle.r(26)
                followPointer: true
            }
            NihilNotificationPopup {
                id: banners
                here: stage.here && stage.panelOn("nNotificationPopup") && (stage.nihil?.modules?.notifications ?? true)
            }
        }

        // The hint: the name of the key the pointer rests on, beside the bar, after a moment's warm-up. Once warm, the
        // next key names itself at once.
        property bool hintWarm: false
        Timer { id: warmUp; interval: 420; onTriggered: chassis.hintWarm = true }
        Timer { id: coolDown; interval: 520; onTriggered: chassis.hintWarm = false }
        Connections {
            target: bar
            function onHintChanged(): void {
                if (bar.hint) { coolDown.stop(); if (!chassis.hintWarm) warmUp.restart() }
                else { warmUp.stop(); coolDown.restart() }
            }
        }
        Item {
            id: hintTag
            readonly property var shown: bar.hint
            property string text: ""
            property point at: Qt.point(0, 0)
            onShownChanged: {
                if (!hintTag.shown?.item) return
                hintTag.text = hintTag.shown.text
                hintTag.at = hintTag.shown.item.mapToItem(chassis.contentItem, hintTag.shown.item.width / 2, hintTag.shown.item.height / 2)
            }
            readonly property real away: NihilStyle.barSpace + NihilStyle.s(10)
            width: hintText.implicitWidth + NihilStyle.s(24)
            height: NihilStyle.s(32)
            x: stage.edge === "left" ? hintTag.away : stage.edge === "right" ? chassis.width - hintTag.away - width
                : NihilStyle.clamp(hintTag.at.x - width / 2, chassis.gap, chassis.width - width - chassis.gap)
            y: stage.edge === "top" ? hintTag.away : stage.edge === "bottom" ? chassis.height - hintTag.away - height
                : NihilStyle.clamp(hintTag.at.y - height / 2, chassis.gap, chassis.height - height - chassis.gap)
            opacity: chassis.hintWarm && !!bar.hint && !stage.interactive ? 1 : 0
            visible: opacity > 0.01
            Behavior on opacity { NumberAnimation { duration: NihilStyle.durationShort } }
            Behavior on y { enabled: hintTag.visible && stage.vertical; NumberAnimation { duration: NihilStyle.durationShort; easing.type: Easing.OutCubic } }
            Behavior on x { enabled: hintTag.visible && !stage.vertical; NumberAnimation { duration: NihilStyle.durationShort; easing.type: Easing.OutCubic } }
            Rectangle {
                anchors.fill: parent
                radius: height / 2
                color: NihilStyle.menuBackground
                border.width: 1
                border.color: NihilStyle.outline
            }
            NText {
                id: hintText
                anchors.centerIn: parent
                text: hintTag.text
                font.pixelSize: NihilStyle.textSmall
                font.weight: Font.Medium
            }
        }
    }

    // The way out: the ring over the whole screen, on a surface of its own over everything. It carries the wallpaper out of
    // focus and all of it fades as one: the compositor's blur can only be on or off, and the liquid and clear glass have none.
    property bool powerDrawn: false
    NSpring { id: ringShown; to: stage.powerHere && stage.powerDrawn ? 1 : 0; pace: 12 }
    Loader {
        active: stage.powerHere || ringShown.value > 0.01
        onActiveChanged: if (!active) stage.powerDrawn = false
        sourceComponent: PanelWindow {
            screen: stage.modelData
            color: "transparent"
            exclusionMode: ExclusionMode.Ignore
            anchors { top: true; bottom: true; left: true; right: true }
            WlrLayershell.namespace: "quickshell:nihil-power"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: stage.powerHere && !PolkitService.active ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

            // The first frame builds the page and its picture; the fade starts once that one is drawn.
            Connections {
                target: page.Window.window
                enabled: !stage.powerDrawn
                function onFrameSwapped(): void { if (backdrop.ready) stage.powerDrawn = true }
            }
            Timer { interval: 160; running: !stage.powerDrawn; onTriggered: stage.powerDrawn = true }

            Item {
                id: page
                anchors.fill: parent
                opacity: Math.max(stage.powerDrawn ? 0 : 0.004, ringShown.value)
                Rectangle { anchors.fill: parent; color: NihilStyle.background }
                WallpaperFrostView {
                    id: backdrop
                    anchors.fill: parent
                    saturation: -0.1
                    brightness: NihilStyle.dark ? -0.2 : 0.08
                }
                Rectangle { anchors.fill: parent; color: NihilStyle.scrim }
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.AllButtons
                    onPressed: NihilState.dismiss()
                }
                NihilPower {
                    anchors.fill: parent
                    flipped: stage.edge === "bottom"
                    open: stage.powerHere
                }
            }
        }
    }
}
