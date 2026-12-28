import inir
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.common.functions
import inir.services
import inir.modules.ii.sidebarRight.calendar
import inir.modules.ii.sidebarRight.todo
import inir.modules.ii.sidebarRight.pomodoro
import inir.modules.ii.sidebarRight.notepad
import inir.modules.ii.sidebarRight.calculator
import inir.modules.ii.sidebarRight.sysmon
import inir.modules.ii.sidebarRight.screenTime
import inir.modules.ii.sidebarRight.events
import inir.modules.ii.sidebarRight.weather
import QtQuick
import QtQuick.Layouts
// import Qt5Compat.GraphicalEffects // Might not be available, using standard Rectangle gradient instead

Rectangle {
    id: root
    radius: Appearance.zzzEverywhere ? Appearance.zzz.cardRadius
        : Appearance.angelEverywhere ? Appearance.angel.roundingNormal
        : Appearance.inirEverywhere ? Appearance.inir.roundingNormal
        : Appearance.rounding.normal
    Behavior on radius {
        enabled: Appearance.animationsEnabled
        NumberAnimation { duration: Appearance.animation.elementMoveFast.duration; easing.type: Appearance.animation.elementMoveFast.type; easing.bezierCurve: Appearance.animation.elementMoveFast.bezierCurve }
    }
    color: Appearance.zzzEverywhere ? "transparent"
         : Appearance.angelEverywhere ? Appearance.angel.colGlassCard
         : Appearance.inirEverywhere ? Appearance.inir.colLayer1
         : Appearance.auroraEverywhere ? "transparent"
         : Appearance.editorialEverywhere && Appearance.editorial.sidebarFullGlass ? Appearance.editorial.glassPaper
         : Appearance.colors.colLayer1
    Behavior on color {
        enabled: Appearance.colourFades
        ColorAnimation { duration: Appearance.animation.elementMoveFast.duration; easing.type: Appearance.animation.elementMoveFast.type; easing.bezierCurve: Appearance.animation.elementMoveFast.bezierCurve }
    }
    border.width: Appearance.zzzEverywhere ? 0 : (Appearance.angelEverywhere ? 0
        : (Appearance.inirEverywhere ? 1
            : Appearance.editorialEverywhere && Appearance.editorial.sidebarFullGlass ? 1 : 0))
    Behavior on border.width {
        enabled: Appearance.animationsEnabled
        NumberAnimation { duration: Appearance.animation.elementMoveFast.duration; easing.type: Appearance.animation.elementMoveFast.type; easing.bezierCurve: Appearance.animation.elementMoveFast.bezierCurve }
    }
    border.color: Appearance.zzzEverywhere ? "transparent"
        : Appearance.angelEverywhere ? "transparent"
        : Appearance.inirEverywhere ? Appearance.inir.colBorder
        : Appearance.editorialEverywhere && Appearance.editorial.sidebarFullGlass
            ? Qt.alpha(Appearance.editorial.edge, 0.28) : "transparent"
    Behavior on border.color {
        enabled: Appearance.colourFades
        ColorAnimation { duration: Appearance.animation.elementMoveFast.duration; easing.type: Appearance.animation.elementMoveFast.type; easing.bezierCurve: Appearance.animation.elementMoveFast.bezierCurve }
    }
    clip: true

    AngelPartialBorder { targetRadius: root.radius; coverage: 0.5 }
    visible: tabs.length > 0
    implicitHeight: (tabs.length > 0) ? (collapsed ? collapsedBottomWidgetGroupRow.implicitHeight : bottomWidgetGroupRow.implicitHeight) : 0

    Behavior on implicitHeight {
        enabled: Appearance.animationsEnabled
        animation: NumberAnimation { duration: Appearance.animation.elementResize.duration; easing.type: Appearance.animation.elementResize.type; easing.bezierCurve: Appearance.animation.elementResize.bezierCurve }
    }
    property int selectedTab: Persistent.states?.sidebar?.bottomGroup?.tab ?? 0
    property bool collapsed: Persistent.states?.sidebar?.bottomGroup?.collapsed ?? false
    
    property var allTabs: [
        {"type": "calendar", "name": Translation.tr("Calendar"), "icon": "calendar_month", "widget": calendarWidget},
        {"type": "events", "name": Translation.tr("Events"), "icon": "event_upcoming", "widget": eventsWidgetComponent},
        {"type": "todo", "name": Translation.tr("To Do"), "icon": "done_outline", "widget": todoWidget},
        {"type": "notepad", "name": Translation.tr("Notepad"), "icon": "edit_note", "widget": notepadWidget},
        {"type": "calculator", "name": Translation.tr("Calc"), "icon": "calculate", "widget": calculatorWidget},
        {"type": "sysmon", "name": Translation.tr("System"), "icon": "monitor_heart", "widget": sysMonWidget},
        {"type": "weather", "name": Translation.tr("Weather"), "icon": "light_mode", "widget": weatherWidget},
        {"type": "timer", "name": Translation.tr("Timer"), "icon": "schedule", "widget": pomodoroWidget},
        {"type": "screentime", "name": Translation.tr("Screen Time"), "icon": "av_timer", "widget": screenTimeWidget},
    ]

    property int configVersion: 0
    Connections {
        target: Config
        function onConfigChanged() { root.configVersion++ }
    }

    function handleRequestedWidget(): void {
        const w = GlobalStates.sidebarRightRequestedWidget
        if (!w) return
        const idx = root.tabs.findIndex(t => t.type === w)
        if (idx !== -1) {
            root.setCollapsed(false)
            Persistent.states.sidebar.bottomGroup.tab = idx
        }
        GlobalStates.sidebarRightRequestedWidget = ""
    }

    Component.onCompleted: handleRequestedWidget()

    Connections {
        target: GlobalStates
        function onSidebarRightRequestedWidgetChanged() {
            root.handleRequestedWidget()
        }
    }

    // Signals consumed by SidebarRightContent.
    signal openEventsDialog(var editEvent)
    signal requestExpand(string widgetType)
    readonly property string activeTabType: root.tabs[root.selectedTab]?.type ?? ""

    // Events component
    Component {
        id: eventsWidgetComponent
        EventsWidget {
            showExpandButton: true
            anchors.fill: parent
            anchors.margins: 5
            onOpenEventsDialog: (editEvent) => root.openEventsDialog(editEvent)
            onRequestExpand: root.requestExpand("events")
        }
    }

    readonly property var enabledWidgets: {
        root.configVersion // Force dependency
        return Config.options?.material?.sidebar?.right?.enabledWidgets ?? ["calendar", "todo", "notepad", "calculator", "sysmon", "weather", "timer"]
    }

    // Installed widgets with a Material sidebar face for this side (widget.json "ii", slot "sidebar.right" or none),
    // offered as tabs the person turns on in Settings › Sidebars, like the built-in ones.
    readonly property var hubTabs: CustomWidgets.ready ? CustomWidgets.widgets.filter(widget => {
        const face = widget.faces?.ii
        const slots = Array.from(face?.slots ?? [])
        return String(face?.path ?? "").length > 0 && (slots.length === 0 || slots.includes("sidebar.right"))
    }).map(widget => ({ "type": "custom." + widget.id, "name": widget.name, "icon": widget.icon, "source": widget.faces.ii.path })) : []

    property var tabs: allTabs.concat(hubTabs).filter(tab => {
        if (tab.type === "screentime" && !(Config.options?.screenTime?.enable ?? false))
            return false
        return enabledWidgets.includes(tab.type)
    })

    property string currentTabType: ""
    onSelectedTabChanged: {
        if (tabs[selectedTab]) currentTabType = tabs[selectedTab].type
    }

    onTabsChanged: {
        // Try to restore previous selection by type
        if (currentTabType) {
            const newIndex = tabs.findIndex(t => t.type === currentTabType)
            if (newIndex !== -1) {
                const currentTab = Persistent.states?.sidebar?.bottomGroup?.tab ?? 0
                if (currentTab !== newIndex) {
                    Persistent.states.sidebar.bottomGroup.tab = newIndex
                }
                return
            }
        }

        // If not found or no previous selection, clamp index
        const currentTab = Persistent.states?.sidebar?.bottomGroup?.tab ?? 0
        if (currentTab >= tabs.length) {
            Persistent.states.sidebar.bottomGroup.tab = Math.max(0, tabs.length - 1)
        }

        // Update current type for the new selection (fallback)
        const safeTab = Persistent.states?.sidebar?.bottomGroup?.tab ?? 0
        if (tabs[safeTab]) {
            currentTabType = tabs[safeTab].type
        }
    }


    function focusActiveItem() {
        // Find the current tab item in the StackLayout and force focus on its loaded widget
        for (var i = 0; i < tabStack.children.length; i++) {
            var child = tabStack.children[i]
            if (child.tabIndex === root.selectedTab && child.tabLoader && child.tabLoader.item) {
                child.tabLoader.item.forceActiveFocus()
                break
            }
        }
    }

    function setCollapsed(state: bool): void {
        const next = Boolean(state)
        if ((Persistent.states?.sidebar?.bottomGroup?.collapsed ?? false) === next)
            return
        Persistent.states.sidebar.bottomGroup.collapsed = next
        if (!next) Qt.callLater(root.focusActiveItem)
    }

    // Scroll navigation for tabs
    WheelHandler {
        target: root
        enabled: !root.collapsed
        orientation: Qt.Vertical
        onWheel: (event) => {
            if (event.angleDelta.y < 0) {
                Persistent.states.sidebar.bottomGroup.tab = Math.min(root.selectedTab + 1, root.tabs.length - 1)
            } else if (event.angleDelta.y > 0) {
                Persistent.states.sidebar.bottomGroup.tab = Math.max(root.selectedTab - 1, 0)
            }
        }
    }

    // The thing when collapsed
    Item {
        id: collapsedBottomWidgetGroupRow
        anchors.fill: parent
        implicitHeight: Math.max(collapsedExpandButton.implicitHeight + 20, collapsedSummary.implicitHeight + 20)
        opacity: collapsed ? 1 : 0
        visible: opacity > 0
        Behavior on opacity {
            enabled: Appearance.animationsEnabled
            NumberAnimation {
                id: collapsedBottomWidgetGroupRowFade
                duration: Appearance.animation.elementMove.duration / 2
                easing.type: Appearance.animation.elementMove.type
                easing.bezierCurve: Appearance.animation.elementMove.bezierCurve
            }
        }

        CalendarHeaderButton {
            id: collapsedExpandButton
            anchors.left: parent.left
            anchors.leftMargin: 25
            anchors.verticalCenter: parent.verticalCenter
            forceCircle: true
            downAction: () => {
                root.setCollapsed(false)
            }
            contentItem: Item {
                MaterialSymbol {
                    anchors.centerIn: parent
                    text: "keyboard_arrow_up"
                    iconSize: Appearance.font.pixelSize.larger
                    color: Appearance.zzzEverywhere ? Appearance.zzz.ink : Appearance.inirEverywhere ? Appearance.inir.colText : Appearance.colors.colOnLayer1
                    Behavior on color {
                        enabled: Appearance.colourFades
                        ColorAnimation { duration: Appearance.animation.elementMoveFast.duration; easing.type: Appearance.animation.elementMoveFast.type; easing.bezierCurve: Appearance.animation.elementMoveFast.bezierCurve }
                    }
                }
            }
        }

        StyledText {
            id: collapsedSummary
            property int remainingTasks: Todo.list.filter(task => !task.done).length;
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.verticalCenter: parent.verticalCenter
            text: Translation.tr("%1   •   %2 tasks").arg(DateTime.collapsedCalendarFormat).arg(remainingTasks)
            font.pixelSize: Appearance.font.pixelSize.large
            font.family: Appearance.zzzEverywhere ? Appearance.font.family.numbers : Appearance.font.family.main
            color: Appearance.zzzEverywhere ? Appearance.zzz.ink : Appearance.inirEverywhere ? Appearance.inir.colText : Appearance.colors.colOnLayer1
            Behavior on color {
                enabled: Appearance.colourFades
                ColorAnimation { duration: Appearance.animation.elementMoveFast.duration; easing.type: Appearance.animation.elementMoveFast.type; easing.bezierCurve: Appearance.animation.elementMoveFast.bezierCurve }
            }
        }
    }

    // The thing when expanded
    RowLayout {
        id: bottomWidgetGroupRow

        opacity: collapsed ? 0 : 1
        visible: opacity > 0
        Behavior on opacity {
            enabled: Appearance.animationsEnabled
            NumberAnimation {
                id: bottomWidgetGroupRowFade
                duration: Appearance.animation.elementMove.duration / 2
                easing.type: Appearance.animation.elementMove.type
                easing.bezierCurve: Appearance.animation.elementMove.bezierCurve
            }
        }

        anchors.fill: parent
        spacing: 10

        // Navigation rail
        Item {
            Layout.fillHeight: true
            Layout.fillWidth: false
            Layout.leftMargin: 10
            Layout.topMargin: 10
            implicitWidth: tabBar.implicitWidth + 5

            // Collapse button (Fixed at top)
            CalendarHeaderButton {
                id: collapseBtn
                visible: true
                height: implicitHeight
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.top: parent.top
                anchors.left: undefined
                anchors.leftMargin: 0
                forceCircle: true
                // Bgless: nav-rail icon button shows only the colored symbol at rest;
                // a plate would read as the wrong "groove" background. Hover keeps feedback.
                colBackground: "transparent"
                downAction: () => {
                    root.setCollapsed(true)
                }
                contentItem: Item {
                    MaterialSymbol {
                        anchors.centerIn: parent
                        text: "keyboard_arrow_down"
                        iconSize: Appearance.font.pixelSize.larger
                        color: Appearance.zzzEverywhere ? Appearance.zzz.ink : Appearance.inirEverywhere ? Appearance.inir.colText : Appearance.colors.colOnLayer1
                        Behavior on color {
                            enabled: Appearance.colourFades
                            ColorAnimation { duration: Appearance.animation.elementMoveFast.duration; easing.type: Appearance.animation.elementMoveFast.type; easing.bezierCurve: Appearance.animation.elementMoveFast.bezierCurve }
                        }
                    }
                }
            }

            // Scrollable tab buttons
            Flickable {
                id: railFlickable
                anchors.top: collapseBtn.bottom
                anchors.topMargin: 4
                anchors.bottom: parent.bottom
                anchors.left: parent.left
                anchors.right: parent.right

                contentHeight: tabColumn.implicitHeight
                clip: true
                // Only steal drags when there's actually something to scroll —
                // otherwise the Flickable eats quick taps on the nav icons and the
                // section doesn't open. (No visible plate now, so misses are obvious.)
                interactive: contentHeight > height
                pressDelay: 0

                ColumnLayout {
                    id: tabColumn
                    width: parent.width
                    y: Math.max(0, (railFlickable.height - implicitHeight) / 2)
                    spacing: 0

                    NavigationRailTabArray {
                        id: tabBar
                        Layout.alignment: Qt.AlignLeft
                        Layout.leftMargin: 5
                        // Keep the rail geometry independent from the active widget.
                        Layout.topMargin: 0
                        currentIndex: root.selectedTab
                        expanded: false
                        Repeater {
                            model: root.tabs
                            NavigationRailButton {
                                showToggledHighlight: false
                                toggled: root.selectedTab == index
                                buttonText: modelData.name
                                buttonIcon: modelData.icon
                                onPressed: {
                                    Persistent.states.sidebar.bottomGroup.tab = index
                                }
                            }
                        }
                    }
                }
            }

            // Gradient fades - Top
            Rectangle {
                anchors.top: railFlickable.top
                anchors.left: railFlickable.left
                anchors.right: railFlickable.right
                height: 20
                opacity: (railFlickable.contentY > 0 && !Appearance.auroraEverywhere && !Appearance.zzzEverywhere) ? 1 : 0
                visible: opacity > 0
                Behavior on opacity { enabled: Appearance.animationsEnabled; NumberAnimation { duration: Appearance.animation.elementMoveFast.duration; easing.type: Easing.OutCubic } }
                gradient: Gradient {
                    GradientStop {
                        position: 0.0
                        color: Appearance.zzzEverywhere ? Appearance.zzz.chrome : Appearance.angelEverywhere ? Appearance.angel.colGlassCard : Appearance.inirEverywhere ? Appearance.inir.colLayer1 : Appearance.colors.colLayer1
                        Behavior on color { enabled: Appearance.colourFades; ColorAnimation { duration: Appearance.animation.elementMoveFast.duration; easing.type: Appearance.animation.elementMoveFast.type; easing.bezierCurve: Appearance.animation.elementMoveFast.bezierCurve } }
                    }
                    GradientStop { position: 1.0; color: "transparent" }
                }
            }

            // Gradient fades - Bottom
            Rectangle {
                anchors.bottom: railFlickable.bottom
                anchors.left: railFlickable.left
                anchors.right: railFlickable.right
                height: 20
                opacity: (railFlickable.contentHeight > railFlickable.height && railFlickable.contentY < (railFlickable.contentHeight - railFlickable.height) && !Appearance.auroraEverywhere && !Appearance.zzzEverywhere) ? 1 : 0
                visible: opacity > 0
                Behavior on opacity { enabled: Appearance.animationsEnabled; NumberAnimation { duration: Appearance.animation.elementMoveFast.duration; easing.type: Easing.OutCubic } }
                gradient: Gradient {
                    GradientStop { position: 0.0; color: "transparent" }
                    GradientStop {
                        position: 1.0
                        color: Appearance.zzzEverywhere ? Appearance.zzz.chrome : Appearance.angelEverywhere ? Appearance.angel.colGlassCard : Appearance.inirEverywhere ? Appearance.inir.colLayer1 : Appearance.colors.colLayer1
                        Behavior on color { enabled: Appearance.colourFades; ColorAnimation { duration: Appearance.animation.elementMoveFast.duration; easing.type: Appearance.animation.elementMoveFast.type; easing.bezierCurve: Appearance.animation.elementMoveFast.bezierCurve } }
                    }
                }
            }
        }

        // Content area. Height must go through Layout.preferredHeight (not a raw
        // height binding the RowLayout fights): it feeds the row's implicitHeight,
        // which feeds the group's implicitHeight, which sizes the whole panel when
        // the collapse-when-empty mode shrinks the sidebar. A raw height binding
        // painted this tall but reported ~0, so the shrunken panel clipped the group.
        StackLayout {
            id: tabStack
            Layout.fillWidth: true
            Layout.preferredHeight: (tabs.length > 0) ? Math.max(300, ...tabStack.children.map(child => child.tabLoader?.item?.implicitHeight || child.tabLoader?.implicitHeight || 0)) : 0
            Layout.alignment: Qt.AlignVCenter
            property int realIndex: root.selectedTab
            property int animationDuration: Appearance.animation.elementMoveFast.duration * 1.5
            currentIndex: root.selectedTab

            // Switch the tab on halfway of the anim duration
            Connections {
                target: root
                function onSelectedTabChanged() {
                    delayedStackSwitch.start()
                    tabStack.realIndex = root.selectedTab
                    Qt.callLater(() => root.focusActiveItem())
                }
            }
            Timer {
                id: delayedStackSwitch
                interval: tabStack.animationDuration / 2
                repeat: false
                onTriggered: {
                    tabStack.currentIndex = root.selectedTab
                }
            }

            Repeater {
                model: tabs
                Item {
                    id: tabItem
                    property int tabIndex: index
                    property string tabType: modelData.type
                    property int animDistance: 5
                    property var tabLoader: tabLoader
                    // A tab is built the first time it is shown and kept: building all of them made the sidebar's
                    // first open 4.9k objects and half a second (the compact layout already loads by section).
                    readonly property bool current: root.selectedTab === tabItem.tabIndex
                    property bool seen: false
                    onCurrentChanged: if (current) seen = true
                    Component.onCompleted: seen = current
                    // Opacity: show up only when being animated to
                    opacity: (tabStack.currentIndex === tabItem.tabIndex && tabStack.realIndex === tabItem.tabIndex) ? 1 : 0
                    // Y: animate both outgoing and incoming tabs
                    y: (tabStack.realIndex === tabItem.tabIndex) ? 0 : (tabStack.realIndex < tabItem.tabIndex) ? animDistance : -animDistance
                    Behavior on opacity {
                        enabled: Appearance.animationsEnabled
                        NumberAnimation {
                            duration: tabStack.animationDuration / 2
                            easing.type: Easing.OutCubic
                        }
                    }
                    Behavior on y {
                        enabled: Appearance.animationsEnabled
                        NumberAnimation {
                            duration: tabStack.animationDuration
                            easing.type: Easing.OutExpo
                        }
                    }
                    Loader {
                        id: tabLoader
                        anchors.fill: parent
                        active: tabItem.current || tabItem.seen
                        // A hub widget's face loads from its folder and is hidden while its tab is not the one shown.
                        sourceComponent: modelData.source ? Qt.createComponent(modelData.source) : modelData.widget
                        visible: !modelData.source || tabItem.opacity > 0
                        focus: root.selectedTab === tabItem.tabIndex
                        onLoaded: {
                            if (item.hasOwnProperty("iiSlot"))
                                item.iiSlot = "sidebar.right"
                        }
                    }
                }
            }
        }
    }

    // Navigate to Events tab by type
    function switchToEventsTab(): void {
        const eventsIndex = root.tabs.findIndex(t => t.type === "events")
        if (eventsIndex !== -1) {
            Persistent.states.sidebar.bottomGroup.tab = eventsIndex
        }
    }

    // Calendar component
    Component {
        id: calendarWidget

        CalendarWidget {
            anchors.fill: parent
            anchors.margins: 5
            onDayWithEventsClicked: (date) => root.switchToEventsTab()
            onOpenEventsDialog: (editEvent) => root.openEventsDialog(editEvent)
            onRequestExpand: root.requestExpand("calendar")
        }
    }

    // To Do component
    Component {
        id: todoWidget
        TodoWidget {
            anchors.fill: parent
            anchors.margins: 5
            onRequestExpand: root.requestExpand("todo")
        }
    }

    // Notepad component
    Component {
        id: notepadWidget
        NotepadWidget {
            anchors.fill: parent
            anchors.margins: 5
        }
    }

    // Calculator component
    Component {
        id: calculatorWidget
        CalculatorWidget {
            compactMode: false
            centerContentVertically: false
            expandedInPanel: root.currentTabType === "calculator"
            anchors.fill: parent
            anchors.margins: 5
        }
    }

    // SysMon component
    Component {
        id: sysMonWidget
        SysMonWidget {
            anchors.fill: parent
            anchors.margins: 5
        }
    }

    // Pomodoro component
    Component {
        id: pomodoroWidget
        PomodoroWidget {
            anchors.fill: parent
            anchors.margins: 5
        }
    }

    // Screen Time component
    Component {
        id: screenTimeWidget
        ScreenTimeWidget {
            anchors.fill: parent
            anchors.margins: 5
        }
    }

    // Weather component — reports NO implicit height so it never drives the
    // shared bottom-group height (which is max() across all tabs). It fills the
    // group's default height and scrolls its content internally.
    Component {
        id: weatherWidget
        StyledFlickable {
            anchors.fill: parent
            anchors.margins: 5
            contentHeight: weatherDetail.implicitHeight
            clip: true
            WeatherDetailWidget {
                id: weatherDetail
                width: parent.width
            }
        }
    }
}
