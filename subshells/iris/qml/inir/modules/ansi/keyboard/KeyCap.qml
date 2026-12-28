import QtQuick
import QtQuick.Layouts
import inir.services.deferred
import inir.modules.shared.onScreenKeyboard
import inir.modules.ansi.style

// The shared key (`OskKey` does the typing, Shift and Caps) as one cell of a drawn table: it brings its right and lower
// line, and the table the other two. Down or held it is written in reverse.
OskKey {
    id: root

    readonly property bool blank: root.shape === "empty"
    readonly property bool lit: root.toggled || root.down
    readonly property bool quiet: root.type !== "normal" || root.shape === "fn" || root.isEnter || root.isBackspace || root.keycode === 15
    baseWidth: Tui.cw * 6
    baseHeight: Tui.ch * 2
    widthMultiplier: ({ normal: 1, fn: 1, tab: 1.5, caps: 2, shift: 2, control: 8 / 6 })
    heightMultiplier: ({ normal: 1, fn: 1, tab: 1, caps: 1, shift: 1, control: 1 })
    rippleEnabled: false
    pressScaleEnabled: false
    cookieMorphing: false
    buttonRadius: 0
    buttonRadiusPressed: 0
    colBackground: "transparent"
    colBackgroundHover: root.blank ? "transparent" : Tui.hover
    colBackgroundToggled: Tui.accent
    colBackgroundToggledHover: Tui.accent

    contentItem: Item {
        anchors.fill: parent
        Rectangle { anchors.fill: parent; visible: root.lit && !root.blank; color: Tui.accent }
        Rectangle { anchors.right: parent.right; width: 1; height: parent.height; color: Tui.line }
        Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: 1; color: Tui.line }
        TText {
            anchors.horizontalCenter: parent.horizontalCenter
            y: Math.round((parent.height - Tui.ch) / 2)
            elide: Text.ElideNone
            // The arrows some layouts write are not in the typeface.
            readonly property string said: word.replace(/[⇦⇨⇧⇩]/g, sign => ({ "⇦": "←", "⇨": "→", "⇧": "↑", "⇩": "↓" })[sign])
            readonly property string word: root.isBackspace ? "←" : root.isEnter ? "↵" : root.shape === "space" ? "␣"
                : root.toggled && root.keyData.labelToggled ? root.keyData.labelToggled
                : Ydotool.shiftMode === 2 ? root.keyData.labelCaps || root.keyData.labelShift || root.keyData.label
                : Ydotool.shiftMode === 1 ? root.keyData.labelShift || root.keyData.label : root.keyData.label
            // "Alt Gr" in five cells.
            say: (said.length + 1) * Tui.cw > parent.width ? said.replace(" ", "") : said
            label: root.quiet
            color: root.lit ? Tui.inkOnAccent : root.quiet ? Tui.soft : Tui.fg
            font.bold: root.lit || !root.quiet
        }
    }
}
