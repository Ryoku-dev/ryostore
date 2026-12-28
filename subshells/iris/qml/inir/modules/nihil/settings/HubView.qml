pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import inir.services
import inir.modules.common
import inir.modules.nihil.style

// The Hub owns catalogue state. This page owns only navigation and a bounded shelf of delegates.
Item {
    id: root
    required property var host
    property string searchText: ""
    property string query: ""
    property string kind: ""
    property string filter: ""
    property string openId: ""
    property bool sourcesOpen: false
    property int offset: 0
    readonly property int pageSize: 20
    readonly property bool grid: (Config.options?.hub?.view ?? "list") === "grid"
    readonly property string order: Config.options?.hub?.sort ?? "popular"
    readonly property bool browsing: !root.openId.length && !root.sourcesOpen
    readonly property var filtered: root.browsing ? Hub.sorted(Hub.items.filter(item => Hub.matches(item, root.kind, root.query, root.filter === "installed")
        && (root.filter !== "updates" || (Hub.stateOf(item) === "update" || Boolean(item.reachReview)))), root.order) : []
    readonly property var listed: root.filtered.slice(root.offset, root.offset + root.pageSize)
    readonly property real contentY: pane.item?.contentY ?? 0
    property real shelfY: 0
    property string nextId: ""
    property bool nextSources: false

    onQueryChanged: root.firstPage()
    onKindChanged: root.firstPage()
    onFilterChanged: root.firstPage()
    onOrderChanged: root.firstPage()
    onFilteredChanged: if (root.browsing && root.offset >= root.filtered.length && root.offset > 0) root.firstPage()
    onSearchTextChanged: searchDelay.restart()
    Timer { id: searchDelay; interval: 120; onTriggered: root.query = root.searchText.trim() }

    function firstPage(): void { root.offset = 0; if (!root.openId.length && !root.sourcesOpen) root.toTop() }
    function toTop(): void { pane.item?.toTop?.() }
    function scrollTo(y: real): void { pane.item?.scrollTo?.(y) }
    function focusSearch(): bool {
        if (root.openId.length || root.sourcesOpen) return false
        pane.item?.focusSearch?.()
        return true
    }
    function open(id: string, sources: bool): void {
        if (!root.openId.length && !root.sourcesOpen) root.shelfY = root.contentY
        root.nextId = id
        root.nextSources = sources
        navigate.restart()
    }
    function back(): bool {
        if (!root.openId.length && !root.sourcesOpen) return false
        root.open("", false)
        return true
    }
    Timer {
        id: navigate
        interval: 0
        onTriggered: {
            root.openId = root.nextId
            root.sourcesOpen = root.nextSources
            if (!root.openId.length && !root.sourcesOpen) root.scrollTo(root.shelfY)
            else root.toTop()
        }
    }
    function takeRequest(): void {
        if (Hub.requestedKind.length > 0) {
            root.kind = Hub.takeKind()
            root.open("", false)
        }
        if (Hub.requestedId.length > 0) root.open(Hub.takeRequest(), false)
    }
    Component.onCompleted: { Hub.ensureLoaded(); root.takeRequest() }
    Connections {
        target: Hub
        function onRequestedIdChanged(): void { if (Hub.requestedId.length) root.takeRequest() }
        function onRequestedKindChanged(): void { if (Hub.requestedKind.length) root.takeRequest() }
    }

    function glyph(kind: string): string {
        return ({ widget: "widgets", theme: "palette", "iris-theme": "palette", webapp: "globe", component: "extension", design: "edit", family: "desktop" })[kind] ?? "extension"
    }
    function stateLabel(item: var): string {
        if (typeof Hub.reviewOf === "function" && Hub.reviewOf(item) && !Hub.busy[item.id])
            return Translation.tr("Review update")
        switch (Hub.stateOf(item)) {
        case "installing": return Translation.tr("Installing…")
        case "updating": return Translation.tr("Updating…")
        case "removing": return Translation.tr("Removing…")
        case "failed": return Translation.tr("Try again")
        case "pulled": case "blocked": return Translation.tr("Pulled")
        case "offline": return Translation.tr("Offline")
        case "conflict": return Translation.tr("Name taken")
        case "incompatible": return item.minInir ? Translation.tr("Needs Shima %1").arg(item.minInir) : Translation.tr("Not for this computer")
        case "update": return Translation.tr("Update")
        case "get": return Translation.tr("Get")
        case "active": return Translation.tr("In use")
        default: return Translation.tr("Installed")
        }
    }
    QtObject {
        id: kinds
        readonly property var choices: [{ value: "", label: Translation.tr("Everything") }].concat(Hub.kinds.map(entry => ({ value: entry.id, label: Translation.tr(entry.label) })))
        readonly property string value: root.kind
        function write(value: var): void { root.kind = value }
    }
    QtObject {
        id: orders
        readonly property var choices: Hub.sorts.map(entry => ({ value: entry.id, label: Translation.tr(entry.label) }))
        readonly property string value: root.order
        function write(value: var): void { Config.setNestedValue("hub.sort", value) }
    }

    Loader {
        id: pane
        anchors.fill: parent
        sourceComponent: root.openId.length ? detail : root.sourcesOpen ? sources : shelf
    }
    Component {
        id: shelf
        NScroller {
            id: list
            spacing: NihilStyle.s(12)
            bottomPad: NihilStyle.s(24)
            function focusSearch(): void { field.take() }
            function walk(index: int): void {
                if (index < 0) field.resume()
                else rows.itemAt(Math.min(index, rows.count - 1))?.forceActiveFocus()
            }

            RowLayout {
                width: list.innerWidth
                spacing: NihilStyle.s(8)
                NField {
                    id: field
                    Layout.fillWidth: true
                    Layout.minimumWidth: 0
                    value: root.searchText
                    glyph: "search"
                    clearable: true
                    placeholder: Translation.tr("Search the hub")
                    onEdited: text => root.searchText = text
                    onStepped: by => { if (by > 0) list.walk(0) }
                    onEntered: {
                        searchDelay.stop()
                        root.query = root.searchText.trim()
                        if (root.listed.length) root.open(root.listed[0].id, false)
                    }
                }
                NButton {
                    icon: "restart"
                    Accessible.name: Translation.tr("Refresh")
                    enabled: !Hub.loading
                    onClicked: Hub.refresh(true)
                }
                NButton {
                    icon: "globe"
                    label: Translation.tr("Sources")
                    onClicked: root.open("", true)
                }
            }
            Flow {
                width: list.innerWidth
                spacing: NihilStyle.s(8)
                NSegmented {
                    width: Math.min(implicitWidth, parent.width)
                    current: root.filter
                    accessibleName: Translation.tr("Hub")
                    options: [{ value: "", label: "All" }, { value: "installed", label: "Installed" }, { value: "updates", label: "Updates" }]
                    onPicked: value => root.filter = value
                }
                NButton {
                    id: kindKey
                    label: kinds.choices.find(entry => entry.value === root.kind)?.label ?? ""
                    icon: "expand_more"
                    onClicked: root.host.openMenu(kinds, kindKey)
                }
                NButton {
                    id: orderKey
                    label: orders.choices.find(entry => entry.value === root.order)?.label ?? ""
                    icon: "expand_more"
                    onClicked: root.host.openMenu(orders, orderKey)
                }
                NSegmented {
                    width: Math.min(implicitWidth, parent.width)
                    current: root.grid ? "grid" : "list"
                    accessibleName: Translation.tr("Hub")
                    options: [{ value: "list", label: Translation.tr("List") }, { value: "grid", label: Translation.tr("Grid") }]
                    onPicked: value => Config.setNestedValue("hub.view", value)
                }
                NButton {
                    visible: (Hub.readyUpdates ?? Hub.updates) > 0
                    label: Translation.tr("Update all (%1)").arg(Hub.readyUpdates ?? Hub.updates)
                    icon: "download"
                    onClicked: Hub.updateAll()
                }
            }
            NText {
                width: list.innerWidth
                visible: text.length > 0
                text: Hub.loading ? Translation.tr("Reading the hub…") : Hub.error.length ? Hub.error
                    : !Hub.online && Hub.loaded ? Translation.tr("You're offline: this is the list from the last time the hub answered") : ""
                color: NihilStyle.textSecondary
                wrapMode: Text.Wrap
                elide: Text.ElideNone
                textFormat: Text.PlainText
            }
            NEmpty {
                width: list.innerWidth
                visible: !Hub.loading && root.listed.length === 0
                icon: "search"
                title: root.filter === "installed" && !root.query.length ? Translation.tr("Nothing installed from the hub yet") : Translation.tr("Nothing found")
            }
            Grid {
                id: shelfGrid
                width: list.innerWidth
                columns: root.grid ? Math.max(1, Math.floor((width + columnSpacing) / NihilStyle.s(270))) : 1
                columnSpacing: NihilStyle.s(8)
                rowSpacing: NihilStyle.s(8)
                Repeater {
                    id: rows
                    model: root.listed
                    delegate: NButton {
                        id: row
                        required property var modelData
                        required property int index
                        width: Math.floor((shelfGrid.width - (shelfGrid.columns - 1) * shelfGrid.columnSpacing) / shelfGrid.columns)
                        height: root.grid ? NihilStyle.s(112) : NihilStyle.s(60)
                        radius: NihilStyle.radiusCard
                        readonly property string statusText: root.stateLabel(modelData)
                        readonly property string byline: [Translation.tr(Hub.kindName(modelData.kind)), Array.from(modelData.authors ?? []).map(author => "@" + author).join(", ")].filter(Boolean).join(" · ")
                        Accessible.name: modelData.name
                        Accessible.description: [row.byline, modelData.summary, row.statusText].filter(Boolean).join(" · ")
                        Keys.onUpPressed: list.walk(row.index - shelfGrid.columns)
                        Keys.onDownPressed: list.walk(row.index + shelfGrid.columns)
                        Keys.onLeftPressed: if (root.grid) list.walk(row.index - 1)
                        Keys.onRightPressed: if (root.grid) list.walk(row.index + 1)
                        onClicked: root.open(modelData.id, false)
                        RowLayout {
                            anchors.fill: parent
                            anchors.margins: NihilStyle.s(14)
                            spacing: NihilStyle.s(10)
                            visible: !root.grid
                            NIcon { text: root.glyph(row.modelData.kind); size: NihilStyle.s(21); color: NihilStyle.textSecondary }
                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: NihilStyle.s(2)
                                NText { Layout.fillWidth: true; text: row.modelData.name; textFormat: Text.PlainText; font.weight: Font.Medium }
                                NLabel { Layout.fillWidth: true; text: row.byline; textFormat: Text.PlainText }
                            }
                            NLabel { Layout.maximumWidth: Math.round(row.width * 0.36); text: row.statusText }
                            NIcon { text: "chevron_right"; size: NihilStyle.s(16); color: NihilStyle.textTertiary }
                        }
                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: NihilStyle.s(12)
                            spacing: NihilStyle.s(4)
                            visible: root.grid
                            RowLayout {
                                Layout.fillWidth: true
                                NIcon { text: root.glyph(row.modelData.kind); size: NihilStyle.s(20); color: NihilStyle.textSecondary }
                                NText { Layout.fillWidth: true; text: row.modelData.name; textFormat: Text.PlainText; font.weight: Font.Medium }
                            }
                            NLabel { Layout.fillWidth: true; text: row.byline; textFormat: Text.PlainText }
                            NText { Layout.fillWidth: true; Layout.fillHeight: true; text: row.modelData.summary ?? ""; textFormat: Text.PlainText; wrapMode: Text.Wrap; maximumLineCount: 2; color: NihilStyle.textSecondary; font.pixelSize: NihilStyle.textSmall }
                            NLabel { Layout.fillWidth: true; text: row.statusText }
                        }
                    }
                }
            }
            RowLayout {
                width: list.innerWidth
                visible: root.filtered.length > root.pageSize
                NButton {
                    icon: "chevron_left"
                    Accessible.name: Translation.tr("Back")
                    enabled: root.offset > 0
                    onClicked: { root.offset -= root.pageSize; list.toTop() }
                }
                NLabel {
                    Layout.fillWidth: true
                    horizontalAlignment: Text.AlignHCenter
                    text: `${root.offset + 1}–${Math.min(root.offset + root.pageSize, root.filtered.length)} / ${root.filtered.length}`
                }
                NButton {
                    icon: "chevron_right"
                    Accessible.name: Translation.tr("Next")
                    enabled: root.offset + root.pageSize < root.filtered.length
                    onClicked: { root.offset += root.pageSize; list.toTop() }
                }
            }
        }
    }
    Component {
        id: detail
        HubItemView {
            itemId: root.openId
            onBackRequested: root.back()
            onDependencyRequested: id => root.open(id, false)
        }
    }
    Component {
        id: sources
        NScroller {
            id: sourcePage
            spacing: NihilStyle.s(12)
            bottomPad: NihilStyle.s(24)
            NButton { label: Translation.tr("Hub"); icon: "arrow_back"; onClicked: root.back() }
            NText { text: Translation.tr("Sources"); font.pixelSize: NihilStyle.textTitle; font.weight: Font.DemiBold }
            NText {
                width: sourcePage.innerWidth
                wrapMode: Text.Wrap
                elide: Text.ElideNone
                color: NihilStyle.textSecondary
                text: Translation.tr("Everything in the official hub is reviewed before it is published. Other sources are not: add only the ones you trust.")
            }
            Repeater {
                model: Hub.sources
                delegate: RowLayout {
                    required property var modelData
                    width: sourcePage.innerWidth
                    ColumnLayout {
                        Layout.fillWidth: true
                        NText { Layout.fillWidth: true; text: modelData.name || modelData.source; textFormat: Text.PlainText; wrapMode: Text.WrapAnywhere; elide: Text.ElideNone }
                        NLabel { Layout.fillWidth: true; text: modelData.error || modelData.source; textFormat: Text.PlainText; wrapMode: Text.WrapAnywhere; elide: Text.ElideNone }
                    }
                    NButton {
                        visible: Hub.extraSources.includes(modelData.source)
                        label: Translation.tr("Remove")
                        onClicked: Hub.removeSource(modelData.source)
                    }
                }
            }
            RowLayout {
                width: sourcePage.innerWidth
                NField { id: address; Layout.fillWidth: true; placeholder: Translation.tr("Address of an index.json, or a folder"); onEntered: if (addSource.enabled) addSource.clicked(null) }
                NButton { id: addSource; label: Translation.tr("Add"); enabled: address.text.trim().length > 0; onClicked: { Hub.addSource(address.text); address.clear() } }
            }
            RowLayout {
                width: sourcePage.innerWidth
                ColumnLayout {
                    Layout.fillWidth: true
                    NText { Layout.fillWidth: true; wrapMode: Text.Wrap; elide: Text.ElideNone; text: Translation.tr("Count my votes and installs") }
                    NLabel { Layout.fillWidth: true; wrapMode: Text.Wrap; elide: Text.ElideNone; text: Translation.tr("Without your name, from a key kept on this computer") }
                }
                NSwitch { name: Translation.tr("Count my votes and installs"); on: Hub.sharing; onToggled: Hub.setSharing(!Hub.sharing) }
            }
        }
    }
}
