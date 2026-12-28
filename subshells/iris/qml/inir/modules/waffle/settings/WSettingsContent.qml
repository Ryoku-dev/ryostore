pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import inir.services
import inir.modules.common
import inir.modules.common.functions
import inir.modules.common.widgets
import inir.modules.common.functions as CF
import inir.modules.waffle.looks

Item {
    id: root
    
    signal closeRequested()
    
    property var pages: []
    property int currentPage: 0
    property bool loadEnabled: true
    property bool navigationReady: false
    property string searchText: ""
    property var searchResults: []
    onSearchIndexChanged: if (root.searchText.length > 0) root.recomputeSearchResults()
    readonly property string navigation: Config.options?.waffles?.settings?.navigation ?? "auto"
    readonly property bool navExpanded: navigation === "expanded" || (navigation === "auto" && width > Lattice.s(760))

    Component.onCompleted: Qt.callLater(() => { root.navigationReady = true; keys.forceActiveFocus() })
    
    FileView {
        id: searchIndexFile
        path: Qt.resolvedUrl("search-index.generated.json")
        blockLoading: true
        printErrors: false
        watchChanges: false
    }
    readonly property var searchIndex: {
        if (!searchIndexFile.loaded)
            return []
        CompositorConfig.revision
        let raw = []
        try {
            raw = JSON.parse(searchIndexFile.text())
        } catch (e) {
            return []
        }
        return raw.filter(e => e.pageIndex >= 0 && e.pageIndex < root.pages.length && (!e.comp || CompositorConfig.has(e.comp, e.key))
                && (e.pageIndex !== 14 || MascotCatalog.packAvailable)
                && (e.when ?? []).every(flag => Boolean(CompositorService[flag.replace("!", "")]) !== flag.startsWith("!"))).map(e => {
            const target = e.targetLabel !== undefined ? e.targetLabel : e.label
            return {
                pageIndex: e.pageIndex,
                pageName: root.pages[e.pageIndex]?.name ?? "",
                section: e.section ? Translation.tr(e.section) : "",
                label: Translation.tr(e.label),
                description: e.description ? Translation.tr(e.description) : "",
                targetLabel: target ? Translation.tr(target) : "",
                sectionSource: e.section || "",
                labelSource: e.label,
                english: [e.label, e.section || "", e.description || ""].join(" ").toLowerCase(),
                keywords: (e.keywords ?? []).concat((e.keywords ?? []).map(k => Translation.tr(k.charAt(0).toUpperCase() + k.slice(1))))
            }
        })
    }
    
    function highlightTerms(text: string, terms: list<string>): string {
        if (!text || !terms || terms.length === 0) return text;
        var result = text;
        for (var i = 0; i < terms.length; i++) {
            var term = terms[i];
            var idx = result.toLowerCase().indexOf(term.toLowerCase());
            if (idx >= 0) {
                var original = result.substring(idx, idx + term.length);
                result = result.substring(0, idx) + "<b>" + original + "</b>" + result.substring(idx + term.length);
            }
        }
        return result;
    }
    
    function recomputeSearchResults(): void {
        var q = String(searchText || "").toLowerCase().trim();
        if (!q.length) {
            searchResults = [];
            return;
        }
        
        var terms = q.split(/\s+/).filter(t => t.length > 0);
        var results = [];
        
        var clockEnabled = Config.options?.waffles?.background?.widgets?.clock?.enable ?? false
        var blurEnabled = Config.options?.waffles?.background?.effects?.enableBlur ?? false
        var backdropEnabled = Config.options?.waffles?.background?.backdrop?.enable ?? true
        var vignetteEnabled = Config.options?.waffles?.background?.backdrop?.vignetteEnabled ?? false
        
        for (var i = 0; i < searchIndex.length; i++) {
            var entry = searchIndex[i];
            
            if (entry.sectionSource === "Desktop Clock" && entry.labelSource !== "Enable clock" && !clockEnabled) {
                continue;
            }
            
            if (entry.sectionSource === "Wallpaper Effects" && entry.labelSource === "Blur radius" && !blurEnabled) {
                continue;
            }
            
            if (entry.sectionSource === "Backdrop (Overview)" && entry.labelSource !== "Enable backdrop" && !backdropEnabled) {
                continue;
            }
            
            if (entry.sectionSource === "Backdrop (Overview)" && (entry.labelSource === "Vignette intensity" || entry.labelSource === "Vignette radius") && !vignetteEnabled) {
                continue;
            }
            
            var label = (entry.label || "").toLowerCase();
            var section = (entry.section || "").toLowerCase();
            var page = (entry.pageName || "").toLowerCase();
            var kw = (entry.keywords || []).join(" ").toLowerCase();
            var about = (entry.description || "").toLowerCase().replace(/-/g, "");
            var english = (entry.english || "").replace(/-/g, "");
            
            var matchCount = 0;
            var score = 0;
            
            for (var j = 0; j < terms.length; j++) {
                var term = terms[j];
                if (label.indexOf(term) >= 0 || section.indexOf(term) >= 0 || page.indexOf(term) >= 0
                    || kw.indexOf(term) >= 0 || about.indexOf(term) >= 0 || english.indexOf(term) >= 0) {
                    matchCount++;
                    if (label.indexOf(term) === 0) score += 800;
                    else if (label.indexOf(term) > 0) score += 400;
                    if (kw.indexOf(term) >= 0) score += 300;
                    if (section.indexOf(term) >= 0) score += 200;
                    if (about.indexOf(term) >= 0) score += 60;
                }
            }
            if (label === q)
                score += 1500;
            else if (label.indexOf(q) >= 0)
                score += 600;
            if (!entry.targetLabel && !entry.section)
                score -= 100;
            
            if (matchCount === terms.length) {
                results.push({
                    pageIndex: entry.pageIndex,
                    pageName: entry.pageName,
                    section: entry.section,
                    label: entry.label,
                    labelHighlighted: highlightTerms(entry.label, terms),
                    targetLabel: entry.targetLabel || "",
                    score: score
                });
            }
        }
        
        if (typeof SettingsSearchRegistry !== "undefined") {
            var widgetResults = SettingsSearchRegistry.buildResults(searchText);
            results = results.concat(widgetResults);
        }
        
        results.sort((a, b) => b.score - a.score);
        
        var seen = {};
        var unique = [];
        for (var k = 0; k < results.length; k++) {
            var key = (results[k].label || "") + "|" + results[k].pageIndex;
            if (!seen[key]) {
                seen[key] = true;
                unique.push(results[k]);
            }
        }
        
        searchResults = unique.slice(0, 30);
    }
    
    function openSearchResult(entry: var): void {
        if (entry && entry.pageIndex !== undefined && entry.pageIndex >= 0) {
            if (root.landingCategory >= 0 || entry.pageIndex !== root.currentPage)
                root.remember();
            root.landingCategory = -1;
            currentPage = entry.pageIndex;
            
            if (typeof SettingsSearchRegistry !== "undefined") {
                if (entry.optionId !== undefined) {
                    const optionId = entry.optionId;
                    Qt.callLater(() => {
                        SettingsSearchRegistry.focusOption(optionId);
                    });
                } else if (entry.targetLabel) {
                    const targetLabel = entry.targetLabel;
                    spotlightTimer.targetLabel = targetLabel;
                    spotlightTimer.retries = 0;
                    spotlightTimer.restart();
                }
            }
        }
        
        root.leaveSearch();
    }
    
    Timer {
        id: spotlightTimer
        interval: 100
        repeat: true
        property string targetLabel: ""
        property int retries: 0
        property int maxRetries: 60
        
        onTriggered: {
            if (!targetLabel || typeof SettingsSearchRegistry === "undefined") {
                stop();
                return;
            }
            
            var entries = SettingsSearchRegistry.entries;
            
            for (var i = 0; i < entries.length; i++) {
                if (entries[i].label === targetLabel && entries[i].pageIndex === root.currentPage) {
                    SettingsSearchRegistry.focusOption(entries[i].id);
                    retries = 0;
                    stop();
                    return;
                }
            }
            
            retries++;
            if (retries >= maxRetries) {
                retries = 0;
                stop();
            }
        }
    }

    property var categories: []
    property int landingCategory: -1
    readonly property int aboutCategory: root.categories.findIndex(c => c.apart === true)
    function categoryOf(page: int): int {
        for (let i = 0; i < root.categories.length; ++i)
            if (root.categories[i].pages.indexOf(page) >= 0)
                return i
        return -1
    }
    readonly property int activeCategory: root.landingCategory >= 0 ? root.landingCategory : root.categoryOf(root.currentPage)

    property var history: []
    function remember(): void {
        root.history = root.history.concat([{ landing: root.landingCategory, page: root.currentPage }]).slice(-40)
    }
    function goBack(): void {
        if (root.history.length === 0)
            return
        const last = root.history[root.history.length - 1]
        root.history = root.history.slice(0, -1)
        root.landingCategory = last.landing
        root.currentPage = last.page
    }
    function openCategory(index: int): void {
        const cat = root.categories[index]
        if (!cat)
            return
        if (root.searching)
            root.leaveSearch()
        const landing = cat.pages.length === 1 ? -1 : index
        const page = cat.pages.length === 1 ? cat.pages[0] : root.currentPage
        if (landing === root.landingCategory && page === root.currentPage)
            return
        root.remember()
        root.landingCategory = landing
        root.currentPage = page
    }
    function stepCategory(delta: int, wrap: bool): void {
        const listed = root.categories.map((c, i) => i).filter(i => root.categories[i].apart !== true)
        if (listed.length === 0)
            return
        const at = listed.indexOf(root.activeCategory)
        let next = at < 0 ? (delta > 0 ? 0 : listed.length - 1) : at + delta
        next = wrap ? (next + listed.length) % listed.length : Math.max(0, Math.min(listed.length - 1, next))
        root.openCategory(listed[next])
    }
    function openPage(page: int): void {
        if (root.searching)
            root.leaveSearch()
        if (root.landingCategory < 0 && page === root.currentPage)
            return
        root.remember()
        root.landingCategory = -1
        root.currentPage = page
    }

    property bool searching: false
    function enterSearch(text: string): void {
        root.searching = true
        searchInput.text = text
        searchInput.forceActiveFocus()
    }
    function leaveSearch(): void {
        searchInput.text = ""
        root.searching = false
        keys.forceActiveFocus()
    }

    readonly property string titleKey: root.landingCategory + ":" + root.currentPage
    onTitleKeyChanged: {
        titleIn.restart()
        if (root.landingCategory >= 0)
            landingIn.restart()
    }

    component PageTile: WSettingsRow {
        id: tile
        required property int page
        enableSettingsSearch: false
        label: root.pages[tile.page]?.name ?? ""
        description: root.pages[tile.page]?.desc ?? ""
        icon: root.pages[tile.page]?.icon ?? ""
        clickable: true
        showChevron: true
        Accessible.role: Accessible.Link
        Accessible.description: description
        onClicked: root.openPage(tile.page)
    }

    component Crumb: Item {
        id: crumbItem
        property string text: ""
        property bool last: false
        signal clicked()
        Layout.fillHeight: true
        implicitWidth: crumbText.implicitWidth + (crumbItem.last ? 0 : Looks.dp(12))
        Layout.maximumWidth: crumbText.implicitWidth + (crumbItem.last ? 0 : Looks.dp(12))
        Layout.fillWidth: true
        Layout.minimumWidth: 0
        activeFocusOnTab: activeFocus || !last
        Accessible.role: last ? Accessible.Heading : Accessible.Link
        Accessible.name: text
        Keys.onReturnPressed: if (!last) clicked()
        Keys.onSpacePressed: if (!last) clicked()
        LFocusRing { shown: crumbItem.activeFocus }
        Rectangle {
            visible: !crumbItem.last
            anchors.centerIn: parent
            width: parent.width
            height: Looks.dp(28)
            radius: Looks.settings.radiusSmall
            color: crumbMouse.pressed ? Looks.settings.tilePressed : Looks.settings.tile
            opacity: crumbMouse.containsMouse ? 1 : 0
            Behavior on opacity {
                animation: NumberAnimation { duration: Looks.transition.enabled ? Looks.transition.duration.chromeHover : 0 }
            }
        }
        WText {
            id: crumbText
            anchors.verticalCenter: parent.verticalCenter
            x: crumbItem.last ? 0 : Looks.dp(6)
            width: parent.width - x
            text: crumbItem.text
            font.pixelSize: Looks.settings.title
            font.weight: crumbItem.last ? Looks.font.weight.strong : Looks.font.weight.regular
            color: crumbItem.last || crumbMouse.containsMouse ? Looks.colors.fg : Lattice.textTertiary
            elide: Text.ElideRight
        }
        MouseArea {
            id: crumbMouse
            enabled: !crumbItem.last
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: crumbItem.clicked()
        }
    }

    Rectangle {
        anchors.fill: parent
        color: Looks.settings.canvas
    }
    LBloom {
        from: Qt.point(0.86, -0.12)
        reach: Math.min(root.height * 0.44, Lattice.s(380))
        across: 1.7
    }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.BackButton
        onClicked: root.goBack()
    }

    Item {
        id: keys
        focus: true
        Keys.onPressed: event => {
            if (event.modifiers & (Qt.ControlModifier | Qt.AltModifier | Qt.MetaModifier))
                return
            if (event.key === Qt.Key_Backspace) {
                root.goBack()
                event.accepted = true
            } else if (event.text.trim().length > 0 && event.text.charCodeAt(0) > 32 && event.text.charCodeAt(0) !== 127) {
                root.enterSearch(event.text)
                event.accepted = true
            }
        }
    }

    RowLayout {
        id: windowBar
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        height: Looks.settings.addressBar
        spacing: Lattice.space2
        LButton {
            kind: "subtle"
            icon: "arrow-left"
            tip: Translation.tr("Back")
            enabled: root.history.length > 0
            onClicked: root.goBack()
        }
        LText { text: Translation.tr("Settings"); visible: root.navExpanded }
        Item { Layout.fillWidth: true }
        LButton {
            kind: "subtle"
            icon: "dismiss"
            tip: Translation.tr("Close")
            onClicked: root.closeRequested()
        }
    }

    Rectangle {
        id: searchBox
        z: 3
        x: root.navExpanded ? bodyLayout.x + navPane.x + searchSlot.x + paneColumn.x : Lattice.s(48)
        y: root.navExpanded ? bodyLayout.y + navPane.y + searchSlot.y + paneColumn.y : (windowBar.height - height) / 2
        width: root.navExpanded ? searchSlot.width : Math.min(Lattice.s(320), root.width - Lattice.s(100))
        height: Lattice.controlHeight
        radius: Lattice.radiusSmall
        color: Lattice.fill
        border.color: Lattice.strokeControl
        Rectangle {
            anchors.bottom: parent.bottom
            width: parent.width
            height: searchInput.activeFocus ? 2 : 1
            color: searchInput.activeFocus ? Lattice.accent : Lattice.strong
        }
        TextInput {
            id: searchInput
            anchors.fill: parent
            anchors.leftMargin: Lattice.space3
            anchors.rightMargin: Lattice.controlHeight
            verticalAlignment: Text.AlignVCenter
            cursorDelegate: TextCursor { accent: Looks.colors.accent }
            color: Looks.colors.fg
            selectionColor: Looks.colors.accent
            selectedTextColor: Looks.colors.accentFg
            font.family: Looks.font.family.ui
            font.pixelSize: Looks.settings.body
            clip: true
            Accessible.name: Translation.tr("Find a setting")
            onActiveFocusChanged: if (activeFocus || text.length === 0) root.searching = activeFocus
            onTextChanged: {
                root.searchText = text
                root.recomputeSearchResults()
                searchResultsList.currentIndex = root.searchResults.length > 0 ? 0 : -1
            }
            Keys.onPressed: event => {
                if (event.key === Qt.Key_Down && root.searchResults.length > 0) {
                    searchResultsList.currentIndex = Math.min(searchResultsList.currentIndex + 1, searchResultsList.count - 1)
                    event.accepted = true
                } else if (event.key === Qt.Key_Up && root.searchResults.length > 0) {
                    searchResultsList.currentIndex = Math.max(searchResultsList.currentIndex - 1, 0)
                    event.accepted = true
                } else if ((event.key === Qt.Key_Return || event.key === Qt.Key_Enter) && root.searchResults.length > 0) {
                    root.openSearchResult(root.searchResults[Math.max(0, searchResultsList.currentIndex)])
                    event.accepted = true
                } else if (event.key === Qt.Key_Escape) {
                    if (text.length > 0)
                        text = ""
                    else
                        root.leaveSearch()
                    event.accepted = true
                }
            }
        }
        WText {
            anchors.left: parent.left
            anchors.leftMargin: Lattice.space3
            anchors.verticalCenter: parent.verticalCenter
            visible: searchInput.text.length === 0 && !searchInput.inputMethodComposing
            text: Translation.tr("Find a setting")
            font.pixelSize: Looks.settings.body
            color: Looks.colors.subfg
        }
        LButton {
            anchors.right: parent.right
            kind: "subtle"
            icon: searchInput.text.length ? "dismiss" : "search"
            tip: searchInput.text.length ? Translation.tr("Clear") : Translation.tr("Find a setting")
            onClicked: searchInput.text.length ? root.leaveSearch() : root.enterSearch("")
        }
    }

    Rectangle {
        id: searchResultsDropdown
        readonly property bool shown: root.searching && root.searchText.length > 0
        x: searchBox.x
        y: searchBox.y + searchBox.height + Lattice.space2
        z: 10
        width: Math.min(root.width - x - Lattice.space3, Math.max(searchBox.width, Lattice.s(400)))
        height: Math.min(root.searchResults.length > 0 ? searchResultsList.contentHeight + Looks.dp(12) : noResultsCol.implicitHeight + Looks.dp(32),
            root.height - y - Looks.dp(24))
        radius: Looks.settings.radiusLarge
        color: Lattice.flyout
        border.width: 1
        border.color: Lattice.strokeSurface
        visible: opacity > 0
        opacity: shown ? 1 : 0
        transform: Translate {
            y: searchResultsDropdown.shown ? 0 : Looks.dp(-6)
            Behavior on y {
                animation: NumberAnimation { duration: Looks.transition.enabled ? Looks.transition.duration.chromePanel : 0; easing.type: Easing.BezierSpline; easing.bezierCurve: Looks.transition.easing.bezierCurve.arrive }
            }
        }
        Behavior on opacity {
            animation: NumberAnimation { duration: Looks.transition.enabled ? Looks.transition.duration.normal : 0; easing.type: Easing.OutCubic }
        }

        ListView {
            id: searchResultsList
            anchors.fill: parent
            anchors.margins: Looks.dp(6)
            visible: root.searchResults.length > 0
            spacing: Looks.dp(2)
            model: root.searchResults
            clip: true
            currentIndex: -1
            boundsBehavior: Flickable.StopAtBounds
            ScrollBar.vertical: WScrollBar {}

            delegate: Rectangle {
                id: resultDelegate
                required property var modelData
                required property int index
                readonly property bool current: resultDelegate.ListView.isCurrentItem
                readonly property var cat: root.categories[root.categoryOf(resultDelegate.modelData.pageIndex)] ?? null
                width: searchResultsList.width
                height: Looks.dp(50)
                radius: Lattice.radiusControl
                color: resultMouse.pressed ? Looks.settings.tilePressed
                    : resultDelegate.current ? Looks.colors.accentWash
                    : resultMouse.containsMouse ? Looks.settings.tile : "transparent"
                Behavior on color {
                    animation: ColorAnimation { duration: Looks.transition.enabled ? Looks.transition.duration.ultraFast : 0 }
                }
                MouseArea {
                    id: resultMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onEntered: searchResultsList.currentIndex = resultDelegate.index
                    onClicked: root.openSearchResult(resultDelegate.modelData)
                }
                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: Looks.dp(14)
                    anchors.rightMargin: Looks.dp(14)
                    spacing: Looks.dp(14)
                    FluentIcon {
                        icon: root.pages[resultDelegate.modelData.pageIndex]?.icon || "settings"
                        implicitSize: Looks.dp(16)
                        color: resultDelegate.current ? Looks.colors.accent : Looks.colors.subfg
                    }
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 0
                        Text {
                            Layout.fillWidth: true
                            text: resultDelegate.modelData.labelHighlighted || resultDelegate.modelData.label || ""
                            textFormat: Text.StyledText
                            font.family: Looks.font.family.ui
                            font.pixelSize: Looks.settings.body
                            color: Looks.colors.fg
                            elide: Text.ElideRight
                        }
                        WText {
                            Layout.fillWidth: true
                            text: [resultDelegate.cat && resultDelegate.cat.pages.length > 1 ? resultDelegate.cat.name : "",
                                resultDelegate.modelData.pageName, resultDelegate.modelData.section].filter(t => t).join(" › ")
                            font.pixelSize: Looks.settings.caption
                            color: Looks.colors.subfg
                            elide: Text.ElideRight
                        }
                    }
                    FluentIcon {
                        icon: "arrow-enter-left"
                        implicitSize: Looks.dp(16)
                        color: Looks.colors.subfg
                        opacity: resultDelegate.current ? 1 : 0
                    }
                }
            }
        }

        ColumnLayout {
            id: noResultsCol
            visible: root.searchResults.length === 0
            anchors.centerIn: parent
            width: parent.width - Looks.dp(24)
            spacing: Looks.dp(6)
            LEmptyIcon {
                visible: !missMascot.active
                Layout.alignment: Qt.AlignHCenter
                Layout.preferredWidth: Lattice.s(150)
                Layout.preferredHeight: Lattice.s(illustrated ? 104 : 44)
                icon: "search"
            }
            MascotImage {
                id: missMascot
                visible: active
                Layout.alignment: Qt.AlignHCenter
                Layout.preferredWidth: Looks.dp(84)
                Layout.preferredHeight: Looks.dp(84)
                pose: "settings-judging"
                surface: "emptyStates"
            }
            WText {
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                text: Voice.miss(Translation.tr("No results"), root.searchText)
                font.pixelSize: Looks.settings.caption
                color: Looks.colors.subfg
                wrapMode: Text.WordWrap
            }
        }
    }

    RowLayout {
        anchors.fill: parent
        id: bodyLayout
        anchors.topMargin: windowBar.height
        spacing: 0

        Item {
            id: navPane
            Layout.fillHeight: true
            Layout.preferredWidth: root.navExpanded ? Math.min(Lattice.s(296), root.width * 0.31) : Lattice.s(56)
            clip: true

            Behavior on Layout.preferredWidth {
                animation: NumberAnimation { duration: Looks.transition.enabled ? Looks.transition.duration.slow : 0; easing.type: Easing.BezierSpline; easing.bezierCurve: Looks.transition.easing.bezierCurve.arrive }
            }


            ColumnLayout {
                id: paneColumn
                anchors {
                    fill: parent
                    topMargin: Lattice.space3
                    bottomMargin: Lattice.space3
                    leftMargin: Lattice.space3
                    rightMargin: Lattice.space3
                }
                spacing: Looks.dp(4)

                RowLayout {
                    Layout.fillWidth: true
                    Layout.preferredHeight: root.navExpanded ? Lattice.s(64) : Lattice.s(32)
                    Layout.leftMargin: Lattice.space2
                    Layout.rightMargin: Lattice.space2
                    spacing: Lattice.s(14)
                    LAvatar {
                        size: root.navExpanded ? Lattice.s(64) : Lattice.s(32)
                        accountName: SystemInfo.displayName || SystemInfo.username
                    }
                    ColumnLayout {
                        visible: root.navExpanded
                        Layout.fillWidth: true
                        spacing: Lattice.space1
                        LText {
                            Layout.fillWidth: true
                            kind: "bodyStrong"
                            text: SystemInfo.displayName || SystemInfo.username
                        }
                        LText {
                            Layout.fillWidth: true
                            kind: "caption"
                            color: Lattice.textSecondary
                            text: SystemInfo.hostname
                        }
                    }
                }
                Item {
                    id: searchSlot
                    visible: root.navExpanded
                    Layout.fillWidth: true
                    Layout.leftMargin: Lattice.space3
                    Layout.rightMargin: Lattice.space3
                    Layout.topMargin: Lattice.space5
                    Layout.preferredHeight: Lattice.controlHeight
                }
                Flickable {
                    id: navFlick
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.topMargin: Lattice.space3
                    contentHeight: navColumn.implicitHeight
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds
                    activeFocusOnTab: true
                    Accessible.role: Accessible.List
                    Keys.onUpPressed: if (root.activeCategory > 0) root.openCategory(root.activeCategory - 1)
                    Keys.onDownPressed: if (root.activeCategory < root.categories.length - 1) root.openCategory(root.activeCategory + 1)

                    Item {
                        id: navColumn
                        width: navFlick.width
                        implicitHeight: navList.implicitHeight

                        ColumnLayout {
                            id: navList
                            width: parent.width
                            spacing: Lattice.space1

                            Repeater {
                                model: root.categories

                                NavigationEntry {
                                    required property var modelData
                                    required property int index
                                    Layout.fillWidth: true
                                    visible: modelData.apart !== true
                                    title: modelData.name
                                    icon: modelData.icon
                                    expanded: root.navExpanded
                                    selected: root.activeCategory === index
                                    onActivated: root.openCategory(index)
                                }
                            }
                        }
                    }
                }

                NavigationEntry {
                    Layout.fillWidth: true
                    visible: root.aboutCategory >= 0
                    title: Translation.tr("About")
                    icon: "info"
                    expanded: root.navExpanded
                    selected: root.activeCategory === root.aboutCategory
                    onActivated: root.openCategory(root.aboutCategory)
                }

                WBorderlessButton {
                    Layout.fillWidth: true
                    Layout.preferredHeight: Looks.settings.navItemHeight
                    Accessible.name: root.navExpanded ? Translation.tr("Collapse") : Translation.tr("Expand")
                    contentItem: RowLayout {
                        spacing: Looks.dp(14)
                        FluentIcon {
                            Layout.leftMargin: Looks.dp(14)
                            icon: root.navExpanded ? "panel-left-contract" : "panel-left-expand"
                            implicitSize: Looks.dp(16)
                            color: Looks.colors.subfg
                        }
                        WText {
                            visible: root.navExpanded
                            Layout.fillWidth: true
                            text: Translation.tr("Collapse")
                            font.pixelSize: Looks.settings.body
                            color: Looks.colors.subfg
                        }
                    }
                    onClicked: Config.setNestedValue("waffles.settings.navigation", root.navExpanded ? "compact" : "expanded")
                }
            }
        }

        Item {
            id: contentLayer
            Layout.fillWidth: true
            Layout.fillHeight: true
            readonly property int sidePadding: Math.max(Lattice.space5, Math.round((width - Lattice.s(1000)) / 2))
            readonly property int columnWidth: Math.max(0, Math.min(width - sidePadding * 2, Lattice.s(1000)))
            readonly property real pageScroll: {
                if (root.landingCategory >= 0)
                    return landing.contentY
                pageRepeater.count
                const loader = pageRepeater.itemAt(root.currentPage)
                return loader && loader.item && loader.item.contentY !== undefined ? loader.item.contentY : 0
            }

            Item {
                id: header
                z: 2
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                height: titleColumn.y + titleColumn.height + Lattice.space5

                Rectangle {
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    height: 1
                    color: Looks.settings.cardStroke
                    opacity: contentLayer.pageScroll > 2 ? 1 : 0
                    Behavior on opacity {
                        animation: NumberAnimation { duration: Looks.transition.enabled ? Looks.transition.duration.medium : 0 }
                    }
                }

                RowLayout {
                    id: titleColumn
                    readonly property var cat: root.categories[root.activeCategory] ?? null
                    readonly property bool nested: cat !== null && cat.pages.length > 1 && root.landingCategory < 0
                    x: contentLayer.sidePadding
                    y: Lattice.space4
                    width: contentLayer.columnWidth
                    height: Math.max(Lattice.space9, Looks.settings.title + Lattice.space4)
                    spacing: Lattice.space3
                    transform: Translate { id: titleShift }

                    ParallelAnimation {
                        id: titleIn
                        NumberAnimation { target: titleColumn; property: "opacity"; from: 0.2; to: 1; duration: Lattice.quick; easing.type: Easing.OutCubic }
                        NumberAnimation { target: titleShift; property: "x"; from: Looks.dp(-10); to: 0; duration: Looks.transition.enabled ? Looks.transition.duration.page : 0; easing.type: Easing.BezierSpline; easing.bezierCurve: Looks.transition.easing.bezierCurve.arrive }
                    }

                    Crumb {
                        visible: titleColumn.nested
                        text: titleColumn.cat?.name ?? ""
                        onClicked: {
                            root.remember()
                            root.landingCategory = root.activeCategory
                        }
                    }
                    FluentIcon {
                        visible: titleColumn.nested
                        icon: "chevron-right"
                        implicitSize: Looks.dp(16)
                        color: Looks.colors.subfg
                    }
                    Crumb {
                        last: true
                        text: root.landingCategory >= 0 || !titleColumn.nested ? (titleColumn.cat?.name ?? "") : (root.pages[root.currentPage]?.name ?? "")
                    }
                    Item { Layout.fillWidth: true }
                }
            }

            Item {
                id: pageStack
                anchors.fill: parent
                anchors.topMargin: header.height
                visible: root.landingCategory < 0
                property int keepRadius: 0

                Repeater {
                    id: pageRepeater
                    model: root.pages.length

                    Loader {
                        id: pageLoader
                        required property int index
                        anchors.fill: parent
                        active: root.loadEnabled && root.landingCategory < 0 && Math.abs(index - root.currentPage) <= pageStack.keepRadius
                        asynchronous: index !== root.currentPage
                        source: root.pages[index].component
                        visible: index === root.currentPage && status === Loader.Ready
                        enabled: visible
                        onLoaded: if (item && item.hasOwnProperty("showHeader")) {
                            item.showHeader = false
                            item.sidePadding = Qt.binding(() => contentLayer.sidePadding)
                        }

                        Connections {
                            target: pageLoader.item
                            ignoreUnknownSignals: true
                            function onNavigateRequested(pageIndex) {
                                if (pageIndex < 0 || pageIndex >= root.pages.length)
                                    return
                                root.openPage(pageIndex)
                            }
                        }
                    }
                }
            }

            Flickable {
                id: landing
                anchors.fill: parent
                anchors.topMargin: header.height
                visible: root.landingCategory >= 0
                clip: true
                contentHeight: landingColumn.implicitHeight + Looks.dp(40)
                boundsBehavior: Flickable.StopAtBounds
                ScrollBar.vertical: WScrollBar {}

                ColumnLayout {
                    id: landingColumn
                    x: contentLayer.sidePadding
                    y: Looks.dp(4)
                    width: contentLayer.columnWidth
                    spacing: Looks.dp(20)
                    transform: Translate { id: landingShift }

                    ParallelAnimation {
                        id: landingIn
                        NumberAnimation { target: landingColumn; property: "opacity"; from: 0; to: 1; duration: Lattice.quick; easing.type: Easing.OutCubic }
                        NumberAnimation { target: landingShift; property: "y"; from: Looks.dp(18); to: 0; duration: Looks.transition.enabled ? Looks.transition.duration.page : 0; easing.type: Easing.BezierSpline; easing.bezierCurve: Looks.transition.easing.bezierCurve.arrive }
                    }

                    WHero {
                        id: hero
                        readonly property string kind: root.landingCategory >= 0 ? (root.categories[root.landingCategory].hero ?? "") : ""
                        visible: hero.kind !== ""
                        title: hero.kind === "system" ? (SystemInfo.hostname || SystemInfo.distroName) : Translation.tr("Your desktop")
                        facts: hero.kind === "system"
                            ? [SystemInfo.distroName, SystemInfo.windowingSystem].filter(t => t && t !== "Unknown").join(" · ")
                            : decodeURIComponent(String(Wallpapers.effectiveWallpaperUrl).split("/").pop() || "")
                        picture: hero.kind === "desktop" ? Wallpapers.effectiveWallpaperUrl : ""
                        glyph: hero.kind === "system" ? "desktop" : ""

                        Flow {
                            visible: hero.kind === "system"
                            Layout.fillWidth: true
                            Layout.topMargin: Lattice.space3
                            spacing: Lattice.space5
                            Repeater {
                                model: hero.kind === "system" ? Array.from(Quickshell.screens) : []
                                Row {
                                    id: screenFact
                                    required property var modelData
                                    spacing: Lattice.space3
                                    LIcon { anchors.verticalCenter: parent.verticalCenter; name: "desktop"; color: Lattice.textSecondary }
                                    LText { text: `${screenFact.modelData?.name ?? ""}  ${screenFact.modelData?.width ?? 0}×${screenFact.modelData?.height ?? 0}` }
                                }
                            }
                        }
                        LSegmented {
                            visible: hero.kind === "desktop"
                            Layout.fillWidth: true
                            Layout.maximumWidth: Lattice.s(320)
                            Layout.topMargin: Lattice.space4
                            options: [
                                { value: "light", label: "Light mode" },
                                { value: "dark", label: "Dark mode" }
                            ]
                            current: Lattice.dark ? "dark" : "light"
                            onPicked: value => MaterialThemeLoader.setDarkMode(value === "dark")
                        }
                        LButton {
                            visible: hero.kind === "desktop"
                            Layout.topMargin: Lattice.space2
                            kind: "accent"
                            icon: "image"
                            text: Translation.tr("Change wallpaper")
                            onClicked: ShellExec.ipc("wallpaperSelector", "toggle")
                        }
                    }

                    Loader {
                        Layout.fillWidth: true
                        active: hero.kind === "desktop"
                        visible: active
                        sourceComponent: ColumnLayout {
                            spacing: Lattice.space3
                            LText { text: Translation.tr("Themes"); strong: true; Accessible.role: Accessible.Heading }
                            WThemeRow {}
                            WLookCard { mode: false }
                        }
                    }

                    WSettingsCard {
                        Repeater {
                            model: root.landingCategory >= 0 ? root.categories[root.landingCategory].pages : []
                            PageTile {
                                required property int modelData
                                page: modelData
                            }
                        }
                    }
                }
            }
        }
    }

    Shortcut {
        sequences: [StandardKey.Find, "Ctrl+L"]
        onActivated: root.enterSearch(searchInput.text)
    }
    Shortcut {
        sequence: "Alt+Left"
        onActivated: root.goBack()
    }
}
