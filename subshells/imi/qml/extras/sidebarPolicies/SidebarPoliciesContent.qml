import "../.."
import "../../shared/services"
import "../../shared/common"
import "../../shared/common/widgets"
import QtQuick
import shell.barkit as HyperionShape
import QtQuick.Controls
import QtQuick.Layouts
import Qt5Compat.GraphicalEffects
import Qt.labs.synchronizer
import "../../shared/common/functions"
import "phone"

Item {
    id: root
    required property var scopeRoot
    property int sidebarPadding: 12
    anchors.fill: parent
    property var visitedTabs: ({})

    // "Keep left sidebar loaded" has to reach the tab contents, not just the window:
    // the per-tab Loaders below are what actually hold the Phone/AI/etc. trees, so
    // gating them on sidebarLeftOpen alone threw away every open subpage on close.
    readonly property bool keepLoaded: Config.ready && Config.options.sidebar.keepLeftSidebarLoaded
    // Config and Persistent load independently. Before both are ready,
    // Persistent.states.sidebar.policies.tab is only the QML default (0), so
    // activating the current Loader here can construct Intelligence and then
    // retain it as the "previous" tab when the real saved tab arrives.
    // Wait for the real state before creating any tab tree.
    readonly property bool tabsReady: Config.ready && Persistent.ready
    property bool tabsInitialized: false
    readonly property bool tabsWanted: (GlobalStates.sidebarLeftOpen || root.keepLoaded)
        && root.tabsReady && root.tabsInitialized
    function cycleTab(direction) {
        if (root.tabCount <= 1)
            return;
        const next = (tabBar.currentIndex + direction + root.tabCount) % root.tabCount;
        tabBar.setCurrentIndex(next);
    }

    /** Answers a navigation request left by something outside the sidebar —
     *  an IPC call, a keybind — once the tabs actually exist. */
    function applyTabRequest(): void {
        const wanted = GlobalStates.policiesRequestTabIcon;
        if (!wanted || !root.tabsReady)
            return;
        const index = root.activeTabs.findIndex(t => t.icon === wanted);
        GlobalStates.policiesRequestTabIcon = "";
        if (index < 0)
            return;
        Persistent.states.sidebar.policies.tab = index;
        if (tabBar.currentIndex !== index)
            tabBar.setCurrentIndex(index);
    }

    Connections {
        target: GlobalStates
        function onPoliciesRequestTabIconChanged(): void {
            root.applyTabRequest();
        }
    }


    // Policy controls must be handled at the content boundary as well as by
    // the surrounding PanelWindow/TopLayer. The active tab can contain a
    // TextEdit, which otherwise consumes Ctrl+D/P/O before the window-level
    // Keys handler sees it.
    Keys.priority: Keys.BeforeItem
    Keys.onPressed: event => {
        if ((event.modifiers & Qt.ControlModifier) === 0)
            return;

        const controller = root.scopeRoot;
        if (event.key === Qt.Key_O) {
            if (controller && typeof controller.togglePoliciesExtended === "function")
                controller.togglePoliciesExtended();
            else
                GlobalStates.policiesExtended = !GlobalStates.policiesExtended;
        } else if (event.key === Qt.Key_D) {
            if (controller && typeof controller.togglePoliciesDetach === "function")
                controller.togglePoliciesDetach();
            else
                GlobalStates.policiesDetached = !GlobalStates.policiesDetached;
        } else if (event.key === Qt.Key_P) {
            if (controller && typeof controller.togglePoliciesPin === "function")
                controller.togglePoliciesPin();
            else
                GlobalStates.policiesPinned = !GlobalStates.policiesPinned;
        } else if (event.key === Qt.Key_PageDown) {
            root.cycleTab(1);
        } else if (event.key === Qt.Key_PageUp) {
            root.cycleTab(-1);
        } else if (event.key === Qt.Key_Tab) {
            root.cycleTab((event.modifiers & Qt.ShiftModifier) ? -1 : 1);
        } else if (event.key === Qt.Key_Backtab) {
            root.cycleTab(-1);
        } else {
            return;
        }
        event.accepted = true;
    }

    // Toggles from Config
    property bool aiChatEnabled: SearchPanelRegistry.aiPolicyEnabled
    property bool translatorEnabled: Config.options.policies.translator !== 0
    property bool mediaEnabled: Config.options.policies.player !== 0
    property bool wallpapersEnabled: Config.options.policies.wallpapers !== 0
    property bool animeEnabled: Config.options.policies.weeb !== 0
    property bool animeCloset: Config.options.policies.weeb === 2
    property bool ankiEnabled: Config.options.policies.anki !== 0

    // Tab and Page mapping
    property var tabs: [
        {
            icon: "neurology",
            name: Translation.tr("Intelligence"),
            enabled: root.aiChatEnabled,
            component: aiChat
        },
        {
            icon: "translate",
            name: Translation.tr("Translator"),
            enabled: root.translatorEnabled,
            component: translator
        },
        {
            icon: "music_note",
            name: Translation.tr("Media"),
            enabled: root.mediaEnabled,
            component: media
        },
        {
            icon: "wallpaper",
            name: Translation.tr("Wallpapers"),
            enabled: root.wallpapersEnabled,
            component: wallpaperBrowser
        },
        {
            icon: "bookmark_heart",
            name: Translation.tr("Anime"),
            enabled: root.animeEnabled && !root.animeCloset,
            component: anime
        },
        {
            icon: "school",
            name: Translation.tr("Anki"),
            enabled: root.ankiEnabled,
            component: ankiStudy
        },
        {
            icon: "smartphone",
            name: Translation.tr("Phone"),
            enabled: Config.options.policies.phone !== 0,
            component: phonePlaceholder
        }
    ]

    property var activeTabs: tabs.filter(t => t.enabled)
    property var tabButtonList: activeTabs.map(t => ({
                icon: t.icon,
                name: t.name
            }))
    property int tabCount: activeTabs.length
    // Holds the previously-focused tab index so the bounce-in animation
    // (mirroring the Cheatsheet tab transition) knows the direction.
    property int _prevTabIndex: -1

    function initializeTabState() {
        if (!root.tabsReady || root.tabsInitialized)
            return;
        root.validateTabIndex();
        const savedTab = Number(Persistent.states.sidebar.policies.tab);
        const initialTab = root.tabCount > 0 && savedTab >= 0 && savedTab < root.tabCount ? savedTab : 0;
        root._prevTabIndex = initialTab;
        root.visitedTabs = {};
        if (root.tabCount > 0)
            root.visitedTabs[initialTab] = true;
        root.tabsInitialized = true;
    }

    onTabsReadyChanged: {
        root.initializeTabState();
        root.applyTabRequest();
    }

    function validateTabIndex() {
        if (!Persistent.ready)
            return;
        var t = Persistent.states.sidebar.policies.tab;
        if (tabCount > 0) {
            if (t < 0 || t >= tabCount) {
                Persistent.states.sidebar.policies.tab = 0;
            }
        } else {
            if (t !== 0) {
                Persistent.states.sidebar.policies.tab = 0;
            }
        }
    }

    onActiveTabsChanged: {
        root.validateTabIndex();
        root.initializeTabState();
    }

    Connections {
        target: Persistent
        function onReadyChanged() {
            root.validateTabIndex();
            root.initializeTabState();
        }
    }

    Connections {
        target: Persistent.states.sidebar.policies
        ignoreUnknownSignals: true
        function onTabChanged() {
            root.validateTabIndex();
        }
    }

    Connections {
        target: GlobalStates
        function onSidebarLeftOpenChanged() {
            if (!GlobalStates.sidebarLeftOpen && !root.keepLoaded) {
                root.visitedTabs = {};
            }
            if (GlobalStates.sidebarLeftOpen) {
                const animMultiplier = (Config.options && Config.options.appearance && Config.options.appearance.animationMultiplier !== undefined) ? Config.options.appearance.animationMultiplier : 1.0;
                if (animMultiplier <= 0.25) {
                    toolbarContainer.opacity = 1
                    toolbarTrans.x = 0
                    tabBar.opacity = 1
                    tabBarTrans.x = 0
                    return;
                }
                toolbarContainer.opacity = 0
                toolbarTrans.x = -80
                tabBar.opacity = 0
                tabBarTrans.x = -30

                toolbarEntranceAnim.stop()
                toolbarEntranceAnim.start()

                if (swipeView.currentItem && swipeView.currentItem.item && typeof swipeView.currentItem.item.triggerContentEntrance === "function") {
                    swipeView.currentItem.item.triggerContentEntrance();
                }
            }
        }
    }

    ParallelAnimation {
        id: toolbarEntranceAnim

        // Clean slide-in of navbar container from left-to-right (-80 -> 0)
        SequentialAnimation {
            PauseAnimation { duration: 30 }
            ParallelAnimation {
                NumberAnimation { target: toolbarContainer; property: "opacity"; to: 1.0; duration: 280; easing.type: Easing.OutCubic }
                NumberAnimation { target: toolbarTrans; property: "x"; to: 0; duration: 360; easing.type: Easing.OutCubic }
            }
        }

        // Staggered slide-in of tab buttons inside the navbar
        SequentialAnimation {
            PauseAnimation { duration: 90 }
            ParallelAnimation {
                NumberAnimation { target: tabBar; property: "opacity"; to: 1.0; duration: 250; easing.type: Easing.OutCubic }
                NumberAnimation { target: tabBarTrans; property: "x"; to: 0; duration: 320; easing.type: Easing.OutCubic }
            }
        }
    }

    function focusActiveItem() {
        if (swipeView.currentItem && swipeView.currentItem.item) {
            swipeView.currentItem.item.forceActiveFocus();
        }
    }

    // Nothing in the focus chain hands focus down to the tab contents, so the AI chat
    // input never gets it on its own. Focus it explicitly when the sidebar opens on that
    // tab, when the user switches to it, and when its Loader finishes activating.
    function focusAiInput() {
        if (!GlobalStates.sidebarLeftOpen) return;
        if (!root.activeTabs[swipeView.currentIndex] || root.activeTabs[swipeView.currentIndex].icon !== "neurology") return;
        if (swipeView.currentItem && swipeView.currentItem.item) {
            swipeView.currentItem.item.forceActiveFocus();
        }
    }

    // The Translator tab owns keyboard shortcuts that live on its root ("type /
    // to translate" and Ctrl+Enter to swap languages). Keys only reach that root
    // while it (or its input) holds active focus, so hand it focus the same way
    // the AI tab gets its composer focused.
    function focusTranslatorInput() {
        console.log("[TranslatorTest] focusTranslatorInput, tab icon:", root.activeTabs[swipeView.currentIndex]?.icon);
        if (!GlobalStates.sidebarLeftOpen) return;
        if (!root.activeTabs[swipeView.currentIndex] || root.activeTabs[swipeView.currentIndex].icon !== "translate") return;
        if (swipeView.currentItem && swipeView.currentItem.item) {
            swipeView.currentItem.item.forceActiveFocus();
        }
    }

    Connections {
        target: GlobalStates
        function onSidebarLeftOpenChanged() {
            if (GlobalStates.sidebarLeftOpen) {
                Qt.callLater(root.focusAiInput);
                Qt.callLater(root.focusTranslatorInput);
            }
        }
    }

    ColumnLayout {
        // Clip to the sidebar bounds. Without this, the Toolbar (with
        // Layout.alignment: Qt.AlignHCenter) overflows visibly past the sidebar
        // edges during width transitions, when the tab count changes at runtime,
        // or when translated strings are wider than the English defaults.
        clip: true
        anchors {
            fill: parent
            leftMargin: sidebarPadding
            rightMargin: sidebarPadding
            bottomMargin: sidebarPadding
            topMargin: sidebarPadding
        }
        spacing: sidebarPadding

        Item {
            id: toolbarContainer
            visible: activeTabs.length > 1
            Layout.alignment: Qt.AlignHCenter
            Layout.preferredHeight: mainToolbar.implicitHeight
            Layout.maximumWidth: parent.width - sidebarPadding * 2
            Layout.preferredWidth: Math.min(mainToolbar.implicitWidth, parent.width - sidebarPadding * 2)

            transform: Translate {
                id: toolbarTrans
                x: 0
            }

            // The fully labelled bar's width, measured off-screen so the real bar can
            // decide to fold without feeding its own width back into the decision.
            ToolbarTabBar {
                id: tabBarMeasure
                visible: false
                requestOnly: true
                tabButtonList: root.tabButtonList
            }

            Toolbar {
                id: mainToolbar
                anchors.fill: parent
                enableShadow: false
                colBackground: Appearance.colors.colLayer3
                ToolbarTabBar {
                    id: tabBar
                    Layout.alignment: Qt.AlignHCenter
                    tabButtonList: root.tabButtonList
                    // Every label at once only while they fit; past that the inactive
                    // tabs fold to their icon and the current one keeps its name.
                    collapseInactiveLabels: tabBarMeasure.implicitWidth + mainToolbar.padding * 2 > toolbarContainer.Layout.maximumWidth
                    currentIndex: Persistent.states.sidebar.policies.tab

                    transform: Translate {
                        id: tabBarTrans
                        x: 0
                    }

                    onCurrentIndexChanged: {
                        if (currentIndex >= 0 && currentIndex < root.tabCount && Persistent.states.sidebar.policies.tab !== currentIndex) {
                            Persistent.states.sidebar.policies.tab = currentIndex;
                        }
                    }
                }
            }
        }

        HyperionShape.StyleRect {
            Layout.fillWidth: true
            Layout.fillHeight: true
            radius: Appearance.rounding.normal
            color: "transparent"

            StackLayout {
                id: swipeView
                anchors.fill: parent
                currentIndex: (root.tabsInitialized && root.tabCount > 0 && Persistent.states.sidebar.policies.tab >= 0 && Persistent.states.sidebar.policies.tab < root.tabCount)
                    ? Persistent.states.sidebar.policies.tab
                    : 0

                readonly property int count: root.tabCount
                readonly property Item currentItem: (count > 0 && currentIndex >= 0 && tabRepeater)
                    ? tabRepeater.itemAt(currentIndex)
                    : null

                Connections {
                    target: Persistent.states.sidebar.policies
                    function onTabChanged() {
                        if (swipeView.currentIndex !== Persistent.states.sidebar.policies.tab && Persistent.states.sidebar.policies.tab >= 0 && Persistent.states.sidebar.policies.tab < swipeView.count) {
                            swipeView.currentIndex = Persistent.states.sidebar.policies.tab;
                        }
                    }
                }

                onCurrentIndexChanged: {
                    if (!root.tabsInitialized)
                        return;
                    if (currentIndex >= 0 && currentIndex < root.tabCount && Persistent.states.sidebar.policies.tab !== currentIndex) {
                        Persistent.states.sidebar.policies.tab = currentIndex;
                    }
                    Qt.callLater(() => {
                        root._prevTabIndex = currentIndex;
                    });

                    if (currentIndex >= 0) {
                        var visited = {};
                        visited[currentIndex] = true;
                        if (root._prevTabIndex >= 0 && root._prevTabIndex !== currentIndex)
                            visited[root._prevTabIndex] = true;
                        root.visitedTabs = visited;
                    }

                    if (swipeView.currentItem && swipeView.currentItem.item && typeof swipeView.currentItem.item.triggerContentEntrance === "function") {
                        swipeView.currentItem.item.triggerContentEntrance();
                    }

                    Qt.callLater(root.focusAiInput);
                }

                Component.onCompleted: {
                    root.initializeTabState();
                }

                clip: true

                Repeater {
                    id: tabRepeater
                    model: root.activeTabs
                    Loader {
                        id: tabDelegate
                        required property var modelData
                        required property int index

                        Layout.fillWidth: true
                        Layout.fillHeight: true

                        readonly property bool isCurrent: swipeView.currentIndex === index
                        active: (root.tabsWanted && (isCurrent || !!root.visitedTabs[index]))
                                || (modelData.icon === "smartphone" && (GlobalStates.phoneMicRunning || GlobalStates.phoneCameraRunning))
                        sourceComponent: modelData.component

                        transform: Translate {
                            id: trans
                            x: 0
                        }

                        onLoaded: {
                            if (item) {
                                item.anchors.fill = this;

                                // Opening the sidebar and changing policy toggles can
                                // activate this Loader asynchronously. In that case
                                // leaving its entrance-only content at opacity 0.
                                if (isCurrent && GlobalStates.sidebarLeftOpen) {
                                    Qt.callLater(function() {
                                        if (tabDelegate.item && tabDelegate.isCurrent && GlobalStates.sidebarLeftOpen && typeof tabDelegate.item.triggerContentEntrance === "function") {
                                            tabDelegate.item.triggerContentEntrance();
                                        }
                                    });
                                    Qt.callLater(root.focusAiInput);
                                    Qt.callLater(root.focusTranslatorInput);
                                }
                            }
                        }

                        onIsCurrentChanged: {
                            if (isCurrent) {
                                const diff = index - root._prevTabIndex;
                                if (diff !== 0) {
                                    bounceAnim.stop();
                                    opacityAnim.stop();
                                    trans.x = diff > 0 ? 120 : -120;
                                    tabDelegate.opacity = 0;
                                    bounceAnim.start();
                                    opacityAnim.start();
                                }
                                // Trigger entrance animation for the tab content
                                Qt.callLater(function() {
                                    if (tabDelegate.item && typeof tabDelegate.item.triggerContentEntrance === "function") {
                                        tabDelegate.item.triggerContentEntrance();
                                    }
                                });
                                Qt.callLater(root.focusTranslatorInput);
                            } else {
                                tabDelegate.opacity = 1;
                                trans.x = 0;
                            }
                        }

                        NumberAnimation {
                            id: bounceAnim
                            target: trans
                            property: "x"
                            to: 0
                            duration: 420
                            easing.type: Easing.OutBack
                            easing.overshoot: 1.45
                        }

                        NumberAnimation {
                            id: opacityAnim
                            target: tabDelegate
                            property: "opacity"
                            from: 0
                            to: 1
                            duration: 280
                            easing.type: Easing.OutCubic
                        }
                    }
                }
            }

            // Show placeholder if no tabs are active
            Loader {
                anchors.fill: parent
                active: root.activeTabs.length === 0
                sourceComponent: placeholder
            }
        }

        Component {
            id: aiChat
            AiChat {}
        }
        Component {
            id: translator
            Translator {}
        }
        Component {
            id: media
            SidebarPlayerControl {}
        }
        Component {
            id: wallpaperBrowser
            // Wallpaper management is the shell's (ryogami); no browser face here.
            Item {}
        }
        Component {
            id: anime
            Anime {}
        }
        Component {
            id: ankiStudy
            AnkiStudy {}
        }
        Component {
            id: phonePlaceholder
            Phone {}
        }
        Component {
            id: placeholder
            Item {
                StyledText {
                    anchors.centerIn: parent
                    text: root.animeCloset ? Translation.tr("Nothing") : Translation.tr("Enjoy your empty sidebar...")
                    color: Appearance.colors.colSubtext
                }
            }
        }
    }
}
