pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.modules.common
import inir.modules.nihil.style
import inir.modules.nihil.state

// The launcher, a page of the sheet: the search on top, the kinds of app under it and the grid, or a plain list of every
// app. Typing turns either into what was found. The field keeps the keys the whole time and steers whatever is on show. A panel of its own is as large
// as five columns and four rows of apps, or the columns and rows set for them.
FocusScope {
    id: root

    property var screen: null
    property bool open: false
    property bool slim: false

    readonly property var options: Config.options?.nihil?.apps ?? ({})
    readonly property bool searching: NihilState.view === "search"
        && (NihilState.query.length > 0 || NihilState.searchScope !== "all")
    readonly property bool listed: (root.options.view ?? "grid") === "list"
    readonly property bool rows: root.searching || root.listed
    readonly property real pad: NihilStyle.s(16)
    // In a panel of its own the icons keep one size, so the panel can be as large as its grid.
    readonly property real icon: (root.options.iconSize ?? -1) > 0 ? root.options.iconSize : NihilStyle.s(48)
    readonly property int idealColumns: (root.options.columns ?? 0) > 0 ? root.options.columns : 5
    readonly property int idealRows: (root.options.rows ?? 0) > 0 ? root.options.rows : 4
    readonly property real gap: NihilStyle.s(root.options.spacing ?? 20)
    readonly property real idealWidth: Math.round(root.idealColumns * NihilStyle.appCellWidth(root.icon) + (root.idealColumns - 1) * root.gap + root.pad * 2)
    readonly property real idealHeight: Math.round(area.y + root.idealRows * NihilStyle.appCellHeight(root.icon, root.options.names ?? "ellipsized")
        + (root.idealRows - 1) * Math.round(root.gap * 0.53) + NihilStyle.s(36) + NihilStyle.s(12))
    property string kind: "all"

    readonly property var kinds: [
        { id: "all", word: Translation.tr("All") },
        { id: "internet", word: Translation.tr("Internet") },
        { id: "creation", word: Translation.tr("Creation") },
        { id: "games", word: Translation.tr("Games") },
        { id: "work", word: Translation.tr("Work") },
        { id: "system", word: Translation.tr("System") }
    ].filter(item => item.id === "all" || ((root.listed ? results.item : grid.item)?.kindsHeld ?? []).includes(item.id))
    readonly property var scopes: [
        { id: "all", word: Translation.tr("All") },
        { id: "windows", word: Translation.tr("Windows") },
        { id: "recent", word: Translation.tr("Recent files") }
    ]


    onOpenChanged: if (root.open) root.arrive()
    Component.onCompleted: if (root.open) root.arrive()

    function arrive(): void {
        NihilState.forgetPointer()
        field.resume()
    }
    // Tab and Shift+Tab turn the chips on show, the kinds of app or what a search looks through; the field keeps the keys.
    function rotate(by: int): void {
        NihilState.keysChose()
        const list = root.searching ? root.scopes : root.kinds
        const now = Math.max(0, list.findIndex(item => item.id === (root.searching ? NihilState.searchScope : root.kind)))
        const next = list[(now + by + list.length) % list.length]
        if (root.searching) root.setScope(next.id)
        else root.kind = next.id
    }

    // Ctrl+F: the search, with what is written chosen.
    function find(): void { field.take() }
    function setScope(scope: string): void {
        NihilState.searchScope = scope
        NihilState.setQuery(NihilState.query)
    }

    Keys.onEscapePressed: {
        if ((Config.options?.nihil?.overview?.escapeKey ?? "default") === "close") {
            NihilState.closeOverview()
        } else if (NihilState.query.length > 0 || NihilState.searchScope !== "all") {
            NihilState.searchScope = "all"
            field.clear()
        } else {
            NihilState.leaveLauncher()
        }
    }
    Keys.onPressed: event => {
        if (event.key !== Qt.Key_PageDown && event.key !== Qt.Key_PageUp)
            return
        const by = event.key === Qt.Key_PageDown ? 1 : -1
        NihilState.keysChose()
        if (root.rows) results.item?.step(by * 6)
        else grid.item?.turn(by)
        event.accepted = true
    }

    // Where nothing else is under it, the pointer still wakes here, and hides while the keys choose.
    MouseArea {
        id: wake
        anchors.fill: parent
        acceptedButtons: Qt.NoButton
        hoverEnabled: true
        cursorShape: NihilState.pointerArmed ? Qt.ArrowCursor : Qt.BlankCursor
        onPositionChanged: mouse => NihilState.pointerMoved(wake, mouse.x, mouse.y)
    }

    NField {
        id: field
        x: root.pad
        y: root.pad
        width: root.width - root.pad * 2
        height: NihilStyle.s(44)
        radius: height / 2
        glyph: "search"
        glyphSize: NihilStyle.s(19)
        textSize: NihilStyle.s(16)
        clearable: true
        placeholder: Translation.tr("Search apps, windows and files")
        value: NihilState.query
        rotates: true
        onEdited: text => {
            NihilState.keysChose()
            NihilState.setQuery(text)
        }
        onRotated: by => root.rotate(by)
        onEntered: root.rows ? results.item?.activateFirst() : grid.item?.activateFirst()
        onStepped: by => root.rows ? results.item?.step(by) : grid.item?.step(by * (grid.item?.columns ?? 1))
        onWalked: by => root.rows ? results.item?.step(by) : grid.item?.step(by)
    }

    // The kinds of app, or what a search looks through.
    Flow {
        id: chips
        x: root.pad
        y: field.y + field.height + NihilStyle.s(10)
        width: root.width - root.pad * 2
        spacing: NihilStyle.s(4)

        Repeater {
            model: root.searching ? root.scopes : root.kinds

            MouseArea {
                id: chip
                required property var modelData
                readonly property bool chosen: root.searching ? NihilState.searchScope === chip.modelData.id
                    : root.kind === chip.modelData.id

                width: Math.ceil(word.implicitWidth + NihilStyle.s(26))
                height: NihilStyle.s(30)
                hoverEnabled: true
                cursorShape: NihilState.pointerArmed ? Qt.PointingHandCursor : Qt.BlankCursor
                onPositionChanged: mouse => NihilState.pointerMoved(chip, mouse.x, mouse.y)
                Accessible.role: Accessible.RadioButton
                Accessible.name: chip.modelData.word
                Accessible.checked: chip.chosen
                onClicked: {
                    if (root.searching) root.setScope(chip.modelData.id)
                    else root.kind = chip.modelData.id
                }

                Rectangle {
                    anchors.fill: parent
                    radius: height / 2
                    color: chip.chosen ? NihilStyle.accent : chip.containsMouse && NihilState.pointerArmed ? NihilStyle.fill : "transparent"
                    Behavior on color { ColorAnimation { duration: NihilStyle.durationShort } }
                }
                NText {
                    id: word
                    anchors.centerIn: parent
                    text: chip.modelData.word
                    font.pixelSize: NihilStyle.textSmall
                    font.weight: chip.chosen ? Font.DemiBold : Font.Normal
                    color: chip.chosen ? NihilStyle.accentText : chip.containsMouse && NihilState.pointerArmed ? NihilStyle.text : NihilStyle.textSecondary
                }
            }
        }
    }

    Item {
        id: area
        x: root.pad
        y: chips.y + chips.height + NihilStyle.s(16)
        width: root.width - x - root.pad
        height: root.height - y - NihilStyle.s(12)

        Loader {
            id: grid
            anchors.fill: parent
            active: !root.listed
            visible: !root.searching
            sourceComponent: NihilApps {
                takesKeys: false
                preferredIcon: root.slim ? root.icon : -1
                kind: root.kind
                onFolderClosed: field.resume()
            }
        }
        Loader {
            id: results
            anchors.fill: parent
            active: root.rows
            source: "NihilSearchResults.qml"
        }
        Binding { target: results.item; property: "kind"; value: root.kind; when: results.item !== null }
    }
}
