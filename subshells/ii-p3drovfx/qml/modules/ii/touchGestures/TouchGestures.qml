import QtQuick
import Quickshell
import "../../.."
import "../../common"

Scope {
    id: root

    Variants {
        model: Quickshell.screens
        delegate: GestureFeedbackWindow {
            required property var modelData
            screen: modelData
        }
    }
}
