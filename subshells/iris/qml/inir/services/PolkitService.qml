pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import shell.services as Ryoku

// The authentication request the family's dialog draws, in upstream's PolkitService shape. Ryoku's daemon is the
// polkit agent (Ryoku.Polkit): it takes the request from polkitd, runs PAM and streams the live prompt; this only
// reads it and hands the typed answer back over the daemon socket, so the secret never becomes a process argument
// and no second agent registers beside Ryoku's.
Singleton {
    id: root

    readonly property bool available: true
    readonly property bool active: Ryoku.Polkit.active
    readonly property bool busy: Ryoku.Polkit.busy
    readonly property string error: Ryoku.Polkit.error
    readonly property string info: Ryoku.Polkit.info
    readonly property string fingerprint: Ryoku.Polkit.fingerprint
    // An answer can be typed while a prompt is live and PAM is not still judging the last one.
    readonly property bool interactionAvailable: Ryoku.Polkit.active && !Ryoku.Polkit.busy
    // Upstream's flow object: the action's message, PAM's prompt and whether the answer may show as typed.
    readonly property var flow: Ryoku.Polkit.active ? ({
        message: Ryoku.Polkit.message,
        inputPrompt: Ryoku.Polkit.prompt,
        responseVisible: Ryoku.Polkit.echo
    }) : null

    readonly property string rawMessage: String(Ryoku.Polkit.message ?? "").trim()
    readonly property bool batteryChargeLimitRequest: root.rawMessage.includes("battery-charge-limit")
    readonly property string cleanMessage: {
        if (root.batteryChargeLimitRequest)
            return Translation.tr("Do you want to allow this app to make changes to your device?")
        return root.rawMessage.endsWith(".") ? root.rawMessage.slice(0, -1) : root.rawMessage
    }
    readonly property string cleanPrompt: {
        const prompt = String(Ryoku.Polkit.prompt ?? "").trim()
        const cleaned = prompt.endsWith(":") ? prompt.slice(0, -1) : prompt
        if (cleaned.length > 0)
            return cleaned
        return Ryoku.Polkit.echo ? Translation.tr("Input") : Translation.tr("Password")
    }
    readonly property string actionLabel: root.batteryChargeLimitRequest
        ? Translation.tr("Charge limit")
        : Translation.tr("Authentication")

    function submit(text: string): void { Ryoku.Polkit.submit(text) }
    function cancel(): void { Ryoku.Polkit.cancel() }
}
