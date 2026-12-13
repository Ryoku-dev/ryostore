pragma Singleton
import QtQuick
import Quickshell
import Ryoku.Ui.Singletons

// Ryoku adapter for upstream's KeyboardLayoutService: which keyboard layout is
// active, read from Ryoku's window-manager facade (Wm.keyboardLayout /
// Wm.keyboardLayouts, on every compositor Ryoku runs) instead of
// `hyprctl -j devices`, and switched with Wm.cycleKeyboardLayout(). State only,
// no window: the bar's layout pill and both lockscreen looks read it.
//
//   text: KeyboardLayoutService.code      // "EN", or "" when there is nothing to switch between
//
// Only worth showing when more than one layout is configured, so `code` is empty
// on a one-layout system and every pill hides itself.
Singleton {
    id: root

    // The compositor's name for the active keymap, "English (US)", "Russian", ...
    readonly property string layoutName: Wm.keyboardLayout
    // The configured layouts, as the compositor lists them: xkb codes ("us", "ru")
    // on some, names on others.
    readonly property var layoutIds: Wm.keyboardLayouts || []
    readonly property int layoutCount: root.layoutIds.length

    // The layouts people reach for, by their xkb code. Names for the rows of a
    // layout list; a code that is not here is shown as it is.
    readonly property var commonLayouts: [
        { id: "us", label: "English (US)" }, { id: "gb", label: "English (UK)" },
        { id: "ph", label: "Filipino" }, { id: "es", label: "Spanish" },
        { id: "fr", label: "French" }, { id: "de", label: "German" },
        { id: "it", label: "Italian" }, { id: "pt", label: "Portuguese" },
        { id: "br", label: "Brazilian" }, { id: "ru", label: "Russian" },
        { id: "ua", label: "Ukrainian" }, { id: "tr", label: "Turkish" },
        { id: "jp", label: "Japanese" }, { id: "kr", label: "Korean" },
        { id: "ara", label: "Arabic" }
    ]

    function labelOf(id) {
        const known = root.commonLayouts.find(c => c.id === id)
        return known ? known.label : id
    }

    // What a list of layouts shows: [{ index, id, label }].
    readonly property var layouts: root.layoutIds.map((id, i) => ({
        index: i,
        id: id,
        label: root.labelOf(id)
    }))

    // Which of them is on, as its place in the list: the entry that is the active
    // name, or whose label is, or whose label the active name starts with.
    readonly property int activeIndex: {
        const name = String(root.layoutName).toLowerCase()
        if (name === "")
            return 0
        const ids = root.layoutIds
        for (let i = 0; i < ids.length; i++) {
            if (String(ids[i]).toLowerCase() === name || root.labelOf(ids[i]).toLowerCase() === name)
                return i
        }
        for (let i = 0; i < ids.length; i++) {
            const label = root.labelOf(ids[i]).toLowerCase()
            const first = label.split(" ")[0]
            if (first !== "" && name.indexOf(first) === 0)
                return i
        }
        return 0
    }

    readonly property string code: root.layoutCount > 1 && root.layoutName !== ""
        ? root.layoutName.slice(0, 2).toUpperCase() : ""

    // The next layout, on every keyboard.
    function cycle() {
        Wm.cycleKeyboardLayout()
    }

    // Straight to one layout: the window manager only steps to the next one, so
    // step as many times as it takes.
    function select(index) {
        const n = root.layoutCount
        if (n < 2 || index < 0 || index >= n)
            return
        const steps = ((index - root.activeIndex) % n + n) % n
        for (let i = 0; i < steps; i++)
            Wm.cycleKeyboardLayout()
    }

    // The layout comes live from the window manager.
    function refresh() {
    }
}
