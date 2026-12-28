import QtQuick
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.iris.style
import inir.modules.iris.components

// A key as it is on the keyboard: its word or its mark on one soft cap, as tall as every other.
Rectangle {
    id: root
    property string key: ""
    readonly property var marks: ({
        "Up": "arrow_upward", "Down": "arrow_downward", "Left": "arrow_back", "Right": "arrow_forward",
        "Tab": "keyboard_tab", "Backspace": "backspace", "Space": "space_bar", "Print": "screenshot_monitor", "Shift": "shift",
        "Return": "keyboard_return", "Enter": "keyboard_return",
        "XF86AudioRaiseVolume": "volume_up", "XF86AudioLowerVolume": "volume_down", "XF86AudioMute": "volume_off",
        "XF86AudioMicMute": "mic_off", "XF86AudioPlay": "play_arrow", "XF86AudioPause": "pause", "XF86AudioStop": "stop",
        "XF86AudioNext": "skip_next", "XF86AudioPrev": "skip_previous",
        "XF86MonBrightnessUp": "brightness_high", "XF86MonBrightnessDown": "brightness_low"
    })
    readonly property var words: ({
        "Escape": "Esc", "Slash": "/", "Hash": "#", "Comma": ",", "Period": ".", "Minus": "−", "Equal": "=", "Delete": "Del",
        "Page_Up": "PgUp", "Page_Down": "PgDn", "BracketLeft": "[", "BracketRight": "]", "Semicolon": ";", "Apostrophe": "'", "Grave": "`",
        "mouse_up": "Scroll ↓", "mouse_down": "Scroll ↑", "mouse:272": "LMB", "mouse:273": "RMB",
        "WheelScrollUp": "Scroll ↑", "WheelScrollDown": "Scroll ↓", "WheelScrollLeft": "Scroll ←", "WheelScrollRight": "Scroll →"
    })
    readonly property string mark: root.marks[root.key] ?? ""
    readonly property bool system: ["Super", "Mod", "Meta"].includes(root.key)

    height: Math.round(26 * IrisStyle.density)
    width: Math.max(height, face.width + Math.round(16 * IrisStyle.density))
    radius: IrisStyle.capsule(Math.min(height, Math.round(18 * IrisStyle.density)))
    color: IrisStyle.fillHover

    Item {
        id: face
        anchors.centerIn: parent
        width: root.mark.length > 0 ? glyph.width : word.width
        height: parent.height
        MaterialSymbol {
            id: glyph
            anchors.centerIn: parent
            visible: root.mark.length > 0
            text: root.mark
            iconSize: Math.round(17 * IrisStyle.density)
            color: IrisStyle.text
        }
        IrisText {
            id: word
            anchors.centerIn: parent
            visible: root.mark.length === 0
            text: root.system ? "󰖳" : root.words[root.key] ?? root.key
            font.family: root.system ? Appearance.font.family.iconNerd : IrisStyle.fontRead
            font.pixelSize: IrisStyle.typeMeta
            font.weight: IrisStyle.weight(Font.DemiBold)
            color: IrisStyle.text
        }
    }
}
