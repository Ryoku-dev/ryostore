pragma Singleton
pragma ComponentBehavior: Bound

// Ryoku adapter: the daemon is the PolicyKit agent and streams the prompt on
// the `polkit` topic (Ryoku.Polkit). `flow` mirrors the members upstream reads
// from Quickshell's AuthFlow; there is no PolkitAgent here.

import QtQuick
import Quickshell
import "../modules/common"
import shell.services as Ryoku

Singleton {
    id: root
    readonly property var agent: null
    readonly property bool active: Ryoku.Polkit.active
    readonly property var flow: Ryoku.Polkit.active ? authFlow : null
    // false while an answer is with PAM; a failed attempt makes it true again
    readonly property bool interactionAvailable: Ryoku.Polkit.active && !Ryoku.Polkit.busy
    property string cleanMessage: {
        if (!root.flow) return "";
        return root.flow.message.endsWith(".")
            ? root.flow.message.slice(0, -1)
            : root.flow.message
    }
    property string cleanPrompt: {
        const inputPrompt = root.flow?.inputPrompt.trim() ?? "";
        const cleanedInputPrompt = inputPrompt.endsWith(":") ? inputPrompt.slice(0, -1) : inputPrompt;
        const usePasswordChars = !root.flow?.responseVisible ?? true
        return cleanedInputPrompt || (usePasswordChars ? Translation.tr("Password") : Translation.tr("Input"))
    }

    function cancel() {
        Ryoku.Polkit.cancel()
    }

    function submit(string) {
        Ryoku.Polkit.submit(string)
    }

    QtObject {
        id: authFlow
        readonly property string message: Ryoku.Polkit.message
        readonly property string inputPrompt: Ryoku.Polkit.prompt
        readonly property bool responseVisible: Ryoku.Polkit.echo
        readonly property string supplementaryMessage: Ryoku.Polkit.error || Ryoku.Polkit.info
        readonly property bool supplementaryIsError: Ryoku.Polkit.error !== ""
        readonly property bool isResponseRequired: Ryoku.Polkit.prompt !== ""
        signal authenticationFailed()

        function submit(string) {
            Ryoku.Polkit.submit(string)
        }
        function cancelAuthenticationRequest() {
            Ryoku.Polkit.cancel()
        }
    }

    Connections {
        target: Ryoku.Polkit
        function onErrorChanged() {
            if (Ryoku.Polkit.error !== "")
                authFlow.authenticationFailed();
        }
    }
}
