pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import inir
import inir.services
import inir.modules.common.widgets
import inir.modules.waffle.looks

// An iNiR update as a Fluent dialog: what it brings on the sheet, what to do on its footer, where its progress runs.
PanelWindow {
    id: root

    readonly property bool open: ShellUpdates.overlayOpen
    property bool detailsOpen: false
    // What was asked for comes into view.
    onDetailsOpenChanged: if (root.detailsOpen) Qt.callLater(() => page.go(fold.y - page.contentY - Lattice.space3))
    property real shown: 0

    screen: GlobalStates.focusedScreen ?? Quickshell.screens[0]
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "quickshell:shellUpdate"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: PolkitService.active || !root.open ? WlrKeyboardFocus.None : WlrKeyboardFocus.Exclusive
    anchors { top: true; bottom: true; left: true; right: true }

    onOpenChanged: root.shown = root.open ? 1 : 0
    Component.onCompleted: root.shown = 1
    Behavior on shown {
        NumberAnimation {
            duration: root.open ? Lattice.calm : Lattice.brisk
            easing.type: Easing.BezierSpline
            easing.bezierCurve: root.open ? Lattice.decelerate : Lattice.accelerate
        }
    }

    Rectangle {
        anchors.fill: parent
        color: Lattice.smoke
        opacity: root.shown
        MouseArea { anchors.fill: parent; onClicked: ShellUpdates.closeOverlay() }
    }

    LSurface {
        id: sheet
        level: "sheet"
        anchors.centerIn: parent
        width: Math.min(root.width - Lattice.space8 * 2, Lattice.s(520))
        height: Math.min(root.height - Lattice.space8 * 2, Lattice.s(620), column.implicitHeight)
        opacity: root.shown
        scale: 1.04 - 0.04 * root.shown
        focus: true
        Keys.onPressed: event => {
            switch (event.key) {
            case Qt.Key_Escape: ShellUpdates.closeOverlay(); break
            case Qt.Key_Return:
            case Qt.Key_Enter: ShellUpdates.canUpdate ? ShellUpdates.performUpdate() : ShellUpdates.closeOverlay(); break
            case Qt.Key_Down: page.go(Lattice.s(48)); break
            case Qt.Key_Up: page.go(-Lattice.s(48)); break
            case Qt.Key_PageDown: page.go(page.height * 0.8); break
            case Qt.Key_PageUp: page.go(-page.height * 0.8); break
            default: return
            }
            event.accepted = true
        }
        MouseArea { anchors.fill: parent }

        ColumnLayout {
            id: column
            anchors.fill: parent
            spacing: 0

            RowLayout {
                Layout.fillWidth: true
                Layout.margins: Lattice.space7
                Layout.rightMargin: Lattice.space5
                Layout.bottomMargin: Lattice.space5
                spacing: Lattice.space5

                UpdateMark {
                    visible: !mascot.active
                    size: Lattice.s(40)
                    ink: Lattice.text
                    accent: Lattice.accent
                    track: Lattice.track
                    progress: ShellUpdates.isUpdating ? ShellUpdates.updateProgress : 1
                }
                MascotImage {
                    id: mascot
                    Layout.preferredWidth: Lattice.s(72)
                    Layout.preferredHeight: Lattice.s(72)
                    surface: "updates"
                    pose: ShellUpdates.hasUpdate ? "update-ready" : "success-celebrate"
                }
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 0
                    LText { Layout.fillWidth: true; kind: "subtitle"; text: ShellUpdates.headline }
                    LText { Layout.fillWidth: true; text: ShellUpdates.standing; color: Lattice.textSecondary }
                }
                LButton {
                    Layout.alignment: Qt.AlignTop
                    kind: "subtle"
                    icon: "dismiss"
                    tip: Translation.tr("Close")
                    onClicked: ShellUpdates.closeOverlay()
                }
            }

            Flickable {
                id: page
                function go(by: real): void { page.contentY = Lattice.clamp(page.contentY + by, 0, Math.max(0, page.contentHeight - page.height)) }
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.preferredHeight: news.implicitHeight
                contentHeight: news.implicitHeight
                boundsBehavior: Flickable.StopAtBounds
                clip: true
                ScrollBar.vertical: LScrollBar {}

                ColumnLayout {
                    id: news
                    x: Lattice.space7
                    width: page.width - Lattice.space7 * 2
                    spacing: 0

                    Repeater {
                        model: ShellUpdates.notices
                        LInfoBar {
                            required property var modelData
                            Layout.fillWidth: true
                            Layout.bottomMargin: Lattice.space4
                            severity: modelData.bad ? "critical" : "caution"
                            title: modelData.title
                            text: modelData.text
                        }
                    }
                    LText {
                        visible: !ShellUpdates.hasUpdate && ShellUpdates.newsRows.length > 0
                        Layout.bottomMargin: Lattice.space3
                        kind: "bodyStrong"
                        text: Translation.tr("Recent History")
                    }
                    Repeater {
                        model: ShellUpdates.newsRows
                        RowLayout {
                            id: line
                            required property var modelData
                            required property int index
                            readonly property string row: line.modelData.row
                            Layout.fillWidth: true
                            Layout.topMargin: line.index === 0 ? 0 : line.row === "release" ? Lattice.space7 : line.row === "kind" ? Lattice.space5 : line.row === "area" ? Lattice.space4 : Lattice.space2
                            spacing: Lattice.space4
                            LText {
                                visible: line.row === "note" && line.modelData.columns
                                Layout.preferredWidth: Lattice.s(92)
                                Layout.alignment: Qt.AlignTop
                                text: line.modelData.area ?? ""
                                color: Lattice.textSecondary
                            }
                            LText {
                                Layout.fillWidth: true
                                kind: line.row === "release" ? "bodyLarge" : line.row === "kind" || line.row === "area" ? "bodyStrong" : "body"
                                wrapMode: Text.Wrap
                                text: line.modelData.text
                                color: line.row === "summary" ? Lattice.textSecondary : Lattice.text
                            }
                        }
                    }

                    LButton {
                        id: fold
                        Layout.topMargin: Lattice.space4
                        Layout.leftMargin: -Lattice.space4
                        Layout.bottomMargin: Lattice.space4
                        kind: "subtle"
                        icon: root.detailsOpen ? "chevron-up" : "chevron-down"
                        text: Translation.tr("Details")
                        onClicked: root.detailsOpen = !root.detailsOpen
                    }
                    Loader {
                        Layout.fillWidth: true
                        Layout.bottomMargin: Lattice.space5
                        active: root.detailsOpen
                        visible: active
                        sourceComponent: ColumnLayout {
                            spacing: Lattice.space2
                            Repeater {
                                model: ShellUpdates.details()
                                RowLayout {
                                    id: fact
                                    required property var modelData
                                    Layout.fillWidth: true
                                    spacing: Lattice.space4
                                    LText { Layout.preferredWidth: Lattice.s(120); Layout.alignment: Qt.AlignTop; kind: "caption"; text: fact.modelData.name; color: Lattice.textSecondary }
                                    LText { Layout.fillWidth: true; kind: "caption"; text: fact.modelData.text; wrapMode: Text.Wrap }
                                    LText { visible: text.length > 0; kind: "caption"; text: fact.modelData.end ?? ""; color: Lattice.textSecondary }
                                }
                            }
                            LButton {
                                Layout.topMargin: Lattice.space3
                                icon: "copy"
                                text: Translation.tr("Copy diagnostics")
                                onClicked: {
                                    Quickshell.clipboardText = ShellUpdates.getDiagnostics()
                                    text = Translation.tr("Copied")
                                }
                            }
                        }
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: Lattice.controlHeight + Lattice.space7 * 2
                color: Lattice.dialogFooter
                bottomLeftRadius: sheet.radius - 1
                bottomRightRadius: sheet.radius - 1

                Rectangle { width: parent.width; height: 1; color: Lattice.divider; visible: !ShellUpdates.isUpdating }
                LProgress {
                    visible: ShellUpdates.isUpdating
                    width: parent.width
                    value: ShellUpdates.updateProgress
                    indeterminate: ShellUpdates.updateTotalSteps === 0
                }

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: Lattice.space7
                    anchors.rightMargin: Lattice.space7
                    spacing: Lattice.space3

                    LText {
                        visible: ShellUpdates.isUpdating
                        kind: "bodyStrong"
                        text: ShellUpdates.updateStage
                    }
                    LText {
                        Layout.fillWidth: true
                        text: ShellUpdates.isUpdating ? ShellUpdates.updateDetail
                            : ShellUpdates.trouble || (ShellUpdates.hasUpdate ? Translation.tr("Your settings and edits stay") : "")
                        kind: ShellUpdates.isUpdating ? "body" : "caption"
                        wrapMode: ShellUpdates.isUpdating ? Text.NoWrap : Text.Wrap
                        maximumLineCount: 4
                        color: !ShellUpdates.isUpdating && ShellUpdates.trouble.length > 0 ? Lattice.critical : Lattice.textSecondary
                    }
                    LText { visible: ShellUpdates.isUpdating; tabular: true; text: ShellUpdates.progressText }
                    LButton {
                        visible: !ShellUpdates.isUpdating && (ShellUpdates.hasUpdate || ShellUpdates.available)
                        enabled: !ShellUpdates.isChecking
                        text: ShellUpdates.hasUpdate ? Translation.tr("Not now") : Translation.tr("Check for updates")
                        onClicked: ShellUpdates.hasUpdate ? ShellUpdates.dismiss() : ShellUpdates.check()
                    }
                    LButton {
                        visible: !ShellUpdates.isUpdating
                        kind: "accent"
                        text: ShellUpdates.canUpdate ? ShellUpdates.actionLabel : Translation.tr("Close")
                        onClicked: ShellUpdates.canUpdate ? ShellUpdates.performUpdate() : ShellUpdates.closeOverlay()
                    }
                }
            }
        }
    }
}
