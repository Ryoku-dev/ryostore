import QtQuick
import QtQuick.Layouts
import Quickshell
import Ryoku.Ui.Singletons as RyokuUi
import "../../../Core"
import "../../../Core/Components"
import "../../../Core/Services"
import "../../../Core/Utils"

Item {
    id: root

    property color bgColor: Theme.bgSecondary
    property bool compact: false
    property int customHeight: compact ? 20 : SettingsService.barWidgetHeight
    property real containerPadding: compact ? 8 : 10
    property int dotSpacing: compact ? 5 : 6
    readonly property int dotHeight: compact ? 6 : 8
    readonly property int activePillWidth: compact ? 18 : 24
    readonly property int activeWsId: RyokuUi.Wm.focusedWorkspace ? root.wsNum(RyokuUi.Wm.focusedWorkspace) : 1
    readonly property int maxOccupiedWsId: {
        let maxId = 1;
        if (RyokuUi.Wm.workspaces) {
            const list = RyokuUi.Wm.workspaces;
            for (let i = 0; i < list.length; i++) {
                const ws = list[i];
                if (!ws || root.wsNum(ws) <= 0)
                    continue;

                let hasWins = false;
                if (ws.occupied === true)
                    hasWins = true;


                if (hasWins && root.wsNum(ws) > maxId)
                    maxId = root.wsNum(ws);

            }
        }
        return maxId;
    }
    readonly property int visibleWorkspaceCount: Math.min(SettingsService.numberOfWorkspaces, Math.max(Math.max(activeWsId, maxOccupiedWsId) + 1, 5))

    // Ryoku: slots are numbered by the workspace's one-based index (or a
    // numeric name); actions use the Wm opaque id.
    function wsNum(ws) {
        if (!ws || ws.special)
            return -1;
        const n = ws.index > 0 ? ws.index : parseInt(ws.name);
        return Number.isFinite(n) ? n : -1;
    }

    function wsForNum(n) {
        const list = RyokuUi.Wm.workspaces;
        let hit = null;
        for (let i = 0; i < list.length; i++)
            if (root.wsNum(list[i]) === n && (!hit || list[i].output === RyokuUi.Wm.focusedOutput))
                hit = list[i];
        return hit;
    }

    function handleWheel(wheel) {
        const currentId = root.activeWsId;
        const targetId = wheel.angleDelta.y > 0 ? (currentId - 1) : (currentId + 1);
        if (targetId >= 1 && targetId <= 10)
            RyokuUi.Wm.cycleWorkspace(targetId - currentId);

    }

    visible: RyokuUi.Wm.caps.workspaces === true
    implicitHeight: customHeight
    height: customHeight
    Layout.preferredHeight: customHeight
    Layout.preferredWidth: implicitWidth
    Layout.alignment: Qt.AlignVCenter
    implicitWidth: Math.round(hLayout.implicitWidth + (root.bgColor === "transparent" ? 0 : (containerPadding * 2)))
    width: implicitWidth

    Rectangle {
        id: bgContainer

        anchors.fill: parent
        color: root.bgColor
        radius: DisplayProfileService.gameModeActive ? 0 : height / 2
        visible: root.bgColor !== "transparent"

        Behavior on color {
            ColorAnimation {
                duration: Constants.animFast
            }

        }

    }

    MouseArea {
        id: wheelArea

        anchors.fill: parent
        acceptedButtons: Qt.NoButton
        onWheel: (wheel) => {
            return root.handleWheel(wheel);
        }
    }

    Row {
        id: hLayout

        anchors.centerIn: parent
        spacing: root.dotSpacing

        Repeater {
            model: root.usesNumberedWorkspaces ? SettingsService.numberOfWorkspaces : root.workspaces.length

            Item {
                id: wsSlot

                readonly property int wsId: index + 1
                readonly property bool isVisibleSlot: wsId <= root.visibleWorkspaceCount
                readonly property var workspace: root.wsForNum(wsId)
                readonly property bool isActive: root.activeWsId === wsId
                readonly property bool hasActualWindows: {
                    if (workspace && workspace.windows !== undefined) {
                        if (workspace.windows > 0)
                            return true;

                    }

                    return false;
                }
                readonly property bool hasWindows: hasActualWindows
                readonly property bool isHovered: mouseAreaH.containsMouse

                visible: opacity > 0.001
                opacity: isVisibleSlot ? 1 : 0
                height: root.dotHeight
                width: isActive ? root.activePillWidth : root.dotHeight

                Rectangle {
                    id: dotItem

                    anchors.centerIn: parent
                    height: root.dotHeight
                    width: parent.width
                    radius: DisplayProfileService.gameModeActive ? 0 : height / 2
                    color: {
                        if (wsSlot.isActive)
                            return Theme.accent;

                        if (wsSlot.hasWindows)
                            return wsSlot.isHovered ? Qt.rgba(Theme.fg.r, Theme.fg.g, Theme.fg.b, 0.95) : Qt.rgba(Theme.fg.r, Theme.fg.g, Theme.fg.b, 0.65);

                        return wsSlot.isHovered ? Qt.rgba(Theme.fg.r, Theme.fg.g, Theme.fg.b, 0.45) : Qt.rgba(Theme.fg.r, Theme.fg.g, Theme.fg.b, 0.22);
                    }
                    scale: mouseAreaH.pressed ? 0.85 : (wsSlot.isHovered && !wsSlot.isActive ? 1.2 : 1)

                    Behavior on color {
                        ColorAnimation {
                            duration: Constants.animFast
                        }

                    }

                    Behavior on scale {
                        NumberAnimation {
                            duration: Constants.animFast
                            easing.type: Easing.OutQuad
                        }

                    }

                }

                MouseArea {
                    id: mouseAreaH

                    anchors.centerIn: parent
                    width: Math.max(parent.width, 14)
                    height: Math.max(parent.height, 18)
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: RyokuUi.Wm.focusWorkspace(wsSlot.workspace ? wsSlot.workspace.id : String(wsSlot.wsId))
                    onWheel: (wheel) => {
                        return root.handleWheel(wheel);
                    }
                }

                Behavior on width {
                    NumberAnimation {
                        duration: Constants.animNormal
                        easing.type: Easing.OutCubic
                    }

                }

                Behavior on opacity {
                    NumberAnimation {
                        duration: Constants.animFast
                    }

                }

            }

        }

    }

}
