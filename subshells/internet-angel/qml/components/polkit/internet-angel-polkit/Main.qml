/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import Quickshell
import shell.services as Ryoku
import "../../../ryoku"
import "../../../modules/polkit"

Scope {
    id: root

    RyokuAdapter {}

    PolkitDialog {
        active: !!(Ryoku.Polkit && Ryoku.Polkit.active)
        message: (Ryoku.Polkit && Ryoku.Polkit.message)
            ? String(Ryoku.Polkit.message) : "Administrator authentication is required."
        errorText: (Ryoku.Polkit && Ryoku.Polkit.error) ? String(Ryoku.Polkit.error) : ""
        busy: !!(Ryoku.Polkit && Ryoku.Polkit.busy)
        onSubmitted: function(pwd) { if (Ryoku.Polkit) Ryoku.Polkit.submit(pwd); }
        onCancelled: { if (Ryoku.Polkit) Ryoku.Polkit.cancel(); }
    }
}
