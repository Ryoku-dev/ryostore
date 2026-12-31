pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import inir.services
import inir.modules.common
import inir.modules.common.pill

/**
 * Workspace dots for one monitor. No numbers, no icons. Active one is a larger
 * filled accent stick; the rest are small and dim, brightening on hover.
 *
 * Read the output-local workspace model and activate its stable identity.
 * Keep slot geometry unchanged: Ame uses slotCenterX as its landing point.
 */
Item {
    id: workspaces

    property string screenName: ""
    property real s: 1
    property real stickW: 21 * s
    property real dotW: 6 * s
    property real gap: 5 * s

    property int hoverIndex: -1

    readonly property var slots: {
        if (CompositorService.isJay)
            return CompositorService.jayWorkspacesOnOutput(workspaces.screenName)
                .map(w => ({ key: w.id, active: w.is_active, canActivate: w.canActivate }))
        if (!CompositorService.isNiri || !NiriService.modelReady)
            return []
        const output = workspaces.screenName || NiriService.currentOutput
        const mine = (NiriService.allWorkspaces ?? []).filter(w => w.output === output)
            .sort((a, b) => a.idx - b.idx)
        // Keep the dynamic empty tail out of the dot row, unless it is
        // active or deliberately named. Hyprland has no implicit empty tail.
        const visible = CompositorService.isHyprland ? mine : mine.filter((w, i) =>
            !(i === mine.length - 1 && !w.is_active && !w.name && !w.active_window_id))
        return visible.map(w => ({ key: w.id, active: w.is_active === true, canActivate: NiriService.actionReady }))
    }

    readonly property int activeIndex: slots.findIndex(sl => sl.active)

    function focusSlot(key): bool {
        if (!slots.some(slot => slot.key === key && slot.canActivate))
            return false
        if (CompositorService.isJay)
            return CompositorService.activateJayWorkspaceOnOutput(workspaces.screenName, key)
        return NiriService.switchToWorkspaceById(key)
    }

    /**
     * Centre x of a dot slot from target layout widths (the active stick is
     * wider). Uses the animation end values, so a focus marker aimed here lands
     * where the dot settles and doesn't chase the width Behavior.
     */
    function slotCenterX(idx) {
        let x = 0;
        for (let i = 0; i < idx; i++)
            x += (i === activeIndex ? stickW : dotW) + gap;
        return x + (idx === activeIndex ? stickW : dotW) / 2;
    }

    readonly property point activeDotPoint: {
        void workspaces.activeIndex;
        void workspaces.width;
        return Qt.point(slotCenterX(Math.max(0, activeIndex)), height / 2);
    }

    implicitWidth: row.implicitWidth
    implicitHeight: row.implicitHeight

    RowLayout {
        id: row
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        spacing: workspaces.gap

        Repeater {
            model: workspaces.slots

            delegate: Item {
                id: slot

                required property var modelData
                required property int index

                readonly property bool isActive: slot.modelData.active

                Layout.preferredWidth: slot.isActive ? workspaces.stickW : workspaces.dotW
                Layout.preferredHeight: 30 * workspaces.s
                Behavior on Layout.preferredWidth {
                    NumberAnimation { duration: PillMotion.fast; easing.type: PillMotion.easeStandard }
                }

                Rectangle {
                    anchors.centerIn: parent
                    width: parent.width
                    height: workspaces.dotW
                    radius: height / 2
                    color: slot.isActive ? PillTheme.vermLit : PillTheme.cream
                    opacity: slot.isActive ? 1.0 : (area.containsMouse ? 0.7 : 0.3)
                    Behavior on opacity { NumberAnimation { duration: PillMotion.fast } }
                }

                MouseArea {
                    id: area
                    anchors.fill: parent
                    anchors.leftMargin: -workspaces.gap / 2
                    anchors.rightMargin: -workspaces.gap / 2
                    anchors.topMargin: -10 * workspaces.s
                    anchors.bottomMargin: -10 * workspaces.s
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: workspaces.focusSlot(slot.modelData.key)
                    onContainsMouseChanged: {
                        if (containsMouse)
                            workspaces.hoverIndex = slot.index;
                        else if (workspaces.hoverIndex === slot.index)
                            workspaces.hoverIndex = -1;
                    }
                }
            }
        }
    }
}
