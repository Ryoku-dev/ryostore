import QtQuick
import Quickshell

// The dock on every screen, for SparkFrost on its own; Ryoku makes one Main
// for each screen itself.
Scope {
    Variants {
        model: Quickshell.screens

        Main {
            required property ShellScreen modelData
            screen: modelData
        }
    }
}
