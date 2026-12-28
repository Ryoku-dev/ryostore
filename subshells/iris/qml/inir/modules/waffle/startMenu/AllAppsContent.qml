pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import inir
import inir.services
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.waffle.looks

ColumnLayout {
    id: root
    signal back()

    property bool embedded: false
    property Component pinnedHeader: null
    readonly property bool pastPins: compact.headerItem && compact.contentY >= compact.headerItem.y + compact.headerItem.height - Lattice.s(40)
    property bool jumping: false
    property var menuEntry: null

    readonly property var pinnedIds: (Config.options?.apps?.pinned ?? []).map(p => String(p).toLowerCase())
    readonly property var apps: DesktopEntries.applications.values
        .filter(e => !e.noDisplay)
        .sort((a, b) => (a.name || "").localeCompare(b.name || ""))

    readonly property var groupedApps: {
        const groups = []
        const byLetter = {}
        for (const app of root.apps) {
            const letter = root.letterOf(app.name)
            if (!byLetter[letter]) {
                byLetter[letter] = { letter: letter, apps: [] }
                groups.push(byLetter[letter])
            }
            byLetter[letter].apps.push(app)
        }
        return groups
    }
    readonly property var usedLetters: root.groupedApps.map(g => g.letter)
    readonly property var alphabet: {
        const base = "#ABCDEFGHIJKLMNOPQRSTUVWXYZ".split("")
        return base.concat(root.usedLetters.filter(l => !base.includes(l)))
    }

    function letterOf(name: string): string {
        const c = (name || "#").charAt(0).normalize("NFD").charAt(0).toUpperCase().charAt(0)
        return c.toLowerCase() === c ? "#" : c
    }

    function isPinned(entry: var): bool {
        return root.pinnedIds.includes(String(entry?.id ?? "").toLowerCase())
    }

    function launch(entry: var): void {
        AppSearch.launchEntry(entry)
        GlobalStates.searchOpen = false
    }

    function jumpTo(letter: string): void {
        root.jumping = false
        const children = appsColumn.children
        for (let i = 0; i < children.length; i++) {
            if (children[i].objectName !== "section_" + letter)
                continue
            scrollAnim.stop()
            scrollAnim.from = appsFlickable.contentY
            scrollAnim.to = Math.min(children[i].y, Math.max(0, appsFlickable.contentHeight - appsFlickable.height))
            scrollAnim.start()
            return
        }
    }

    function leave(): void {
        if (root.jumping)
            root.jumping = false
        else
            root.back()
    }

    spacing: Lattice.space4

    RowLayout {
        visible: !root.embedded
        Layout.fillWidth: true
        Layout.leftMargin: Lattice.space7
        Layout.rightMargin: Lattice.space7
        spacing: Lattice.space3

        LButton {
            kind: "subtle"
            icon: "chevron-left"
            tip: Translation.tr("Back")
            onClicked: root.back()
        }
        LText {
            Layout.fillWidth: true
            text: Translation.tr("All apps")
            strong: true
        }
        LText {
            text: Translation.tr("%1 apps").arg(root.apps.length)
            kind: "caption"
            color: Lattice.textSecondary
        }
    }

    Item {
        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.leftMargin: root.embedded ? 0 : Lattice.space5
        Layout.rightMargin: root.embedded ? 0 : Lattice.space3
        Layout.bottomMargin: root.embedded ? 0 : Lattice.space5

        ListView {
            id: compact
            header: root.pinnedHeader
            highlightFollowsCurrentItem: false
            Connections {
                target: compact.headerItem
                function onHeightChanged() {
                    if (!compact.moving && compact.currentIndex <= 0) compact.positionViewAtBeginning()
                }
            }
            anchors.fill: parent
            anchors.rightMargin: Lattice.space7
            visible: root.embedded
            clip: true
            reuseItems: true
            boundsBehavior: Flickable.StopAtBounds
            model: root.embedded ? root.groupedApps.reduce((apps, group) => apps.concat(group.apps), []) : []
            ScrollBar.vertical: LScrollBar {}
            delegate: LButton {
                id: row
                required property var modelData
                required property int index
                readonly property string letter: root.letterOf(row.modelData.name)
                width: compact.width - Lattice.space3
                height: Lattice.s(48)
                kind: "subtle"
                tip: row.modelData.name
                showTip: appName.truncated
                activeFocusOnTab: activeFocus || row.index === compact.currentIndex
                onActiveFocusChanged: if (activeFocus) compact.currentIndex = row.index
                onClicked: root.launch(row.modelData)
                onContextRequested: {
                    root.menuEntry = row.modelData
                    appMenu.popupFrom(row)
                }
                RowLayout {
                    anchors.fill: parent
                    spacing: Lattice.space4
                    LText {
                        Layout.preferredWidth: Lattice.s(28)
                        text: row.index === 0 || row.letter !== root.letterOf(compact.model[row.index - 1]?.name) ? row.letter : ""
                        horizontalAlignment: Text.AlignHCenter
                        strong: true
                    }
                    LAppIcon {
                        appId: row.modelData.id ?? ""
                        iconName: row.modelData.icon ?? ""
                        label: row.tip
                        size: Lattice.s(32)
                    }
                    LText { id: appName; Layout.fillWidth: true; text: row.tip; font.pixelSize: Lattice.s(15) }
                }
            }
        }
        Alphabet {
            id: letters
            visible: root.embedded
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            width: Lattice.space7
            letters: root.embedded ? root.usedLetters.map(letter => ({ letter })) : []
            clickAgain: false
            current: compact.currentItem?.letter ?? ""
            onChosen: letter => {
                const index = compact.model.findIndex(app => root.letterOf(app.name) === letter)
                if (index < 0) return
                compact.currentIndex = index
                compact.positionViewAtIndex(index, ListView.Beginning)
                compact.currentItem?.forceActiveFocus()
            }
            onScrollRequested: delta => compact.contentY = Math.max(compact.originY - (compact.headerItem?.height ?? 0),
                Math.min(compact.originY + compact.contentHeight - compact.height, compact.contentY - delta))
        }

        Flickable {
            id: appsFlickable
            visible: !root.embedded
            anchors.fill: parent
            contentHeight: appsColumn.implicitHeight
            clip: true
            interactive: !root.jumping
            boundsBehavior: Flickable.StopAtBounds
            ScrollBar.vertical: LScrollBar {}
            opacity: root.jumping ? 0.08 : 1
            scale: root.jumping ? 0.98 : 1
            Behavior on opacity { NumberAnimation { duration: Lattice.brisk; easing.type: Easing.OutQuad } }
            Behavior on scale { NumberAnimation { duration: Lattice.brisk; easing.type: Easing.BezierSpline; easing.bezierCurve: Lattice.decelerate } }

            NumberAnimation {
                id: scrollAnim
                target: appsFlickable
                property: "contentY"
                duration: Lattice.calm
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Lattice.decelerate
            }

            Column {
                id: appsColumn
                width: appsFlickable.width - Lattice.space3
                spacing: Lattice.space2

                Repeater {
                    model: root.embedded ? [] : root.groupedApps

                    delegate: Column {
                        id: section
                        required property var modelData
                        required property int index
                        objectName: "section_" + modelData.letter
                        width: appsColumn.width
                        spacing: Lattice.space1

                        opacity: 0
                        transform: Translate { id: sectionShift; y: Lattice.space3 }
                        Component.onCompleted: {
                            if (Lattice.motion && section.index < 6) {
                                sectionEntry.start()
                            } else {
                                opacity = 1
                                sectionShift.y = 0
                            }
                        }
                        SequentialAnimation {
                            id: sectionEntry
                            PauseAnimation { duration: Lattice.ms(40 * section.index) }
                            ParallelAnimation {
                                NumberAnimation { target: section; property: "opacity"; to: 1; duration: Lattice.brisk; easing.type: Easing.OutQuad }
                                NumberAnimation { target: sectionShift; property: "y"; to: 0; duration: Lattice.calm; easing.type: Easing.BezierSpline; easing.bezierCurve: Lattice.decelerate }
                            }
                        }

                        RowLayout {
                            width: parent.width
                            height: Lattice.rowHeight
                            spacing: Lattice.space3

                            LButton {
                                kind: "subtle"
                                square: true
                                tip: Translation.tr("Jump to a letter")
                                Accessible.name: section.modelData.letter
                                onClicked: root.jumping = true
                                LText {
                                    anchors.centerIn: parent
                                    text: section.modelData.letter
                                    strong: true
                                }
                            }
                            LDivider {
                                Layout.fillWidth: true
                                Layout.rightMargin: Lattice.space2
                            }
                        }

                        Flow {
                            id: appFlow
                            readonly property int cols: Math.max(1, Math.floor(width / Lattice.s(96)))
                            readonly property real cellWidth: Math.floor(width / cols)
                            width: parent.width

                            Repeater {
                                model: section.modelData.apps

                                delegate: LButton {
                                    id: cell
                                    required property var modelData
                                    readonly property bool pinned: root.isPinned(cell.modelData)
                                    width: appFlow.cellWidth
                                    height: Lattice.s(88)
                                    kind: "subtle"
                                    square: false
                                    radius: Lattice.radiusCard
                                    tip: cell.modelData.name || ""
                                    onClicked: root.launch(cell.modelData)
                                    onContextRequested: {
                                        root.menuEntry = cell.modelData
                                        appMenu.popupFrom(cell)
                                    }

                                    ColumnLayout {
                                        anchors.top: parent.top
                                        anchors.topMargin: Lattice.space4
                                        anchors.horizontalCenter: parent.horizontalCenter
                                        width: parent.width - Lattice.space3
                                        spacing: Lattice.space3

                                        LAppIcon {
                                            Layout.alignment: Qt.AlignHCenter
                                            appId: cell.modelData.id ?? ""
                                            iconName: cell.modelData.icon ?? ""
                                            label: cell.modelData.name ?? ""
                                            size: Lattice.s(36)

                                            LBadge {
                                                visible: cell.pinned
                                                dot: true
                                                anchors.right: parent.right
                                                anchors.top: parent.top
                                                anchors.margins: -Lattice.space1
                                            }
                                        }
                                        LText {
                                            Layout.fillWidth: true
                                            text: cell.tip
                                            kind: "caption"
                                            horizontalAlignment: Text.AlignHCenter
                                            maximumLineCount: 2
                                            wrapMode: Text.Wrap
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }

        ColumnLayout {
            anchors.centerIn: parent
            visible: root.groupedApps.length === 0
            spacing: Lattice.space3

            LEmptyIcon {
                visible: !missingMascot.active
                Layout.alignment: Qt.AlignHCenter
                Layout.preferredWidth: Lattice.s(150)
                Layout.preferredHeight: Lattice.s(illustrated ? 104 : 44)
                icon: "search"
            }
            MascotImage {
                id: missingMascot
                visible: active
                Layout.alignment: Qt.AlignHCenter
                Layout.preferredWidth: Lattice.s(96)
                Layout.preferredHeight: Lattice.s(96)
                surface: "startMenu"
                fallbackSurface: "emptyStates"
                pose: "fisheye-inspect"
            }
            LText {
                Layout.alignment: Qt.AlignHCenter
                text: Translation.tr("No apps found")
                color: Lattice.textSecondary
            }
        }

        Item {
            id: jumpLayer
            anchors.fill: parent
            visible: opacity > 0
            opacity: root.jumping ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: Lattice.brisk; easing.type: Easing.OutQuad } }

            LPointer {
                anchors.fill: parent
                onClicked: root.jumping = false
            }

            Grid {
                anchors.centerIn: parent
                columns: 7
                spacing: Lattice.space2
                scale: root.jumping ? 1 : 0.92
                Behavior on scale { NumberAnimation { duration: Lattice.brisk; easing.type: Easing.BezierSpline; easing.bezierCurve: Lattice.decelerate } }

                Repeater {
                    model: root.embedded ? [] : root.alphabet
                    delegate: LButton {
                        id: letter
                        required property string modelData
                        width: Lattice.s(48)
                        height: Lattice.s(48)
                        kind: "subtle"
                        radius: Lattice.radiusCard
                        enabled: root.usedLetters.includes(letter.modelData)
                        Accessible.name: letter.modelData
                        onClicked: root.jumpTo(letter.modelData)
                        LText {
                            anchors.centerIn: parent
                            text: letter.modelData
                            kind: "subtitle"
                            color: letter.ink
                        }
                    }
                }
            }
        }
    }

    LContextMenu {
        id: appMenu
        namespace: "waffle-start-all-apps-menu"
        rows: [
            { label: Translation.tr("Open"), icon: "open", run: () => root.launch(root.menuEntry) },
            {
                label: root.isPinned(root.menuEntry) ? Translation.tr("Unpin from taskbar") : Translation.tr("Pin to taskbar"),
                icon: root.isPinned(root.menuEntry) ? "pin-off" : "pin",
                run: () => TaskbarApps.togglePin(root.menuEntry?.id ?? "")
            }
        ]
    }
}
