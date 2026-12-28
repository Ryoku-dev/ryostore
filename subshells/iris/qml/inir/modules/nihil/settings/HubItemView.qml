pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import inir.services
import inir.modules.common
import inir.modules.common.functions
import inir.modules.nihil.style

// An item's own place in Settings. Metadata, install state and links all come from Hub.
NScroller {
    id: root
    required property string itemId
    signal backRequested()
    signal dependencyRequested(string id)
    property bool pickingReaction: false
    readonly property var dependencies: Array.from(root.entry?.requires ?? [])
    readonly property bool launchable: root.entry?.kind === "component" && Plugins.components.includes(root.itemId) && Plugins.wornWith(root.itemId, "nihil")
    readonly property var entry: Hub.find(root.itemId)
    readonly property string itemState: root.entry ? Hub.stateOf(root.entry) : ""
    readonly property var review: typeof Hub.reviewOf === "function" ? Hub.reviewOf(root.entry) : null
    readonly property bool busy: ["installing", "updating", "removing"].includes(root.itemState)
    readonly property string failure: String(Hub.failures[root.itemId] ?? "")
    readonly property var authors: typeof Hub.authorLinks === "function" ? Hub.authorLinks(root.entry) : []
    readonly property var support: typeof Hub.supportLinks === "function" ? Hub.supportLinks(root.entry) : []
    readonly property bool desktopWidget: root.entry?.kind === "widget" && Array.from(root.entry.surfaces ?? []).includes("desktop")
    readonly property bool onDesktop: root.desktopWidget && Hub.widgetInUse(root.itemId, "nihil")
    readonly property string choicesTitle: Hub.choicesTitle(root.entry)
    readonly property var choices: Hub.choices[root.itemId] ?? []
    readonly property bool hasChoices: root.choicesTitle.length > 0
    spacing: NihilStyle.s(14)
    bottomPad: NihilStyle.s(28)

    onItemIdChanged: { root.pickingReaction = false; root.toTop() }
    onChoicesTitleChanged: if (root.hasChoices) Hub.readChoices(root.itemId)
    Component.onCompleted: if (root.hasChoices) Hub.readChoices(root.itemId)

    function mainAction(): var {
        switch (root.itemState) {
        case "get": return { label: Translation.tr("Get"), icon: "download", run: () => Hub.install(root.itemId) }
        case "update": return { label: Translation.tr("Update"), icon: "download", run: () => Hub.update(root.itemId) }
        case "installing": return { label: Translation.tr("Installing…"), icon: "download" }
        case "updating": return { label: Translation.tr("Updating…"), icon: "download" }
        case "removing": return { label: Translation.tr("Removing…"), icon: "trash" }
        case "failed": return { label: Translation.tr("Try again"), icon: "restart", run: () => root.entry.installed ? Hub.update(root.itemId) : Hub.install(root.itemId) }
        case "pulled": return { label: Translation.tr("Remove"), icon: "trash", run: () => Hub.remove(root.itemId) }
        case "blocked": return { label: Translation.tr("Pulled"), icon: "warning" }
        case "offline": return { label: Translation.tr("Offline"), icon: "warning" }
        case "conflict": return { label: Translation.tr("Name taken"), icon: "warning" }
        case "incompatible": return { label: root.entry.minInir ? Translation.tr("Needs Shima %1").arg(root.entry.minInir) : Translation.tr("Not for this computer"), icon: "info" }
        case "active": return { label: Translation.tr("In use"), icon: "check" }
        case "present": return { label: Translation.tr("Use"), icon: "desktop", run: () => Hub.useFamily(root.itemId) }
        case "installed":
            if (root.launchable) return { label: Translation.tr("Open"), icon: "open", run: () => ShellExec.ipc(root.itemId, "toggle") }
            if (root.entry?.kind === "theme") return { label: Translation.tr("Use"), icon: "palette", run: () => Hub.useTheme(root.itemId) }
            if (root.desktopWidget)
                return root.onDesktop ? { label: Translation.tr("On your desktop"), icon: "check" }
                    : { label: Translation.tr("Add to desktop"), icon: "add", run: () => Hub.useWidget(root.itemId, "nihil") }
            return { label: Translation.tr("Installed"), icon: "check" }
        default: return { label: "", icon: "" }
        }
    }
    readonly property var action: root.mainAction()

    NButton { label: Translation.tr("Hub"); icon: "arrow_back"; onClicked: root.backRequested() }
    NEmpty {
        width: root.innerWidth
        visible: !root.entry
        icon: "search"
        title: Hub.loading ? Translation.tr("Reading the hub…") : Translation.tr("Nothing found")
        note: root.itemId
    }
    Column {
        width: root.innerWidth
        visible: root.entry !== null
        spacing: NihilStyle.s(12)

        NText {
            width: parent.width
            text: root.entry?.name ?? ""
            textFormat: Text.PlainText
            wrapMode: Text.Wrap
            elide: Text.ElideNone
            font.pixelSize: NihilStyle.textHeadline
            font.weight: Font.DemiBold
        }
        NLabel {
            width: parent.width
            text: [Translation.tr(Hub.kindName(root.entry?.kind ?? "")), root.entry?.installed || root.entry?.version, Hub.whereOf(root.entry, "nihil")].filter(Boolean).join(" · ")
            textFormat: Text.PlainText
            wrapMode: Text.Wrap
            elide: Text.ElideNone
        }
        NText {
            width: parent.width
            text: root.entry?.summary ?? ""
            textFormat: Text.PlainText
            wrapMode: Text.Wrap
            elide: Text.ElideNone
        }
        Flow {
            width: parent.width
            spacing: NihilStyle.s(7)
            Repeater {
                model: root.authors
                delegate: NButton {
                    required property var modelData
                    icon: "person"
                    label: modelData.text
                    onClicked: Qt.openUrlExternally(modelData.url)
                }
            }
        }
        NLabel {
            width: parent.width
            visible: root.authors.length === 0 && Array.from(root.entry?.authors ?? []).length > 0
            text: Translation.tr("By %1").arg(Array.from(root.entry?.authors ?? []).join(", "))
            textFormat: Text.PlainText
            wrapMode: Text.WrapAnywhere
            elide: Text.ElideNone
        }
        NText {
            width: parent.width
            visible: text.length > 0
            text: root.failure || (root.entry?.installedBlocked || root.entry?.blocked ? Translation.tr("Pulled from the hub: %1").arg(root.entry.installedBlocked || root.entry.blocked) : "")
            textFormat: Text.PlainText
            color: NihilStyle.danger
            wrapMode: Text.WrapAnywhere
            elide: Text.ElideNone
        }
        NLabel {
            width: parent.width
            text: [Hub.reachTitle(root.entry)].concat(Array.from(root.entry?.permissions ?? []).map(permission => Translation.tr(Hub.permissionText[permission] ?? permission))).join(" · ")
            textFormat: Text.PlainText
            wrapMode: Text.Wrap
            elide: Text.ElideNone
        }
        Column {
            width: parent.width
            visible: root.review !== null
            spacing: NihilStyle.s(8)
            NText {
                width: parent.width
                text: typeof Hub.reviewText === "function" ? Hub.reviewText(root.entry) : ""
                textFormat: Text.PlainText
                wrapMode: Text.Wrap
                elide: Text.ElideNone
            }
            NButton {
                visible: Boolean(root.review?.token)
                enabled: !root.busy
                label: Translation.tr("Approve update")
                icon: "shield"
                highlighted: true
                onClicked: Hub.approveUpdate(root.entry)
            }
        }
        Flow {
            width: parent.width
            spacing: NihilStyle.s(8)
            NButton {
                visible: root.review === null
                label: root.action.label
                icon: root.action.icon
                enabled: Boolean(root.action.run) && !root.busy
                highlighted: enabled && ["get", "update"].includes(root.itemState)
                onClicked: root.action.run?.()
            }
            NButton {
                visible: Boolean(root.entry?.installed) && root.itemState !== "pulled" && root.itemState !== "active"
                enabled: !root.busy
                icon: "trash"
                label: Translation.tr("Remove")
                onClicked: Hub.remove(root.itemId)
            }
            NButton {
                visible: /^https?:\/\//i.test(String(root.entry?.page ?? ""))
                icon: "open"
                label: Translation.tr("See its files")
                onClicked: Qt.openUrlExternally(root.entry.page)
            }
        }
        Flow {
            width: parent.width
            spacing: NihilStyle.s(7)
            Repeater {
                model: root.support
                delegate: NButton {
                    required property var modelData
                    icon: "open"
                    label: modelData.text
                    onClicked: Qt.openUrlExternally(modelData.url)
                }
            }
            NButton {
                visible: root.support.length === 0 && Boolean(root.entry) && Hub.reportUrl(root.entry).length > 0
                icon: "open"
                label: Translation.tr("Report")
                onClicked: Qt.openUrlExternally(Hub.reportUrl(root.entry))
            }
        }
        Flow {
            width: parent.width
            spacing: NihilStyle.s(7)
            Repeater {
                model: [{ vote: "up", face: "👍" }, { vote: "down", face: "👎" }]
                delegate: NButton {
                    required property var modelData
                    label: `${modelData.face} ${Hub.countText(Hub.voteCount(root.entry, modelData.vote))}`
                    highlighted: Hub.mine(root.itemId).vote === modelData.vote
                    onClicked: Hub.vote(root.itemId, modelData.vote)
                }
            }
            Repeater {
                model: root.entry ? Hub.reactionsOf(root.entry) : []
                delegate: NButton {
                    required property var modelData
                    label: `${modelData.emoji} ${Hub.countText(modelData.count)}`
                    highlighted: modelData.mine
                    enabled: modelData.mine || Hub.canReact(root.itemId)
                    onClicked: Hub.react(root.itemId, modelData.emoji)
                }
            }
            Repeater {
                model: root.entry ? Hub.quickReactions.filter(emoji => !Hub.reactionsOf(root.entry).some(reaction => reaction.emoji === emoji)) : []
                delegate: NButton {
                    required property string modelData
                    label: modelData
                    enabled: Hub.canReact(root.itemId)
                    onClicked: Hub.react(root.itemId, modelData)
                }
            }
            NButton {
                id: reactionButton
                visible: typeof Hub.emojiSearch === "function"
                enabled: Hub.canReact(root.itemId) || root.pickingReaction
                label: Translation.tr("Add a reaction")
                icon: root.pickingReaction ? "close" : "add"
                highlighted: root.pickingReaction
                onClicked: root.pickingReaction = !root.pickingReaction
            }
        }
        Loader {
            id: reactionPicker
            width: parent.width
            active: root.pickingReaction
            visible: active
            height: active ? item?.implicitHeight ?? 0 : 0
            sourceComponent: Column {
                id: picker
                spacing: NihilStyle.s(8)
                property string query: ""
                readonly property var emojis: Hub.emojiSearch(query)
                readonly property int columns: Math.max(1, Math.floor(width / NihilStyle.s(40)))
                function pick(emoji: string): void {
                    Hub.react(root.itemId, emoji)
                    root.pickingReaction = false
                    reactionButton.forceActiveFocus()
                }
                Component.onCompleted: search.take()
                NField {
                    id: search
                    width: parent.width
                    value: picker.query
                    glyph: "search"
                    clearable: true
                    placeholder: Translation.tr("Search emoji")
                    onEdited: value => picker.query = value
                    onEntered: if (picker.emojis.length) picker.pick(picker.emojis[0])
                    onStepped: by => { if (by > 0) cells.walk(0) }
                }
                GridView {
                    id: cells
                    width: parent.width
                    height: Math.min(5, Math.ceil(count / picker.columns)) * cellHeight
                    cellWidth: width / picker.columns
                    cellHeight: NihilStyle.s(40)
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds
                    model: picker.emojis
                    function walk(at: int): void {
                        if (at < 0) { search.resume(); return }
                        if (at >= count) return
                        currentIndex = at
                        positionViewAtIndex(at, GridView.Contain)
                        currentItem?.forceActiveFocus()
                    }
                    delegate: NButton {
                        id: emoji
                        required property string modelData
                        required property int index
                        width: Math.floor(cells.cellWidth - NihilStyle.s(4))
                        height: NihilStyle.s(36)
                        label: modelData
                        highlighted: Array.from(Hub.mine(root.itemId).reactions ?? []).includes(modelData)
                        enabled: highlighted || Hub.canReact(root.itemId)
                        Keys.onLeftPressed: cells.walk(index - 1)
                        Keys.onRightPressed: cells.walk(index + 1)
                        Keys.onUpPressed: cells.walk(index - picker.columns)
                        Keys.onDownPressed: cells.walk(index + picker.columns)
                        Keys.onEscapePressed: { root.pickingReaction = false; reactionButton.forceActiveFocus() }
                        onClicked: picker.pick(modelData)
                    }
                }
                NLabel {
                    visible: picker.emojis.length === 0
                    text: Translation.tr("No results")
                }
            }
        }
        Loader {
            width: parent.width
            active: Boolean(root.entry?.previewUrl)
            visible: active
            height: active ? Math.min(NihilStyle.s(260), width * 10 / 16) : 0
            sourceComponent: Image {
                source: root.entry?.previewUrl ?? ""
                fillMode: Image.PreserveAspectFit
                asynchronous: true
                sourceSize.width: Math.ceil(width * 2)
                sourceSize.height: Math.ceil(height * 2)
                retainWhileLoading: true
            }
        }
        NText {
            width: parent.width
            visible: text.length > 0 && text !== root.entry?.summary
            text: root.entry?.description ?? ""
            textFormat: Text.PlainText
            wrapMode: Text.Wrap
            elide: Text.ElideNone
        }
        NText {
            visible: root.hasChoices
            text: root.choicesTitle
            font.pixelSize: NihilStyle.textTitle
            font.weight: Font.DemiBold
        }
        Repeater {
            model: root.hasChoices ? root.choices : []
            delegate: RowLayout {
                required property var modelData
                width: parent.width
                ColumnLayout {
                    Layout.fillWidth: true
                    NText { Layout.fillWidth: true; text: modelData.label; textFormat: Text.PlainText; wrapMode: Text.Wrap; elide: Text.ElideNone }
                    NLabel { Layout.fillWidth: true; visible: text.length > 0; text: modelData.note ?? ""; textFormat: Text.PlainText; wrapMode: Text.Wrap; elide: Text.ElideNone }
                }
                NSwitch { name: modelData.label; on: modelData.on === true; onToggled: Hub.toggleChoice(root.itemId, modelData.id) }
            }
        }
        NText {
            visible: root.dependencies.length > 0
            text: Translation.tr("Dependencies")
            font.pixelSize: NihilStyle.textTitle
            font.weight: Font.DemiBold
        }
        Repeater {
            model: root.dependencies
            delegate: NButton {
                required property string modelData
                readonly property var dependency: Hub.find(modelData)
                width: root.innerWidth
                label: (dependency?.name ?? modelData) + " · " + (dependency?.installed || Plugins.has(modelData) ? Translation.tr("Installed") : dependency ? Translation.tr("Available") : Translation.tr("Nothing found"))
                enabled: Boolean(dependency)
                onClicked: root.dependencyRequested(modelData)
            }
        }
        NText { text: Translation.tr("About it"); font.pixelSize: NihilStyle.textTitle; font.weight: Font.DemiBold }
        Repeater {
            model: root.entry ? [
                { label: Translation.tr("Where"), value: Hub.whereOf(root.entry, "nihil") },
                { label: Translation.tr("Works in"), value: Hub.familyNames(root.entry) },
                { label: Translation.tr("Version"), value: root.entry.installed && root.entry.installed !== root.entry.version ? `${root.entry.installed} → ${root.entry.version}` : root.entry.version },
                { label: Translation.tr("License"), value: root.entry.license },
                { label: Translation.tr("Updated"), value: root.entry.updated },
                { label: Translation.tr("From"), value: root.entry.sourceName || root.entry.source }
            ].filter(fact => Boolean(fact.value)) : []
            delegate: RowLayout {
                required property var modelData
                width: parent.width
                NLabel { Layout.preferredWidth: Math.round(parent.width * 0.32); text: modelData.label; wrapMode: Text.Wrap; elide: Text.ElideNone }
                NText { Layout.fillWidth: true; text: modelData.value; textFormat: Text.PlainText; wrapMode: Text.WrapAnywhere; elide: Text.ElideNone }
            }
        }
        NText { text: Hub.reachTitle(root.entry); font.pixelSize: NihilStyle.textTitle; font.weight: Font.DemiBold }
        NText {
            width: parent.width
            visible: Array.from(root.entry?.permissions ?? []).length === 0
            text: Hub.reachText(root.entry)
            wrapMode: Text.Wrap
            elide: Text.ElideNone
        }
        Repeater {
            model: Array.from(root.entry?.permissions ?? [])
            delegate: NText {
                required property string modelData
                width: parent.width
                text: Translation.tr(Hub.permissionText[modelData] ?? modelData)
                wrapMode: Text.Wrap
                elide: Text.ElideNone
            }
        }
        NLabel {
            width: parent.width
            visible: Array.from(root.entry?.hosts ?? []).length > 0
            text: Translation.tr("Reaches") + ": " + Array.from(root.entry?.hosts ?? []).join(", ")
            textFormat: Text.PlainText
            wrapMode: Text.WrapAnywhere
            elide: Text.ElideNone
        }
        NText {
            visible: Hub.changesOf(root.entry).length > 0
            text: Hub.changesTitle(root.entry)
            font.pixelSize: NihilStyle.textTitle
            font.weight: Font.DemiBold
        }
        Repeater {
            model: Hub.changesOf(root.entry)
            delegate: Column {
                id: changeGroup
                required property var modelData
                width: parent?.width ?? 0
                spacing: NihilStyle.s(5)
                NLabel { text: modelData.version; strong: true; textFormat: Text.PlainText }
                Repeater {
                    model: modelData.notes ?? []
                    delegate: NText {
                        required property string modelData
                        width: changeGroup.width
                        text: modelData
                        textFormat: Text.PlainText
                        wrapMode: Text.Wrap
                        elide: Text.ElideNone
                    }
                }
            }
        }
    }
}
