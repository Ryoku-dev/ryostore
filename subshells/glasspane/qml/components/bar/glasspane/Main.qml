pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Ryoku.Ui.Singletons
import shell.services as R
import stage as Stage
import "../../../shared" as S
import "../../../shared/TaskbarModel.js" as LayoutModel

Item {
    id: root
    required property var modelData
    readonly property string output: modelData?.name || ""
    readonly property var frame: LayoutModel.frame(settingsStore.value.taskbarHeight,settingsStore.value.floating)
    readonly property int barHeight: frame.height
    readonly property int edgeMargin: frame.margin
    readonly property int barInset: frame.zone
    readonly property bool motion: settingsStore.value.animations && !R.Perf.reduceMotion
    readonly property int slotWidth: Math.max(36,barHeight-4)
    readonly property int slotHeight: barHeight-8
    readonly property int systemHeight: slotHeight
    readonly property int appSize: Math.min(barHeight-16,settingsStore.value.iconSize)
    readonly property var barLayout: LayoutModel.layout(barBody.width,left.x+left.width,right.width+8,slotWidth,settingsStore.value.showSearch,settingsStore.value.showWorkspaces,appRow.width,settingsStore.value.centered)
    component BarButton: S.TaskButton {
        colors: scheme
        motion: root.motion
        tooltipEnabled: root.panel==="" && root.previewApp===""
    }
    property string panel: ""
    property string presentedPanel: ""
    Timer {
        id: closeDelay
        interval: 120
        onTriggered: if(!root.panel) root.presentedPanel=""
    }
    property string settingsTopic: ""
    property string targetApp: ""
    property real targetX: 0
    readonly property real trayX: root.edgeMargin+right.x+trayButton.x+trayButton.width/2
    property string hoverApp: ""
    property real hoverX: 0
    property string previewApp: ""
    property bool draggingPin: false
    readonly property var visibleTrayItems: R.Tray.items.filter(t=>settingsStore.value.visibleTray.includes(t.id || t.service)).slice(0,6)
    readonly property var hiddenTrayItems: R.Tray.items.filter(t=>!visibleTrayItems.includes(t))
    property string trayService: ""
    function toggleTray(item) {
        const key=item.id || item.service
        const current=Array.from(settingsStore.value.visibleTray)
        const i=current.indexOf(key)
        if(i>=0) current.splice(i,1)
        else if(root.visibleTrayItems.length<6) current.push(key)
        settingsStore.set("visibleTray",current)
    }
    function openTray(service) {
        trayService=service || ""
        panel="tray"
    }
    readonly property var localWorkspaces: Wm.workspaces.filter(w=>!w.special && w.output===root.output)
    readonly property var usedWorkspaces: localWorkspaces.filter(w=>w.occupied || w.active)
    readonly property var currentWorkspace: localWorkspaces.find(w=>w.active)
    readonly property var previewWindows: Wm.windows.filter(w=>previewApp && R.Dock.sameApp(R.Dock.classOf(w),previewApp)).slice(0,6)
    function startHover(id,x) {
        if (!settingsStore.value.hoverPreviews || panel || draggingPin || !R.Dock.countFor(id)) return
        hoverApp=id; hoverX=x; hidePreview.stop(); showPreview.restart()
    }
    function stopHover(id) {
        if (hoverApp===id) { hoverApp=""; showPreview.stop(); hidePreview.restart() }
    }
    Timer { id: showPreview; interval: 480; onTriggered: if(root.hoverApp && !root.panel) root.previewApp=root.hoverApp }
    Timer { id: hidePreview; interval: 360; onTriggered: if(!root.hoverApp && !previewHover.hovered) root.previewApp="" }
    onPanelChanged: {
        previewApp=""; hoverApp=""; showPreview.stop(); hidePreview.stop()
        if(panel) {
            closeDelay.stop()
            presentedPanel=panel
            disappear.stop()
            if(content.status===Loader.Ready) {
                if(motion) appear.restart()
                else content.opacity=1
            }
        } else if(presentedPanel && motion) {
            appear.stop(); disappear.restart(); closeDelay.restart()
        } else presentedPanel=""
    }
    readonly property var taskApps: R.Dock.resolve(settingsStore.taskPins,R.Dock.clients)
    function open(name) { settingsTopic=""; trayService=""; panel=panel===name ? "" : name }
    function close() { panel=""; targetApp=""; trayService="" }
    function launch(id) { const a=R.Dock.entryFor(id); if(a) settingsStore.launch(a) }
    function activate(id,x) {
        if(R.Dock.countFor(id)>1) { targetApp=id; targetX=x; open("windows") }
        else if(R.Dock.countFor(id)>0) R.Dock.activate(id)
        else launch(id)
    }
    IpcHandler {
        target: "glasspane-"+root.output
        function openPanel(name: string): void {
            if(name.startsWith("settings:")) { root.settingsTopic=name.slice(9); root.panel="settings" }
            else if (["start","search","settings","shortcuts","quick","calendar","workspaces","taskview","tray","barContext"].includes(name)) { root.settingsTopic=""; root.panel=name }
        }
        function closePanel(): void { root.close() }
        function stateDump(): string { return JSON.stringify({panel:root.panel,visible:overlay.visible,loaded:!!content.item,box:[content.x,content.y,content.width,content.height],workspaces:root.usedWorkspaces.length,appearance:settingsStore.value.appearance,taskApps:root.taskApps,preview:root.previewApp,query:content.item?.query || "",rows:content.item?.rows?.length || 0,settingsPage:content.item?.page ?? -1,distro:content.item?.distro || "",geometry:root.barLayout,center:[root.edgeMargin+controls.x,controls.width],left:[root.edgeMargin+left.x,left.width],right:[root.edgeMargin+right.x,right.width],height:root.barHeight,floating:settingsStore.value.floating,inset:root.barInset,margin:root.edgeMargin,clearance:root.frame.clearance,bodyY:barBody.y,systemCenters:right.children.filter(c=>c.visible && c.height>0 && c.width>0).map(c=>right.y+c.y+c.height/2)}) }
    }
    S.Preferences { id: settingsStore }
    S.Palette { id: scheme; appearance: settingsStore.value.appearance; accentChoice: settingsStore.value.accentChoice; translucent: settingsStore.value.translucent; frosted: settingsStore.value.frosted; tintStrength: settingsStore.value.tintStrength }
    PanelWindow {
        id: taskbar
        screen: root.modelData
        anchors { bottom: true; left: true; right: true }
        color: "transparent"
        implicitHeight: root.barInset
        exclusiveZone: root.barInset
        mask: Region { item: barBody }
        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.namespace: "ryoku-bar"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
        Rectangle {
            visible: root.edgeMargin>0
            x: root.edgeMargin+1; y: root.frame.clearance+2
            width: Math.max(0,parent.width-2*root.edgeMargin-2); height: root.barHeight
            radius: 8
            color: "#25000000"
        }
        Item {
            id: barBody
            y: root.frame.clearance
            x: root.edgeMargin
            width: Math.max(0,parent.width-2*root.edgeMargin)
            height: root.barHeight
            S.BarMaterial { anchors.fill: parent; colors: scheme; floating: root.edgeMargin>0 }
            SystemClock { id: clock; precision: SystemClock.Minutes }
            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.RightButton
                onClicked: mouse=> { root.targetX=root.edgeMargin+mouse.x; root.open("barContext") }
            }
            Row {
                id: left
                anchors.left: parent.left; anchors.leftMargin: 8; anchors.verticalCenter: parent.verticalCenter
                spacing: 4
                BarButton {
                    visible: settingsStore.value.showCounter
                    width: workspaceLabel.implicitWidth+44; height: root.systemHeight
                    hint: "Switch desktops · "+root.usedWorkspaces.length+" active or occupied"
                    selected: root.panel==="workspaces"
                    contentItem: Item {
                        Row {
                            anchors.centerIn: parent; spacing: 8
                            S.SystemIcon { name: "workspaces"; dark: scheme.dark; width: 16; height: 16; anchors.verticalCenter: parent.verticalCenter }
                            Text {
                                id: workspaceLabel
                                text: "Desktop "+(root.currentWorkspace?.index || root.currentWorkspace?.name || "1")+" · "+root.usedWorkspaces.length
                                font.family: scheme.font; font.pixelSize: 12; color: scheme.ink
                                anchors.verticalCenter: parent.verticalCenter
                            }
                        }
                    }
                    onClicked: root.open("workspaces")
                }
                BarButton {
                    width: 32; height: root.systemHeight; hint: "Glasspane Settings"
                    selected: root.panel==="settings"
                    contentItem: Item { S.SystemIcon { anchors.centerIn: parent; name: "settings"; dark: scheme.dark; width: 16; height: 16 } }
                    onClicked: root.open("settings")
                }
            }
            Row {
                id: right
                height: root.slotHeight
                anchors.right: parent.right; anchors.rightMargin: 8; anchors.verticalCenter: parent.verticalCenter
                spacing: 4
                BarButton {
                    id: trayButton
                    width: 28; height: root.systemHeight
                    hint: "Show hidden icons"; visible: settingsStore.value.showTray && root.hiddenTrayItems.length>0
                    selected: root.panel==="tray" && !root.trayService
                    contentItem: Item { S.SystemIcon { anchors.centerIn: parent; name: "chevron"; dark: scheme.dark; width: 16; height: 16; rotation: root.panel==="tray" && !root.trayService ? 180 : 0; Behavior on rotation { enabled: root.motion; NumberAnimation { duration: 120 } } } }
                    onClicked: { root.targetX=root.trayX; root.open("tray") }
                }
                Repeater {
                    model: settingsStore.value.showTray ? root.visibleTrayItems : []
                    delegate: BarButton {
                        id: trayItem
                        required property var modelData
                        width: 24; height: root.systemHeight
                        hint: modelData.title || modelData.id || "Tray application"
                        contentItem: Item {
                            S.Icon {
                                anchors.centerIn: parent; width: 16; height: 16; tray: true
                                themeName: trayItem.modelData.status==="NeedsAttention" && trayItem.modelData.iconPath ? "" : trayItem.modelData.iconName || ""
                                path: trayItem.modelData.iconPath ? (trayItem.modelData.iconPath.startsWith("/") ? "file://"+trayItem.modelData.iconPath : trayItem.modelData.iconPath) : ""
                            }
                        }
                        onClicked: R.Tray.activate(modelData.service,0,0)
                        TapHandler {
                            acceptedButtons: Qt.RightButton
                            onTapped: { root.targetX=root.edgeMargin+right.x+trayItem.x+trayItem.width/2; root.openTray(trayItem.modelData.service) }
                        }
                    }
                }
                BarButton {
                    width: 28; height: root.systemHeight; visible: settingsStore.value.showKeyboard
                    hint: "Keyboard shortcuts"; selected: root.panel==="shortcuts"
                    contentItem: Item { S.SystemIcon { anchors.centerIn: parent; name: "keyboard"; dark: scheme.dark; width: 16; height: 16 } }
                    onClicked: root.open("shortcuts")
                }
                BarButton {
                    id: connectionButton
                    width: connectionRow.implicitWidth+16; height: root.systemHeight
                    visible: settingsStore.value.showConnectivity
                    hint: (R.Network.kind==="wifi" ? R.Network.activeSsid || "Wi-Fi" : R.Network.kind==="ethernet" || R.Network.kind==="wired" ? "Ethernet" : "Not connected")+" · "+(R.Audio.sink?.audio?.muted ? "Muted" : Math.round((R.Audio.sink?.audio?.volume || 0)*100)+"% volume")+(R.Battery.present ? " · "+R.Battery.pct+"% battery" : "")
                    selected: root.panel==="quick"
                    contentItem: Item {
                        Row {
                            id: connectionRow
                            anchors.centerIn: parent; spacing: 5
                            S.SystemIcon { name: R.Network.kind==="ethernet" || R.Network.kind==="wired" ? "ethernet" : R.Network.kind==="wifi" ? "wifi-"+Math.ceil(Math.max(0,Math.min(1,R.Network.level))*3) : "offline"; dark: scheme.dark; width: 16; height: 16; anchors.verticalCenter: parent.verticalCenter }
                            S.SystemIcon { name: R.Audio.sink?.audio?.muted ? "muted" : (R.Audio.sink?.audio?.volume || 0)<=0 ? "volume-zero" : R.Audio.sink.audio.volume<0.5 ? "volume-low" : "volume"; dark: scheme.dark; width: 16; height: 16; anchors.verticalCenter: parent.verticalCenter }
                            S.SystemIcon { visible: R.Battery.present; name: R.Battery.charging ? "charging" : "battery-"+Math.max(0,Math.min(4,Math.ceil(R.Battery.pct/25))); dark: scheme.dark; width: 16; height: 16; anchors.verticalCenter: parent.verticalCenter }
                        }
                    }
                    onClicked: root.open("quick")
                }
                BarButton {
                    width: Math.max(timeLabel.implicitWidth,dateLabel.implicitWidth)+16; height: root.slotHeight
                    visible: settingsStore.value.showClock
                    hint: Qt.formatDate(clock.date,"dddd, d MMMM yyyy"); selected: root.panel==="calendar"
                    contentItem: Item {
                        Column {
                            anchors.verticalCenter: parent.verticalCenter; anchors.right: parent.right; anchors.rightMargin: 8
                            spacing: 0
                            Text { id: timeLabel; anchors.right: parent.right; text: Qt.formatTime(clock.date,"HH:mm"); color: scheme.ink; font.family: scheme.font; font.pixelSize: 12 }
                            Text { id: dateLabel; anchors.right: parent.right; text: Qt.formatDate(clock.date,"dd/MM/yyyy"); color: scheme.ink; font.family: scheme.font; font.pixelSize: 12 }
                        }
                    }
                    onClicked: root.open("calendar")
                }
                BarButton {
                    width: 24; height: root.systemHeight; hint: "Notifications"; visible: R.Notifs.hasUnread
                    contentItem: Item { S.SystemIcon { anchors.centerIn: parent; name: "bell"; dark: scheme.dark; width: 16; height: 16 } }
                    onClicked: root.open("calendar")
                }
            }
            Row {
                id: controls
                x: root.barLayout.x
                anchors.verticalCenter: parent.verticalCenter
                height: root.slotHeight; spacing: 4
                BarButton {
                    id: startButton
                    width: root.slotWidth; height: root.slotHeight
                    hint: "Start"; selected: root.panel==="start"
                    contentItem: Item { S.StartMark { anchors.centerIn: parent; width: 24; height: 24; color: scheme.dark ? "#36a7ed" : "#1689db"; scale: startButton.down ? 0.89 : 1; Behavior on scale { enabled: root.motion; NumberAnimation { duration: 100 } } } }
                    onClicked: root.open("start")
                }
                BarButton {
                    id: searchButton
                    visible: settingsStore.value.showSearch; hint: "Search"; width: root.barLayout.searchWidth; height: root.slotHeight
                    selected: root.panel==="search"
                    background: Item {
                        Rectangle {
                            anchors.centerIn: parent; width: parent.width; height: Math.min(32,parent.height); radius: height/2
                            color: searchButton.down || searchButton.selected ? scheme.selected : searchButton.hovered ? scheme.hover : scheme.dark ? "#2c2c2c" : "#f9f9f9"
                            border.color: scheme.dark ? "#444444" : "#d9d9d9"
                            Behavior on color { enabled: root.motion; ColorAnimation { duration: 80 } }
                        }
                    }
                    contentItem: Item {
                        Row {
                            anchors.verticalCenter: parent.verticalCenter; anchors.left: parent.left; anchors.leftMargin: 13; spacing: 8
                            S.SystemIcon { name: "search"; dark: scheme.dark; width: 16; height: 16; anchors.verticalCenter: parent.verticalCenter }
                            Text { visible: searchButton.width>80; text: "Search"; font.pixelSize: 13; font.family: scheme.font; color: scheme.muted; anchors.verticalCenter: parent.verticalCenter }
                        }
                    }
                    onClicked: root.open("search")
                }
                BarButton {
                    visible: settingsStore.value.showWorkspaces; hint: "Task View"; width: root.slotWidth; height: root.slotHeight
                    selected: root.panel==="taskview"
                    contentItem: Item { S.SystemIcon { anchors.centerIn: parent; name: "taskview"; dark: scheme.dark; width: 20; height: 20 } }
                    onClicked: root.open("taskview")
                }
                Flickable {
                    id: apps
                    visible: width>0; width: root.barLayout.appWidth
                    height: controls.height
                    contentWidth: appRow.width; contentHeight: height
                    clip: true; boundsBehavior: Flickable.StopAtBounds
                    interactive: contentWidth>width && !root.draggingPin
                    Row {
                        id: appRow
                        height: apps.height; spacing: 4
                        Repeater {
                            model: root.taskApps
                            delegate: BarButton {
                                id: app
                                required property string modelData
                                readonly property int count: R.Dock.countFor(modelData)
                                readonly property bool pinned: settingsStore.taskPins.includes(modelData)
                                readonly property real centerX: root.edgeMargin+controls.x+apps.x+appRow.x+x-apps.contentX+width/2
                                width: root.slotWidth; height: root.slotHeight
                                selected: R.Dock.sameApp(R.Dock.activeClass,modelData)
                                hint: R.Dock.entryFor(modelData)?.name || modelData
                                tooltipEnabled: root.panel==="" && root.previewApp==="" && (!settingsStore.value.hoverPreviews || app.count===0)
                                contentItem: Item {
                                    S.Icon {
                                        anchors.horizontalCenter: parent.horizontalCenter
                                        anchors.verticalCenter: parent.verticalCenter; anchors.verticalCenterOffset: -1
                                        appId: app.modelData; width: root.appSize; height: width; ink: scheme.muted
                                        scale: app.down ? 0.88 : 1
                                        Behavior on scale { enabled: root.motion; NumberAnimation { duration: 90 } }
                                    }
                                }
                                Rectangle {
                                    anchors.bottom: parent.bottom; anchors.horizontalCenter: parent.horizontalCenter; anchors.bottomMargin: 2
                                    width: app.selected ? 16 : app.count>1 ? 10 : 6; height: 3; radius: 1.5
                                    color: app.selected ? scheme.accent : scheme.muted
                                    visible: app.count>0
                                    Behavior on width { enabled: root.motion; NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
                                }
                                transform: Translate { x: dragPin.active ? dragPin.displacement : 0 }
                                z: dragPin.active ? 2 : 0
                                S.PinDragHandler {
                                    id: dragPin
                                    enabled: app.pinned
                                    slotPitch: root.slotWidth+4
                                    onStarted: { root.draggingPin=true; root.previewApp=""; root.hoverApp=""; showPreview.stop() }
                                    onFinished: delta=> {
                                        if(delta) settingsStore.reorderTaskPin(app.modelData,delta)
                                        root.draggingPin=false
                                    }
                                }
                                onHoveredChanged: {
                                    if(hovered) root.startHover(modelData,centerX)
                                    else root.stopHover(modelData)
                                }
                                onClicked: { if(!root.draggingPin) { root.previewApp=""; root.activate(modelData,centerX) } }
                                TapHandler { acceptedButtons: Qt.RightButton; onTapped: { root.targetApp=app.modelData; root.targetX=app.centerX; root.open("context") } }
                            }
                        }
                    }
                }
            }
        }
        Component.onCompleted: { R.Shells.activeBarEdge="bottom"; Stage.GlobalStates.setBarInset(root.output,"glasspane","bottom",exclusiveZone) }
        onExclusiveZoneChanged: Stage.GlobalStates.setBarInset(root.output,"glasspane","bottom",exclusiveZone)
        Component.onDestruction: Stage.GlobalStates.setBarInset(root.output,"glasspane","",0)
    }
    PanelWindow {
        id: overlay
        screen: root.modelData
        visible: root.presentedPanel!==""
        anchors { top: true; bottom: true; left: true; right: true }
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "glasspane-panel"
        WlrLayershell.keyboardFocus: root.panel!=="" ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
        Item {
            anchors.fill: parent; focus: overlay.visible
            Keys.onEscapePressed: root.close()
            MouseArea { anchors.fill: parent; onClicked: root.close() }
            Loader {
                id: content
                active: overlay.visible
                width: Math.min(parent.width-20,root.presentedPanel==="start" ? 640 : root.presentedPanel==="search" ? 580 : root.presentedPanel==="settings" ? 1040 : root.presentedPanel==="shortcuts" ? 620 : root.presentedPanel==="workspaces" ? 350 : root.presentedPanel==="taskview" ? Math.min(940,Math.max(360,root.localWorkspaces.length*216+24)) : root.presentedPanel==="barContext" ? 220 : root.presentedPanel==="tray" ? (item ? item.implicitWidth : 196) : root.presentedPanel==="context" || root.presentedPanel==="windows" ? 280 : 360)
                height: Math.min(parent.height-root.barInset-24,item ? item.implicitHeight : 0)
                x: root.presentedPanel==="settings" ? (parent.width-width)/2 : root.presentedPanel==="start" || root.presentedPanel==="search" ? Math.max(10,Math.min(parent.width-width-10,settingsStore.value.centered ? (parent.width-width)/2 : root.edgeMargin+left.width+10)) : root.presentedPanel==="workspaces" ? root.edgeMargin+10 : root.presentedPanel==="taskview" ? (parent.width-width)/2 : root.presentedPanel==="barContext" ? Math.max(10,Math.min(parent.width-width-10,root.targetX-width/2)) : root.presentedPanel==="tray" ? Math.max(10,Math.min(parent.width-width-10,(root.trayService ? root.targetX : root.trayX)-width/2)) : root.presentedPanel==="context" || root.presentedPanel==="windows" ? Math.max(10,Math.min(parent.width-width-10,root.targetX-width/2)) : parent.width-width-12-root.edgeMargin
                y: root.presentedPanel==="settings" ? Math.max(10,(parent.height-root.barInset-height)/2) : parent.height-root.barInset-height-8
                sourceComponent: ({start:startMenu,search:searchMenu,settings:settingsPanel,shortcuts:shortcutsPanel,quick:quick,calendar:calendar,context:context,windows:windows,workspaces:workspaces,taskview:taskView,barContext:barContext,tray:tray})[root.presentedPanel] || null
                onLoaded: if(root.presentedPanel==="start" || root.presentedPanel==="search") item.focusSearch()
                onStatusChanged: {
                    if(status===Loader.Ready && settingsStore.value.animations && !R.Perf.reduceMotion) appear.restart()
                    else opacity=1
                }
                NumberAnimation { id: disappear; target: content; property: "opacity"; to: 0; duration: 120; easing.type: Easing.InCubic }
                NumberAnimation { id: appear; target: content; property: "opacity"; from: 0.65; to: 1; duration: 180; easing.type: Easing.OutCubic }
            }
            Component { id: startMenu; S.StartMenu { prefs: settingsStore; colors: scheme; output: root.output; onCloseRequested: root.close(); onSettingsRequested: root.panel="settings" } }
            Component { id: searchMenu; S.SearchPanel { prefs: settingsStore; colors: scheme; onCloseRequested: root.close(); onSettingsRequested: root.panel="settings"; onTopicRequested: id=> { root.settingsTopic=id; root.panel="settings" } } }
            Component { id: settingsPanel; S.SettingsPanel { prefs: settingsStore; colors: scheme; initialTopic: root.settingsTopic; onCloseRequested: root.close(); onShortcutsRequested: root.panel="shortcuts" } }
            Component { id: shortcutsPanel; S.ShortcutsPanel { colors: scheme; output: root.output; onCloseRequested: root.close() } }
            Component { id: quick; S.QuickPanel { colors: scheme; prefs: settingsStore; output: root.output; onCloseRequested: root.close(); onSettingsRequested: root.panel="settings" } }
            Component { id: calendar; S.CalendarPanel { colors: scheme } }
            Component {
                id: context
                Rectangle {
                    implicitHeight: actions.implicitHeight+12; color: scheme.panel; radius: 7; border.color: scheme.border
                    MouseArea { anchors.fill: parent }
                    Column {
                        id: actions; anchors.fill: parent; anchors.margins: 6
                        S.Tile { colors: scheme; width: parent.width; text: R.Dock.entryFor(root.targetApp)?.name || root.targetApp; glyph: "open_in_new"; onClicked: { root.launch(root.targetApp); root.close() } }
                        S.Tile { colors: scheme; width: parent.width; text: settingsStore.taskPins.includes(root.targetApp) ? "Unpin from taskbar" : "Pin to taskbar"; glyph: "push_pin"; onClicked: { settingsStore.togglePin(root.targetApp,true); root.close() } }
                        S.Tile { colors: scheme; width: parent.width; visible: settingsStore.taskPins.includes(root.targetApp); text: "Move left"; glyph: "arrow_back"; onClicked: settingsStore.movePin(root.targetApp,-1) }
                        S.Tile { colors: scheme; width: parent.width; visible: settingsStore.taskPins.includes(root.targetApp); text: "Move right"; glyph: "arrow_forward"; onClicked: settingsStore.movePin(root.targetApp,1) }
                        S.Tile { colors: scheme; width: parent.width; visible: R.Dock.countFor(root.targetApp)>0; text: "Close windows"; glyph: "close"; onClicked: { R.Dock.closeAll(root.targetApp); root.close() } }
                    }
                }
            }
            Component {
                id: windows
                Rectangle {
                    implicitHeight: Math.min(360,windowList.count*43+14); color: scheme.panel; radius: 7; border.color: scheme.border
                    MouseArea { anchors.fill: parent }
                    ListView {
                        id: windowList; anchors.fill: parent; anchors.margins: 7; clip: true
                        model: Wm.windows.filter(w=>R.Dock.sameApp(R.Dock.classOf(w),root.targetApp))
                        delegate: S.Tile { required property var modelData; colors: scheme; width: windowList.width; height: 43; text: String(modelData.title || root.targetApp).slice(0,31); glyph: "web_asset"; onClicked: { Wm.focusWindow(modelData.id); root.close() } }
                    }
                }
            }
            Component {
                id: workspaces
                Rectangle {
                    implicitHeight: Math.min(360,wsList.count*43+50); color: scheme.panel; radius: 8; border.color: scheme.border
                    MouseArea { anchors.fill: parent }
                    Text { x: 16; y: 12; text: "Desktops"; color: scheme.ink; font.pixelSize: 15; font.weight: Font.DemiBold }
                    ListView {
                        id: wsList; anchors.fill: parent; anchors.margins: 8; anchors.topMargin: 40; clip: true
                        model: root.localWorkspaces
                        delegate: S.Tile { required property var modelData; colors: scheme; width: wsList.width; height: 43; text: "Desktop "+modelData.name; glyph: "desktop_windows"; selected: modelData.active; onClicked: { Wm.focusWorkspace(String(modelData.id)); root.close() } }
                    }
                }
            }
            Component {
                id: taskView
                S.TaskView { colors: scheme; workspaces: root.localWorkspaces; windows: Wm.windows; output: root.output; onCloseRequested: root.close() }
            }
            Component {
                id: barContext
                Rectangle {
                    implicitHeight: 52; radius: 7; color: scheme.panel; border.color: scheme.border
                    MouseArea { anchors.fill: parent }
                    S.Tile {
                        anchors.fill: parent; anchors.margins: 6; colors: scheme
                        glyph: "settings"; text: "Taskbar settings"
                        onClicked: { root.settingsTopic="taskbar"; root.panel="settings" }
                    }
                }
            }
            Component { id: tray; S.TrayPanel { colors: scheme; items: root.hiddenTrayItems; pinnedItems: settingsStore.value.visibleTray; visibleCount: root.visibleTrayItems.length; initialService: root.trayService; onPinRequested: item=>root.toggleTray(item); onCloseRequested: root.close() } }
        }
    }
    PanelWindow {
        id: previewWindow
        screen: root.modelData
        visible: root.previewApp!=="" && root.previewWindows.length>0 && root.panel===""
        color: "transparent"
        anchors { bottom: true; left: true }
        margins.bottom: root.barInset+6
        margins.left: Math.max(5,Math.min((root.modelData?.width || 1920)-implicitWidth-5,root.hoverX-implicitWidth/2))
        implicitWidth: Math.min((root.modelData?.width || 1920)-10,root.previewWindows.length*212+12)
        implicitHeight: 166
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "glasspane-preview"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
        Rectangle {
            anchors.fill: parent; radius: 7; color: scheme.panel; border.color: scheme.border
            HoverHandler { id: previewHover; onHoveredChanged: if(hovered) hidePreview.stop(); else if(!root.hoverApp) hidePreview.restart() }
            ListView {
                id: previews
                anchors.fill: parent; anchors.margins: 6; orientation: ListView.Horizontal; clip: true; spacing: 4
                model: previewWindow.visible ? root.previewWindows : []
                delegate: Button {
                    id: win
                    required property var modelData
                    width: 208; height: previews.height; hoverEnabled: true
                    background: Rectangle { radius: 4; color: win.hovered ? scheme.hover : scheme.field }
                    contentItem: Item {
                        S.Icon { x: 5; y: 3; width: 16; height: 16; appId: root.previewApp }
                        Text { x: 26; y: 4; width: parent.width-55; text: win.modelData.title || root.previewApp; color: scheme.ink; font.pixelSize: 11; elide: Text.ElideRight }
                        Rectangle {
                            anchors.left: parent.left; anchors.right: parent.right; anchors.bottom: parent.bottom; anchors.top: parent.top; anchors.topMargin: 25
                            color: scheme.panel; radius: 3; clip: true
                            S.Icon { anchors.centerIn: parent; width: 38; height: 38; appId: root.previewApp }
                            ScreencopyView { id: capture; anchors.fill: parent; captureSource: win.modelData.toplevel || null; live: false; visible: capture.hasContent }
                        }
                        S.TaskButton { anchors.right: parent.right; anchors.top: parent.top; width: 23; height: 23; colors: scheme; hint: "Close window"; contentItem: Item { S.SystemIcon { anchors.centerIn: parent; name: "close"; dark: scheme.dark; width: 12; height: 12 } } onClicked: Wm.closeWindow(win.modelData.id) }
                    }
                    onClicked: { Wm.focusWindow(modelData.id); root.previewApp=""; root.hoverApp="" }
                }
            }
        }
    }
}
