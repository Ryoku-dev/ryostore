import QtQuick
import "../../components"
import "../../services"
import "../../theme"
import shell.services as Ryoku

ActionGrid {
    id: root

    signal itemSelected

    // The output Ryoku's confirmation dialog opens on.
    property string monitor: AxctlService.focusedMonitor ? AxctlService.focusedMonitor.name : ""

    layout: "row"
    buttonSize: 48
    iconSize: 20
    spacing: 8

    Component.onCompleted: {
        root.forceActiveFocus();
    }

    actions: [
        {
            icon: Icons.lock,
            tooltip: I18n.t("powermenu.lock_session"),
            session: "lock"
        },
        {
            icon: Icons.suspend,
            tooltip: I18n.t("powermenu.suspend"),
            session: "suspend"
        },
        {
            icon: Icons.logout,
            tooltip: I18n.t("powermenu.exit_axctl"),
            session: "logout"
        },
        {
            icon: Icons.reboot,
            tooltip: I18n.t("powermenu.reboot"),
            session: "reboot"
        },
        {
            icon: Icons.shutdown,
            tooltip: I18n.t("powermenu.power_off"),
            session: "shutdown"
        }
    ]

    // Ryoku's session actions: lock and suspend at once, the rest through the
    // shell's confirmation dialog, after the menu has closed.
    onActionTriggered: action => {
        const session = action.session;
        const mon = root.monitor;
        root.itemSelected();
        Qt.callLater(() => {
            if (session === "lock" || session === "suspend")
                Ryoku.SessionActions.run(session);
            else if (session)
                Ryoku.ShellState.askSessionAction(session, mon);
        });
    }
}
