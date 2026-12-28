pragma ComponentBehavior: Bound
import QtQuick
import inir.services
import inir.modules.iris.style
import inir.modules.iris.prism.core
import inir.modules.iris.prism.model
import inir.modules.iris.prism.controls

// A section's mark where the sidebar has no room for its name: the glyph alone, in full ink for the one on screen.
Item {
    id: root
    property string chapter: ""
    property bool current: false
    // Off while Settings is put away: the mark stays as it was and reads nothing.
    property bool reading: true

    readonly property string glyph: {
        if (root.chapter === "notifications") return root.reading && Notifications.silent ? "notifications_off" : "notifications"
        if (root.chapter === "devices") return Battery.available ? "battery_charging_full" : "stadia_controller"
        return ({ look: "palette", compositor: "select_window", islandDock: "smart_button", desk: "widgets", lockLogin: "lock", tools: "search",
            media: "music_note", hub: "storefront", foot: "info" })[root.chapter] ?? PrismModel.chapterGlyph(root.chapter)
    }
    PrismGlyph {
        anchors.centerIn: parent
        text: root.glyph
        filled: root.current
        iconSize: Math.max(1, Math.round(root.height * 0.84))
        color: root.current ? PrismTheme.ink : PrismTheme.ink2
        Behavior on color { enabled: !Recolour.moving; ColorAnimation { duration: PrismTheme.ms(160); easing.type: Easing.OutCubic } }
    }
}
