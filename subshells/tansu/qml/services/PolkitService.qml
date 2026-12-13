pragma Singleton
import QtQuick
import Quickshell
import shell.services as Ryoku

// Ryoku adapter: the polkit prompt's state, bridged to Ryoku.Polkit. The Ryoku
// daemon is the session's authentication agent (it talks to polkitd and runs PAM);
// this only mirrors its live prompt with upstream's member names so PolkitPrompt.qml
// keeps drawing it, and hands the answer back. No agent is registered here.
//
//   active                 an app is asking for authentication
//   message                "Authentication is required to ..." (no full stop)
//   prompt                 what the field asks for ("Password")
//   passwordMode           the answer is hidden as typed
//   interactionAvailable   the field may be typed into (false while PAM is thinking)
//   failed                 the last try was rejected
//
//   submit(text)  /  cancel()
Singleton {
    id: root

    readonly property bool active: Ryoku.Polkit.active

    readonly property bool interactionAvailable: Ryoku.Polkit.active && !Ryoku.Polkit.busy
    readonly property bool failed: Ryoku.Polkit.error !== ""

    readonly property string message: {
        const m = Ryoku.Polkit.message || ""
        return m.endsWith(".") ? m.slice(0, -1) : m
    }

    readonly property bool passwordMode: !Ryoku.Polkit.echo
    readonly property string prompt: {
        const raw = (Ryoku.Polkit.prompt || "").trim()
        const clean = raw.endsWith(":") ? raw.slice(0, -1).trim() : raw
        return clean !== "" ? clean : (root.passwordMode ? "Password" : "Input")
    }

    function submit(text) {
        Ryoku.Polkit.submit(text)
    }

    function cancel() {
        Ryoku.Polkit.cancel()
    }
}
