pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import inir.services
import inir.modules.common.widgets
import inir.modules.nihil.style

// An iNiR update on one pane of glass: the version large, what it brings under it. While it runs, the ring counts.
NPopup {
    id: root

    property bool detailsOpen: false
    // What was asked for comes into view.
    onDetailsOpenChanged: if (root.detailsOpen) Qt.callLater(news.reveal, fold)
    open: ShellUpdates.overlayOpen
    namespace: "shellUpdate"
    blurPieces: [pane.region]
    onDismissed: ShellUpdates.closeOverlay()

    Rectangle { anchors.fill: parent; color: NihilStyle.scrim }

    NGlass {
        id: pane
        readonly property real pad: NihilStyle.s(28)
        readonly property real most: Math.min(root.height - NihilStyle.s(64), NihilStyle.s(640))
        anchors.centerIn: parent
        width: Math.min(NihilStyle.s(500), root.width - NihilStyle.s(40))
        height: Math.min(pane.most, crown.height + news.contentSize + foot.height + pane.pad * 2 + NihilStyle.s(36))
        radius: NihilStyle.radiusWindow
        tint: NihilStyle.menuBackground
        focus: true
        Keys.onPressed: event => {
            if (event.key !== Qt.Key_Return && event.key !== Qt.Key_Enter) return
            ShellUpdates.canUpdate ? ShellUpdates.performUpdate() : ShellUpdates.closeOverlay()
            event.accepted = true
        }
        MouseArea { anchors.fill: parent }

        Item {
            id: crown
            x: pane.pad
            y: pane.pad
            width: pane.width - pane.pad * 2
            height: NihilStyle.s(64)

            NRing {
                id: ring
                width: NihilStyle.s(64)
                height: width
                level: ShellUpdates.updateProgress
                visible: ShellUpdates.isUpdating
            }
            UpdateMark {
                x: ShellUpdates.isUpdating ? (ring.width - width) / 2 : 0
                anchors.verticalCenter: parent.verticalCenter
                size: ShellUpdates.isUpdating ? NihilStyle.s(24) : NihilStyle.s(44)
                ink: NihilStyle.text
                accent: NihilStyle.accent
                track: NihilStyle.fillPressed
                progress: ShellUpdates.isUpdating ? ShellUpdates.updateProgress : 1
            }
            Column {
                anchors.left: parent.left
                anchors.leftMargin: NihilStyle.s(ShellUpdates.isUpdating ? 82 : 64)
                anchors.right: shut.left
                anchors.rightMargin: NihilStyle.spacing
                anchors.verticalCenter: parent.verticalCenter
                NDisplay { width: parent.width; size: NihilStyle.textTitle; text: ShellUpdates.headline }
                NText { width: parent.width; elide: Text.ElideRight; text: ShellUpdates.standing; color: NihilStyle.textSecondary }
            }
            NButton {
                id: shut
                anchors.right: parent.right
                icon: "close"
                tone: "transparent"
                Accessible.name: Translation.tr("Close")
                onClicked: ShellUpdates.closeOverlay()
            }
        }

        NScroller {
            id: news
            readonly property real contentSize: words.implicitHeight + news.bottomPad
            anchors.top: crown.bottom
            anchors.topMargin: NihilStyle.s(18)
            anchors.bottom: foot.top
            anchors.bottomMargin: NihilStyle.s(18)
            // Room at the edge for what a button shows under the pointer.
            readonly property real edge: NihilStyle.s(14)
            x: pane.pad - news.edge
            width: crown.width + news.edge
            bottomPad: NihilStyle.s(8)

            Column {
                id: words
                x: news.edge
                width: news.innerWidth - news.edge

                Repeater {
                    model: ShellUpdates.notices
                    Column {
                        id: notice
                        required property var modelData
                        width: words.width
                        bottomPadding: NihilStyle.s(16)
                        NText { width: parent.width; wrapMode: Text.Wrap; text: notice.modelData.title; font.weight: Font.Medium; color: notice.modelData.bad ? NihilStyle.danger : NihilStyle.accent }
                        NText { width: parent.width; wrapMode: Text.Wrap; text: notice.modelData.text; font.pixelSize: NihilStyle.textSmall; color: NihilStyle.textSecondary }
                    }
                }
                NText {
                    visible: !ShellUpdates.hasUpdate && ShellUpdates.newsRows.length > 0
                    text: Translation.tr("Recent History")
                    font.pixelSize: NihilStyle.textLarge
                    bottomPadding: NihilStyle.s(8)
                }
                Repeater {
                    model: ShellUpdates.newsRows
                    Item {
                        id: line
                        required property var modelData
                        required property int index
                        readonly property string row: line.modelData.row
                        readonly property bool columns: line.row === "note" && line.modelData.columns
                        readonly property real gap: line.index === 0 ? 0 : line.row === "release" ? NihilStyle.s(24) : line.row === "kind" ? NihilStyle.s(18) : line.row === "area" ? NihilStyle.s(12) : NihilStyle.s(6)
                        width: words.width
                        height: line.gap + say.implicitHeight + (line.row === "kind" ? NihilStyle.s(6) : 0)
                        NText {
                            visible: line.columns
                            y: line.gap
                            width: NihilStyle.s(92)
                            elide: Text.ElideRight
                            text: line.modelData.area ?? ""
                            color: NihilStyle.textSecondary
                        }
                        NText {
                            id: say
                            x: line.columns ? NihilStyle.s(104) : 0
                            y: line.gap
                            width: parent.width - x
                            wrapMode: Text.Wrap
                            text: line.modelData.text
                            font.pixelSize: line.row === "release" ? NihilStyle.textLarge : line.row === "kind" ? NihilStyle.textSmall : NihilStyle.textBody
                            font.weight: line.row === "area" ? Font.Medium : Font.Normal
                            color: line.row === "kind" || line.row === "summary" ? NihilStyle.textSecondary : NihilStyle.text
                        }
                        NRule { visible: line.row === "kind"; anchors.bottom: parent.bottom; width: parent.width }
                    }
                }
                Item { width: 1; height: NihilStyle.s(12) }
                NButton {
                    id: fold
                    x: -news.edge + NihilStyle.s(2)
                    tone: "transparent"
                    icon: root.detailsOpen ? "expand_less" : "expand_more"
                    label: Translation.tr("Details")
                    ink: NihilStyle.textSecondary
                    onClicked: root.detailsOpen = !root.detailsOpen
                }
                Loader {
                    width: parent.width
                    active: root.detailsOpen
                    visible: active
                    sourceComponent: Column {
                        spacing: NihilStyle.s(4)
                        Repeater {
                            model: ShellUpdates.details()
                            Item {
                                id: fact
                                required property var modelData
                                width: words.width
                                height: value.implicitHeight
                                NText { width: NihilStyle.s(120); elide: Text.ElideRight; text: fact.modelData.name; font.pixelSize: NihilStyle.textCaption; color: NihilStyle.textSecondary }
                                NText { id: value; x: NihilStyle.s(132); width: parent.width - x - when.width - NihilStyle.s(8); wrapMode: Text.Wrap; text: fact.modelData.text; font.pixelSize: NihilStyle.textCaption }
                                NText { id: when; anchors.right: parent.right; text: fact.modelData.end ?? ""; font.pixelSize: NihilStyle.textCaption; color: NihilStyle.textSecondary }
                            }
                        }
                        NButton {
                            icon: "content_copy"
                            label: Translation.tr("Copy diagnostics")
                            onClicked: {
                                Quickshell.clipboardText = ShellUpdates.getDiagnostics()
                                label = Translation.tr("Copied")
                            }
                        }
                    }
                }
            }
        }

        Item {
            id: foot
            x: pane.pad
            anchors.bottom: parent.bottom
            anchors.bottomMargin: pane.pad
            width: crown.width
            height: NihilStyle.s(36)

            NText {
                id: stage
                visible: ShellUpdates.isUpdating
                anchors.verticalCenter: parent.verticalCenter
                text: ShellUpdates.updateStage
            }
            NText {
                anchors.left: ShellUpdates.isUpdating ? stage.right : parent.left
                anchors.leftMargin: ShellUpdates.isUpdating && stage.text.length > 0 ? NihilStyle.s(10) : 0
                anchors.right: keys.left
                anchors.rightMargin: NihilStyle.s(12)
                anchors.verticalCenter: parent.verticalCenter
                wrapMode: ShellUpdates.isUpdating ? Text.NoWrap : Text.Wrap
                maximumLineCount: 4
                elide: Text.ElideRight
                text: ShellUpdates.isUpdating ? ShellUpdates.updateDetail
                    : ShellUpdates.trouble || (ShellUpdates.hasUpdate ? Translation.tr("Your settings and edits stay") : "")
                font.pixelSize: NihilStyle.textSmall
                color: !ShellUpdates.isUpdating && ShellUpdates.trouble.length > 0 ? NihilStyle.danger : NihilStyle.textSecondary
            }
            Row {
                id: keys
                anchors.right: parent.right
                spacing: NihilStyle.spacing
                NText {
                    visible: ShellUpdates.isUpdating
                    height: foot.height
                    verticalAlignment: Text.AlignVCenter
                    figures: true
                    font.pixelSize: NihilStyle.textLarge
                    text: ShellUpdates.progressText
                }
                NButton {
                    visible: !ShellUpdates.isUpdating && (ShellUpdates.hasUpdate || ShellUpdates.available)
                    enabled: !ShellUpdates.isChecking
                    label: ShellUpdates.hasUpdate ? Translation.tr("Not now") : Translation.tr("Check for updates")
                    onClicked: ShellUpdates.hasUpdate ? ShellUpdates.dismiss() : ShellUpdates.check()
                }
                NButton {
                    visible: !ShellUpdates.isUpdating
                    highlighted: true
                    label: ShellUpdates.canUpdate ? ShellUpdates.actionLabel : Translation.tr("Close")
                    onClicked: ShellUpdates.canUpdate ? ShellUpdates.performUpdate() : ShellUpdates.closeOverlay()
                }
            }
        }
    }
}
