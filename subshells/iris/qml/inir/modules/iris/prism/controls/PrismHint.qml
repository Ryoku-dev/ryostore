import QtQuick
import inir.modules.common.widgets
import inir.modules.iris.prism.core

// What a setting is for, said when it is asked: the name held under the pointer, or F1 on the row. The page itself holds
// names and controls.
StyledToolTip {
    id: root
    property string say: ""
    // Broken by words, so a sentence reads as a note and not as a strip across the screen.
    property int most: 52
    function fold(said: string): string {
        const lines = [""]
        for (const word of said.trim().split(/\s+/)) {
            const last = lines[lines.length - 1]
            if (last.length > 0 && last.length + word.length + 1 > root.most) lines.push(word)
            else lines[lines.length - 1] = last.length > 0 ? last + " " + word : word
        }
        return lines.join("\n")
    }
    text: root.say.length > 0 ? root.fold(root.say) : ""
    font.family: PrismTheme.fontMain
    font.pixelSize: PrismTheme.small
    horizontalPadding: 12
    verticalPadding: 8
}
