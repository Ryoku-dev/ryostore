pragma Singleton

import Quickshell
import shell.services as Ryoku

// Upstream's session verbs over Ryoku's. Ryoku has no hibernate, so both hibernate verbs suspend,
// as upstream does where hibernate is unavailable. Its sleep and lock signals fed
// upstream's idle monitors, which Ryoku's idle daemon replaces.
Singleton {
    id: root

    property bool locked: false

    signal aboutToSleep
    signal resumed
    signal lockRequested
    signal unlockRequested

    function logout(): void {
        Ryoku.SessionActions.run("logout");
    }

    function suspend(): void {
        Ryoku.SessionActions.run("suspend");
    }

    function suspendThenHibernate(): void {
        suspend();
    }

    function hibernate(): void {
        suspend();
    }

    function poweroff(): void {
        Ryoku.SessionActions.run("shutdown");
    }

    function reboot(): void {
        Ryoku.SessionActions.run("reboot");
    }

    function exec(command: list<string>): bool {
        // A session manager's command line (`<name>ctl suspend`) means its verb.
        let name = command[0] ?? "";
        if (name.endsWith("ctl") && command.length === 2)
            name = command[1];
        else if (name.endsWith("ctl") && command.length === 3 && command[1] === "terminate-user" && !command[2])
            name = "logout";

        const verbs = {
            logout,
            suspend,
            suspendthenhibernate: suspendThenHibernate,
            hibernate,
            poweroff,
            reboot
        };
        const verb = verbs[name.replace(/[-_]/g, "").toLowerCase()];
        verb?.();
        return !!verb;
    }
}
