import QtQuick
import Quickshell
import "../Core/Windows"
import "../Modules/Pomodoro"

// Full-desktop extras of the minflair subshell: upstream's Pomodoro window,
// opened from the minflair launcher's commands or `minflair open pomodoro`.
// Everything else upstream's shell.qml loaded is the bar entry or a separate
// Ryoku contribution.
Scope {
    id: root

    required property var modelData

    WidgetLoader {
        widgetId: "pomodoro"
        exclusive: false

        sourceComponent: Component {
            Pomodoro {
            }

        }

    }

}
