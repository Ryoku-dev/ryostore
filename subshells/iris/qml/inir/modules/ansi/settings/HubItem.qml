pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.modules.common
import inir.modules.common.functions
import inir.modules.ansi.style

// One thing of the Hub, as its page of the manual: what it is, its picture, what to do with it, what it reaches and what
// changed. The arrows read on; each key written in brackets does what it says.
FocusScope {
    id: root

    required property var entry
    signal asked(string id)

    readonly property string id: String(root.entry?.id ?? "")
    readonly property string held: Hub.stateOf(root.entry)
    readonly property var review: Hub.reviewOf(root.entry)
    readonly property bool busy: ["installing", "updating", "removing"].includes(root.held)
    readonly property bool opens: root.entry?.kind === "component" && Plugins.components.includes(root.id) && Plugins.wornWith(root.id, "ansi")
    readonly property bool forDesktop: root.entry?.kind === "widget" && Array.from(root.entry.surfaces ?? []).includes("desktop")
    readonly property bool onDesktop: root.forDesktop && Hub.widgetInUse(root.id, "ansi")
    readonly property var choices: Hub.choicesTitle(root.entry).length > 0 ? Hub.choices[root.id] ?? [] : []
    property bool reacting: false
    onIdChanged: { root.reacting = false; page.contentY = 0; root.readChoices() }
    Component.onCompleted: root.readChoices()
    function readChoices(): void { if (Hub.choicesTitle(root.entry).length > 0) Hub.readChoices(root.id) }

    readonly property var action: {
        if (root.review !== null) return root.review?.token ? { label: Translation.tr("Approve update"), run: () => Hub.approveUpdate(root.entry) } : null
        switch (root.held) {
        case "get": return { label: Translation.tr("Get"), run: () => Hub.install(root.id) }
        case "update": return { label: Translation.tr("Update"), run: () => Hub.update(root.id) }
        case "installing": return { label: Translation.tr("Installing…") }
        case "updating": return { label: Translation.tr("Updating…") }
        case "removing": return { label: Translation.tr("Removing…") }
        case "failed": return { label: Translation.tr("Try again"), run: () => root.entry.installed ? Hub.update(root.id) : Hub.install(root.id) }
        case "pulled": return { label: Translation.tr("Remove"), run: () => Hub.remove(root.id) }
        case "blocked": return { label: Translation.tr("Pulled") }
        case "offline": return { label: Translation.tr("Offline") }
        case "conflict": return { label: Translation.tr("Name taken") }
        case "incompatible": return { label: root.entry.minInir ? Translation.tr("Needs Shima %1").arg(root.entry.minInir) : Translation.tr("Not for this computer") }
        case "active": return { label: Translation.tr("In use") }
        case "present": return { label: Translation.tr("Use"), run: () => Hub.useFamily(root.id) }
        }
        if (root.opens) return { label: Translation.tr("Open"), run: () => ShellExec.ipc(root.id, "toggle") }
        if (root.entry?.kind === "theme") return { label: Translation.tr("Use"), run: () => Hub.useTheme(root.id) }
        if (root.forDesktop) return root.onDesktop ? { label: Translation.tr("On your desktop") } : { label: Translation.tr("Add to desktop"), run: () => Hub.useWidget(root.id, "ansi") }
        return { label: Translation.tr("Installed") }
    }
    readonly property bool removable: Boolean(root.entry?.installed) && root.held !== "pulled" && root.held !== "active" && !root.busy

    function scroll(rows: int): void { page.contentY = Math.max(0, Math.min(Math.max(0, page.contentHeight - page.height), page.contentY + rows * Tui.ch)) }
    Item {
        id: keys
        focus: true
        activeFocusOnTab: true
        Accessible.role: Accessible.Document
        Accessible.name: String(root.entry?.name ?? "")
        Accessible.description: String(root.entry?.summary ?? "")
        Keys.onPressed: event => {
            const rows = ({ [Qt.Key_Down]: 1, [Qt.Key_J]: 1, [Qt.Key_Up]: -1, [Qt.Key_K]: -1, [Qt.Key_PageDown]: 10, [Qt.Key_PageUp]: -10, [Qt.Key_Home]: -9999, [Qt.Key_End]: 9999 })[event.key]
            if (rows !== undefined) root.scroll(rows)
            else if ((event.key === Qt.Key_I || event.key === Qt.Key_Return || event.key === Qt.Key_Enter) && root.action?.run) root.action.run()
            else if ((event.key === Qt.Key_X || event.key === Qt.Key_Delete) && root.removable) Hub.remove(root.id)
            else return
            event.accepted = true
        }
    }

    // A page that changes takes its rows out of the sheet before it drops them.
    component Words: TText { width: parent?.width ?? 0; wrapMode: Text.Wrap }
    component Head: Item {
        property string title: ""
        width: parent?.width ?? 0
        height: Tui.ch * 2
        TText { y: Tui.ch; label: true; say: parent.title; color: Tui.accent; font.bold: true }
    }
    Flickable {
        id: page
        x: Tui.cw
        width: root.width - x
        height: root.height
        contentHeight: sheet.height
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        pixelAligned: true
        Column {
            id: sheet
            width: page.width - Tui.cw * 2
            Row {
                width: parent.width
                spacing: Tui.cw * 2
                TText { id: name; width: Math.min(implicitWidth, parent.width * 0.6); say: String(root.entry?.name ?? ""); font.bold: true }
                TText { label: true; say: [Translation.tr(Hub.kindName(root.entry?.kind ?? "")), Hub.whereOf(root.entry, "ansi")].filter(Boolean).join(" · "); color: Tui.dim; width: Math.max(0, parent.width - name.width - parent.spacing) }
            }
            Words { say: String(root.entry?.summary ?? ""); color: Tui.soft }
            Item { width: 1; height: Tui.ch }
            Loader {
                active: Boolean(root.entry?.previewUrl)
                visible: active
                width: Math.min(parent.width, Tui.snapW(Tui.ch * 13 * 1.6))
                height: active ? Tui.snapH(width / 1.6) : 0
                sourceComponent: TPicture { source: root.entry?.previewUrl ?? "" }
            }
            Item { width: 1; height: Tui.ch }
            Words {
                visible: say.length > 0
                color: Tui.red
                say: String(Hub.failures[root.id] ?? "") || (root.entry?.installedBlocked || root.entry?.blocked ? Translation.tr("Pulled from the hub: %1").arg(root.entry.installedBlocked || root.entry.blocked) : "")
            }
            Words { visible: root.review !== null; say: Hub.reviewText(root.entry); color: Tui.yellow }
            Flow {
                width: parent.width
                spacing: Tui.cw
                TButton { visible: root.action !== null; hot: root.action?.run ? "i" : ""; label: root.action?.label ?? ""; enabled: Boolean(root.action?.run) && !root.busy; onClicked: root.action.run() }
                TButton { visible: root.removable; hot: "x"; danger: true; label: Translation.tr("Remove"); onClicked: Hub.remove(root.id) }
                TButton { visible: /^https?:\/\//i.test(String(root.entry?.page ?? "")); label: Translation.tr("See its files"); onClicked: Qt.openUrlExternally(root.entry.page) }
                Repeater {
                    model: Hub.authorLinks(root.entry)
                    TButton { required property var modelData; raw: true; label: modelData.text; onClicked: Qt.openUrlExternally(modelData.url) }
                }
                Repeater {
                    model: Hub.supportLinks(root.entry)
                    TButton { required property var modelData; label: modelData.text; onClicked: Qt.openUrlExternally(modelData.url) }
                }
            }
            Item { width: 1; height: Tui.ch }
            Flow {
                width: parent.width
                component Mark: TButton { plain: true; raw: true }
                Repeater {
                    model: [{ vote: "up", face: "+", name: Translation.tr("Vote for it") }, { vote: "down", face: "-", name: Translation.tr("Vote against it") }]
                    Mark { required property var modelData; label: modelData.face + Hub.countText(Hub.voteCount(root.entry, modelData.vote)); name: modelData.name; on: Hub.mine(root.id).vote === modelData.vote; onClicked: Hub.vote(root.id, modelData.vote) }
                }
                Repeater {
                    model: root.entry ? Hub.reactionsOf(root.entry) : []
                    Mark { required property var modelData; label: modelData.emoji + " " + Hub.countText(modelData.count); on: modelData.mine; enabled: modelData.mine || Hub.canReact(root.id); onClicked: Hub.react(root.id, modelData.emoji) }
                }
                TButton { plain: true; label: Translation.tr("Add a reaction"); on: root.reacting; enabled: root.reacting || Hub.canReact(root.id); onClicked: root.reacting = !root.reacting }
            }
            Loader {
                width: parent.width
                active: root.reacting
                visible: active
                height: active ? item?.implicitHeight ?? 0 : 0
                sourceComponent: Column {
                    TField { id: wanted; width: parent.width; prompt: ": "; placeholder: Translation.tr("Search emoji"); Component.onCompleted: input.forceActiveFocus(); onEntered: if (faces.model.length > 0) faces.take(faces.model[0]) }
                    Flow {
                        width: parent.width
                        Repeater {
                            id: faces
                            model: Hub.emojiSearch(wanted.text).slice(0, 48)
                            function take(emoji: string): void { Hub.react(root.id, emoji); root.reacting = false; keys.forceActiveFocus() }
                            TButton { required property string modelData; plain: true; raw: true; width: Tui.cw * 4; label: modelData; onClicked: faces.take(modelData) }
                        }
                    }
                }
            }
            Words { visible: say.length > 0 && say !== root.entry?.summary; topPadding: Tui.ch + Tui.lead; say: String(root.entry?.description ?? "") }

            Head { visible: root.choices.length > 0; title: Hub.choicesTitle(root.entry) }
            Repeater {
                model: root.choices
                TCheck { required property var modelData; focusable: true; raw: true; held: modelData.on === true; words: modelData.label + (modelData.note ? "  " + modelData.note : ""); onClicked: Hub.toggleChoice(root.id, modelData.id) }
            }
            Head { visible: Array.from(root.entry?.requires ?? []).length > 0; title: Translation.tr("Dependencies") }
            Repeater {
                model: Array.from(root.entry?.requires ?? [])
                TButton {
                    required property string modelData
                    readonly property var needed: Hub.find(modelData)
                    raw: true
                    enabled: Boolean(needed)
                    label: (needed?.name ?? modelData) + (needed?.installed || Plugins.has(modelData) ? "  [x]" : "")
                    onClicked: root.asked(modelData)
                }
            }
            Head { title: Translation.tr("About it") }
            Repeater {
                model: root.entry ? [
                    [Translation.tr("Works in"), root.entry.kind === "family" ? "" : Hub.familyNames(root.entry)],
                    [Translation.tr("Version"), root.entry.installed && root.entry.installed !== root.entry.version ? root.entry.installed + " -> " + root.entry.version : root.entry.version],
                    [Translation.tr("License"), root.entry.license], [Translation.tr("Updated"), root.entry.updated], [Translation.tr("From"), root.entry.sourceName || root.entry.source]
                ].filter(fact => Boolean(fact[1])) : []
                Item {
                    id: fact
                    required property var modelData
                    width: sheet.width
                    height: said.height
                    TText { width: Tui.cw * 14; label: true; say: fact.modelData[0]; color: Tui.dim }
                    TText { id: said; x: Tui.cw * 15; width: parent.width - x; wrapMode: Text.Wrap; say: String(fact.modelData[1]) }
                }
            }
            Head { title: Hub.reachTitle(root.entry) }
            Words { visible: Array.from(root.entry?.permissions ?? []).length === 0; say: Hub.reachText(root.entry) }
            Repeater {
                model: Array.from(root.entry?.permissions ?? [])
                Words { required property string modelData; say: "- " + Translation.tr(Hub.permissionText[modelData] ?? modelData) }
            }
            Words { visible: Array.from(root.entry?.hosts ?? []).length > 0; say: Translation.tr("Reaches") + ": " + Array.from(root.entry?.hosts ?? []).join(", "); color: Tui.soft }
            Head { visible: Hub.changesOf(root.entry).length > 0; title: Hub.changesTitle(root.entry) }
            Repeater {
                model: Hub.changesOf(root.entry)
                Column {
                    id: change
                    required property var modelData
                    width: sheet.width
                    TText { say: change.modelData.version; color: Tui.soft; font.bold: true }
                    Repeater { model: change.modelData.notes ?? []; Words { required property string modelData; say: "- " + modelData } }
                }
            }
            Item { width: 1; height: Tui.ch }
        }
    }
    Rectangle {
        visible: page.contentHeight > page.height + 1
        x: root.width - 2
        width: 2
        height: Math.max(Tui.ch, page.height * page.visibleArea.heightRatio)
        y: page.visibleArea.yPosition * page.height
        color: root.activeFocus ? Tui.accent : Tui.line
    }
}
