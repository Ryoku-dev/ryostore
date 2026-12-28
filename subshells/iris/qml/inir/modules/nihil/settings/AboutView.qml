pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Io
import inir.services
import inir.modules.common.functions
import inir.modules.nihil.style
import "NihilOptions.js" as Options

// NiHiL's own sheet: its mark, its version and what it is; then every option that differs from how it came, page by page,
// as live rows with their own key back; then the way back to how it came, whole.
NScroller {
    id: root

    required property var host

    property bool armed: false
    property string version: ""

    // NiHiL's own options away from how it came, once each and grouped by page: what Restore every option takes back. The
    // shell's and the compositor's settings are theirs.
    readonly property var groups: {
        const seen = new Set()
        const groups = []
        for (const row of Options.allRows()) {
            if (!row.key || row.base || row.type === "compositor" || row.type === "action" || row.type === "screens"
                || row.key === "panelFamily" || seen.has(row.key))
                continue
            seen.add(row.key)
            if ((row.keys ?? [row.key]).every(key => JSON.stringify(root.host.read(key)) === JSON.stringify(root.host.factory(key))))
                continue
            let group = groups.find(item => item.title === row.page)
            if (!group) {
                group = { title: row.page, page: Options.pages.find(page => page.title === row.page)?.id ?? "", rows: [] }
                groups.push(group)
            }
            group.rows.push(row)
        }
        return groups
    }

    spacing: NihilStyle.s(26)
    bottomPad: NihilStyle.s(32)

    FileView {
        id: manifest
        path: FileUtils.trimFileProtocol(Qt.resolvedUrl("../plugin.json").toString())
        onLoaded: {
            try {
                root.version = JSON.parse(manifest.text()).version ?? ""
            } catch (error) {
                root.version = ""
            }
        }
    }

    Timer {
        interval: 4000
        running: root.armed
        onTriggered: root.armed = false
    }

    NText {
        x: NihilStyle.s(4)
        width: root.innerWidth - NihilStyle.s(8)
        text: Translation.tr("Panes of glass in front of your wallpaper: a bar on any edge, one dashboard for every page and the compositor's own overview.")
        color: NihilStyle.textSecondary
        wrapMode: Text.Wrap
    }

    NInset {
        width: root.innerWidth
        height: Math.max(NihilStyle.s(64), supportWords.implicitHeight + NihilStyle.s(28))
        radius: NihilStyle.r(22)

        NText {
            id: supportWords
            x: NihilStyle.s(20)
            y: Math.round((parent.height - height) / 2)
            width: parent.width - x - support.width - NihilStyle.s(36)
            height: Math.ceil(implicitHeight)
            text: Translation.tr("Based on iNiR by snowarch (https://github.com/snowarch/inir)") + "\n" + Translation.tr("iNiR is free and open source. If it is part of your day, sponsoring it helps it keep improving.")
            color: NihilStyle.textSecondary
            wrapMode: Text.Wrap
        }
        NButton {
            id: support
            x: Math.round(parent.width - width - NihilStyle.s(14))
            y: Math.round((parent.height - height) / 2)
            icon: "favorite"
            label: Translation.tr("Support iNiR")
            onClicked: Qt.openUrlExternally("https://github.com/sponsors/snowarch")
        }
    }

    // What differs from how NiHiL came, under the page it lives on; the page's name opens it.
    Column {
        width: root.innerWidth
        spacing: NihilStyle.s(10)

        NDisplay {
            x: NihilStyle.s(4)
            text: Translation.tr("Changed from how NiHiL came")
            size: NihilStyle.s(20)
            font.weight: Font.DemiBold
        }

        Item {
            visible: root.groups.length === 0
            width: parent.width
            height: NihilStyle.s(40)

            Row {
                x: NihilStyle.s(4)
                y: Math.round((parent.height - height) / 2)
                spacing: NihilStyle.s(10)
                NIcon {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "check"
                    size: NihilStyle.s(18)
                    color: NihilStyle.accent
                }
                NText {
                    anchors.verticalCenter: parent.verticalCenter
                    text: Translation.tr("Every option is as NiHiL came")
                    color: NihilStyle.textSecondary
                }
            }
        }

        Repeater {
            model: root.groups

            delegate: Column {
                id: group
                required property var modelData
                width: parent.width
                spacing: NihilStyle.s(6)

                MouseArea {
                    id: opener
                    x: -NihilStyle.s(4)
                    width: Math.ceil(pageRow.implicitWidth + NihilStyle.s(16))
                    height: NihilStyle.s(28)
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    activeFocusOnTab: true
                    Accessible.role: Accessible.Link
                    Accessible.name: Translation.tr(group.modelData.title)
                    Keys.onSpacePressed: root.host.goTo(group.modelData.page)
                    Keys.onReturnPressed: root.host.goTo(group.modelData.page)
                    onClicked: root.host.goTo(group.modelData.page)

                    Rectangle {
                        anchors.fill: parent
                        radius: height / 2
                        color: opener.pressed ? NihilStyle.fillPressed : opener.containsMouse ? NihilStyle.fillHover : "transparent"
                        Behavior on color { ColorAnimation { duration: NihilStyle.durationShort } }
                    }
                    Row {
                        id: pageRow
                        x: NihilStyle.s(8)
                        y: Math.round((opener.height - height) / 2)
                        spacing: NihilStyle.s(2)
                        NText {
                            anchors.verticalCenter: parent.verticalCenter
                            width: Math.ceil(implicitWidth)
                            text: Translation.tr(group.modelData.title)
                            font.pixelSize: NihilStyle.textSmall
                            font.weight: Font.Medium
                            color: opener.containsMouse || opener.activeFocus ? NihilStyle.text : NihilStyle.textSecondary
                        }
                        NIcon {
                            anchors.verticalCenter: parent.verticalCenter
                            text: "chevron_right"
                            size: NihilStyle.s(16)
                            color: NihilStyle.textSecondary
                        }
                    }
                    NFocusRing { round: height / 2 }
                }

                RowSheet {
                    rows: group.modelData.rows
                    host: root.host
                }
            }
        }
    }

    // Everything back to how NiHiL came, at the second press.
    NInset {
        width: root.innerWidth
        height: Math.max(NihilStyle.s(64), restoreWords.implicitHeight + NihilStyle.s(28))
        radius: NihilStyle.r(22)
        highlighted: root.armed ? 1 : 0

        NText {
            id: restoreWords
            x: NihilStyle.s(20)
            y: Math.round((parent.height - height) / 2)
            width: parent.width - x - restore.width - NihilStyle.s(36)
            height: Math.ceil(implicitHeight)
            text: Translation.tr("Kept profiles and the compositor's settings stay as they are")
            color: NihilStyle.textSecondary
            wrapMode: Text.Wrap
        }
        NButton {
            id: restore
            x: Math.round(parent.width - width - NihilStyle.s(14))
            y: Math.round((parent.height - height) / 2)
            icon: "undo"
            label: root.armed ? Translation.tr("Press again to restore everything") : Translation.tr("Restore every option")
            highlighted: root.armed
            onClicked: {
                if (!root.armed) {
                    root.armed = true
                    return
                }
                root.armed = false
                root.host.restoreAll()
            }
        }
    }
}
