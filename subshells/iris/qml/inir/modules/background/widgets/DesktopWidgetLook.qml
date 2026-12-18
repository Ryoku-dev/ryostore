pragma Singleton
pragma ComponentBehavior: Bound
import Quickshell
import inir.modules.common

// The active family's WidgetLook, or the plain one.
Singleton {
    id: root
    FamilyPartLoader { id: provider; part: "widgetLook" }
    WidgetLook { id: plain }
    readonly property var look: provider.item ?? plain
}
