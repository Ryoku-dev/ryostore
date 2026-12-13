import QtQuick
import Quickshell
import "../../../modules/tansu/polkit"

// Tansu's administrator password prompt (upstream PolkitPrompt). Ryoku's daemon
// stays the polkit agent; PolkitService reads Ryoku's Polkit service and sends
// the answer back through it.
Scope {
    PolkitPrompt {}
}
