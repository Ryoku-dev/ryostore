pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import inir
import inir.services
import inir.services.deferred
import inir.modules.common
import inir.modules.common.functions
import inir.modules.waffle.looks

// A keyboard-driven power dialog. The panel owns the material and all action states.
Scope {
    id: root

    property bool shown: false
    property bool closing: false
    property int currentIndex: 0
    // A pointer resting where the dialog opens leaves the keys' choice alone.
    property bool pointed: false
    property point pointerRest: Qt.point(-1, -1)

    readonly property var focusedScreen: GlobalStates.focusedScreen

    readonly property var mainActions: [
        { icon: "lock-closed", label: Translation.tr("Lock"), run: () => Session.lock() },
        { icon: "weather-moon", label: Translation.tr("Sleep"), run: () => Session.suspend() },
        { icon: "open", label: Translation.tr("Sign out"), run: () => Session.logout() },
        { icon: "arrow-clockwise", label: Translation.tr("Restart"), run: () => Session.reboot() },
        { icon: "power", label: Translation.tr("Shut down"), run: () => Session.poweroff() }
    ]
    readonly property var moreActions: (Session.showHibernateAction
            ? [{ icon: "leaf-two", label: Translation.tr("Hibernate"), run: () => Session.hibernate() }] : [])
        .concat([
            { icon: "pulse", label: Translation.tr("Task Manager"), run: () => Session.launchTaskManager() },
            { icon: "settings-cog-multiple", label: Translation.tr("Firmware settings"), run: () => Session.rebootToFirmware() }
        ])
    readonly property int count: mainActions.length + moreActions.length
    readonly property string warning: SessionWarnings.packageManagerRunning ? Translation.tr("Your package manager is running")
        : SessionWarnings.downloadRunning ? Translation.tr("There might be a download in progress") : ""

    function hide(): void {
        GlobalStates.sessionOpen = false
    }

    function choose(index: int): void {
        const action = root.mainActions.concat(root.moreActions)[index]
        // once chosen it fades out: a second click or Enter in that time must not run it again
        if (!action || !root.shown || root.closing)
            return
        action.run()
        root.hide()
    }

    function present(): void {
        closeTimer.stop()
        root.closing = false
        root.currentIndex = 0
        root.pointed = false
        root.pointerRest = Qt.point(-1, -1)
        SessionWarnings.refresh()
        Qt.callLater(() => root.shown = GlobalStates.sessionOpen)
    }

    Component.onCompleted: if (GlobalStates.sessionOpen) root.present()

    Connections {
        target: GlobalStates
        function onSessionOpenChanged() {
            if (GlobalStates.sessionOpen) {
                root.present()
            } else {
                root.shown = false
                root.closing = true
                closeTimer.restart()
            }
        }
        function onScreenLockedChanged() {
            if (GlobalStates.screenLocked)
                GlobalStates.sessionOpen = false
        }
    }

    Timer {
        id: closeTimer
        interval: Looks.transition.duration.leave + 40
        onTriggered: root.closing = false
    }

    component Action: LButton {
        id: button
        required property var modelData
        required property int index
        property int offset: 0
        readonly property int slot: offset + index
        Layout.fillWidth: true
        Layout.minimumWidth: 0
        Layout.preferredWidth: implicitWidth
        implicitHeight: Lattice.rowHeight
        activeFocusOnTab: false
        text: modelData.label
        icon: modelData.icon
        kind: root.currentIndex === slot ? "accent" : offset ? "subtle" : "standard"
        onHoveredChanged: if (hovered && root.pointed) root.currentIndex = slot
        onClicked: root.choose(slot)
    }

    component Hint: RowLayout {
        id: hint
        property string keyLabel
        property string label
        spacing: Looks.dp(6)
        Rectangle {
            implicitWidth: hintKey.implicitWidth + Looks.dp(12)
            implicitHeight: Looks.dp(22)
            radius: Looks.radius.medium
            color: Qt.alpha(Looks.colors.fg, 0.08)
            WText {
                id: hintKey
                anchors.centerIn: parent
                text: hint.keyLabel
                font.weight: Looks.font.weight.strong
            }
        }
        WText {
            text: hint.label
            color: Looks.colors.subfg
        }
    }

    Loader {
        active: GlobalStates.sessionOpen || root.closing
        sourceComponent: PanelWindow {
            id: win
            screen: root.focusedScreen
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.namespace: "quickshell:session"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: PolkitService.active ? WlrKeyboardFocus.None : WlrKeyboardFocus.Exclusive
            color: "transparent"

            anchors {
                top: true
                bottom: true
                left: true
                right: true
            }

            Item {
                id: backdrop
                anchors.fill: parent
                opacity: root.shown ? 1 : 0
                Behavior on opacity {
                    NumberAnimation { duration: !Looks.transition.enabled ? 0 : root.shown ? Looks.transition.duration.normal : Looks.transition.duration.leave; easing.type: Easing.BezierSpline; easing.bezierCurve: Looks.transition.easing.bezierCurve.decelerate }
                }

                Rectangle {
                    anchors.fill: parent
                    color: Lattice.smoke
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: root.hide()
                }
            }

            Item {
                id: content
                anchors.fill: parent
                focus: true
                HoverHandler {
                    onPointChanged: {
                        const at = point.scenePosition
                        if (root.pointed || !hovered) return
                        if (root.pointerRest.x < 0) root.pointerRest = at
                        else if (Math.abs(at.x - root.pointerRest.x) + Math.abs(at.y - root.pointerRest.y) > 2) root.pointed = true
                    }
                }
                opacity: root.shown ? 1 : 0
                scale: root.shown ? 1 : 1.05
                Behavior on opacity {
                    NumberAnimation { duration: !Looks.transition.enabled ? 0 : root.shown ? Looks.transition.duration.medium : Looks.transition.duration.leave; easing.type: Easing.BezierSpline; easing.bezierCurve: Looks.transition.easing.bezierCurve.decelerate }
                }
                Behavior on scale {
                    NumberAnimation { duration: !Looks.transition.enabled ? 0 : root.shown ? Looks.transition.duration.panel : Looks.transition.duration.leave; easing.type: Easing.BezierSpline; easing.bezierCurve: Looks.transition.easing.bezierCurve.arrive }
                }

                Keys.onPressed: event => {
                    const mainCount = root.mainActions.length
                    const moreCount = root.moreActions.length
                    const key = event.key
                    if (key === Qt.Key_Escape)
                        root.hide()
                    else if (key === Qt.Key_Right || key === Qt.Key_Tab)
                        root.currentIndex = (root.currentIndex + 1) % root.count
                    else if (key === Qt.Key_Left || key === Qt.Key_Backtab)
                        root.currentIndex = (root.currentIndex - 1 + root.count) % root.count
                    else if (key === Qt.Key_Down && root.currentIndex < mainCount)
                        root.currentIndex = mainCount + Math.min(moreCount - 1, Math.floor(root.currentIndex * moreCount / mainCount))
                    else if (key === Qt.Key_Up && root.currentIndex >= mainCount)
                        root.currentIndex = Math.min(mainCount - 1, Math.round((root.currentIndex - mainCount) * (mainCount - 1) / Math.max(1, moreCount - 1)))
                    else if (key === Qt.Key_Return || key === Qt.Key_Enter || key === Qt.Key_Space)
                        root.choose(root.currentIndex)
                    else
                        return
                    event.accepted = true
                }

                LSurface {
                    id: panel
                    anchors.centerIn: parent
                    width: Math.min(content.width - Lattice.space8, Lattice.s(820))
                    height: actions.implicitHeight + 2 * Lattice.space7
                    color: Lattice.dialog
                    MouseArea { anchors.fill: parent }
                }

                ColumnLayout {
                    id: actions
                    anchors.centerIn: panel
                    width: panel.width - 2 * Lattice.space7
                    spacing: Lattice.space4
                    RowLayout {
                        Layout.fillWidth: true
                        Layout.bottomMargin: Lattice.space4
                        spacing: Lattice.space5
                        LAvatar {
                            size: Lattice.s(64)
                            accountName: SystemInfo.displayName || SystemInfo.username
                        }
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: Lattice.space1
                            LText {
                                Layout.fillWidth: true
                                text: SystemInfo.displayName || SystemInfo.username
                                kind: "subtitle"
                            }
                            LText {
                                Layout.fillWidth: true
                                text: [SystemInfo.hostname, Translation.tr("Up for %1").arg((DateTime.uptimeDisplay ?? DateTime.uptime))].filter(Boolean).join("  ·  ")
                                color: Lattice.textSecondary
                            }
                        }
                        LButton {
                            activeFocusOnTab: false
                            icon: "dismiss"
                            kind: "subtle"
                            tip: Translation.tr("Cancel")
                            onClicked: root.hide()
                        }
                    }
                    GridLayout {
                        Layout.fillWidth: true
                        columns: actions.width >= Lattice.s(630) ? root.mainActions.length : 2
                        columnSpacing: Lattice.space3
                        rowSpacing: Lattice.space3
                        Repeater {
                            model: root.mainActions
                            delegate: Action {}
                        }
                    }
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: Lattice.space2
                        LDivider { Layout.fillWidth: true }
                        GridLayout {
                            Layout.fillWidth: true
                            columns: actions.width >= Lattice.s(480) ? root.moreActions.length : 1
                            columnSpacing: Lattice.space3
                            rowSpacing: Lattice.space2
                            Repeater {
                                model: root.moreActions
                                delegate: Action { offset: root.mainActions.length }
                            }
                        }
                    }

                    Rectangle {
                        Layout.alignment: Qt.AlignHCenter
                        Layout.topMargin: Looks.dp(24)
                        visible: root.warning.length > 0
                        implicitWidth: warningRow.implicitWidth + Looks.dp(28)
                        implicitHeight: Looks.dp(36)
                        radius: Lattice.radiusCard
                        color: Qt.alpha(Looks.colors.danger, 0.2)
                        border.width: 1
                        border.color: Qt.alpha(Looks.colors.danger, 0.45)
                        RowLayout {
                            id: warningRow
                            anchors.centerIn: parent
                            spacing: Looks.dp(8)
                            FluentIcon {
                                icon: "alert"
                                implicitSize: Looks.dp(16)
                                color: Looks.colors.danger
                            }
                            WText {
                                text: root.warning
                            }
                        }
                    }
                }

                Rectangle {
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: (Lattice.barBottom ? Lattice.barReach : 0) + Lattice.space7
                    visible: panel.y > implicitHeight + Lattice.space8
                    implicitWidth: hintsRow.implicitWidth + Looks.dp(20)
                    implicitHeight: Looks.dp(36)
                    radius: Lattice.radiusCard
                    color: Lattice.flyout
                    RowLayout {
                        id: hintsRow
                        anchors.centerIn: parent
                        spacing: Looks.dp(14)
                        Hint { keyLabel: "←  →"; label: Translation.tr("Move") }
                        Hint { keyLabel: "Enter"; label: Translation.tr("Choose") }
                        Hint { keyLabel: "Esc"; label: Translation.tr("Back") }
                    }
                }
            }
        }
    }
}
