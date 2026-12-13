pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import "../ryoku"

// Ryoku adapter for ii's polkit agent. Ryoku's daemon is the PolicyKit agent
// (a second agent cannot register), so ii's prompt draws Ryoku's Polkit state
// and answers through it. `flow` keeps the members ii's prompts read from
// Quickshell's AuthFlow; the secret goes to the daemon, never a process argument.
Singleton {
    id: root

    readonly property var host: RyokuHost.polkit
    readonly property var agent: null
    readonly property bool active: root.host ? root.host.active : false
    readonly property var flow: root.active ? flowView : null
    property bool interactionAvailable: root.active && !(root.host?.busy ?? false)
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

    QtObject {
        id: flowView
        readonly property string message: root.host?.message ?? ""
        readonly property string inputPrompt: root.host?.prompt ?? ""
        readonly property bool responseVisible: root.host?.echo ?? false
        readonly property bool isResponseRequired: root.active
        readonly property bool failed: (root.host?.error ?? "") !== ""
        readonly property string supplementaryMessage: root.host?.error || root.host?.info || ""
        readonly property bool supplementaryIsError: (root.host?.error ?? "") !== ""
        readonly property string iconName: ""
    }

    function cancel() {
        if (root.host)
            root.host.cancel();
    }

    function submit(string) {
        if (root.host)
            root.host.submit(string);
    }
}
