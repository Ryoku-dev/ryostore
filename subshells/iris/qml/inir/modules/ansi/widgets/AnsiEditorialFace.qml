pragma ComponentBehavior: Bound

import QtQuick
import inir.modules.ansi.style
import "../style/Letters.js" as Letters

// The person's words as a banner: tall letters where they fit, bold ones where they do not.
AnsiFace {
    id: root
    readonly property string composition: String(root.widget.composition ?? "poster")
    readonly property bool quote: root.composition === "quote"
    readonly property bool label: root.composition === "label"
    readonly property bool accents: Boolean(root.widget.showAccent)
    readonly property string caption: String(root.pick("caption", ""))
    readonly property string words: String(root.pick("title", ""))
    readonly property string footer: String(root.pick("footer", ""))
    readonly property int indent: root.label && root.accents ? 3 : 0
    readonly property int room: root.cols - root.indent
    readonly property int spare: root.rows - (root.caption.length > 0 ? 1 : 0) - (root.footer.length > 0 ? 1 : 0)
    // The words broken into lines of tall letters, for the biggest size that holds them all.
    readonly property var set: {
        if (!Letters.writes(root.words.replace(/[,;"“”]/g, ""))) return null
        const dots = text => Array.from(text.toUpperCase()).reduce((sum, c) => sum + Letters.of(c)[0].length + 1, -1)
        for (let size = root.large ? 3 : 2; size > 0; size--) {
            const lines = []
            let line = ""
            let fits = true
            for (const word of root.words.replace(/[,;"“”]/g, "").split(/\s+/).filter(part => part.length > 0)) {
                if (dots(word) * size > root.room) { fits = false; break }
                const next = line.length > 0 ? line + " " + word : word
                if (dots(next) * size <= root.room) line = next
                else { lines.push(line); line = word }
            }
            if (line.length > 0) lines.push(line)
            if (fits && lines.length * (size * 2.5 + 0.5) <= root.spare) return { size: size, lines: lines }
        }
        return null
    }
    readonly property int align: root.quote ? Text.AlignHCenter : Text.AlignLeft

    TText {
        visible: root.label && root.accents
        width: Tui.cw
        height: undefined
        say: Array.from({ length: root.rows }, () => "│").join("\n")
        color: Tui.accent
    }
    TText {
        x: root.indent * Tui.cw
        width: root.room * Tui.cw
        horizontalAlignment: root.align
        say: root.caption
        color: root.widget.textInk("captionColor", Tui.accent)
    }
    Column {
        id: banner
        x: root.indent * Tui.cw
        y: (root.caption.length > 0 ? Tui.ch : 0) + (root.quote ? Math.round((root.spare * Tui.ch - height) / 2) : root.spare * Tui.ch - height - Math.round(Tui.ch / 4))
        width: root.room * Tui.cw
        spacing: Math.round(Tui.ch / 2)
        Repeater {
            model: root.set?.lines ?? []
            TBig {
                required property string modelData
                x: root.quote ? Math.round((banner.width - width) / 2) : 0
                text: modelData
                size: root.set?.size ?? 1
                tone: root.widget.textInk("titleColor", Tui.fg)
            }
        }
        TText {
            visible: root.set === null
            width: parent.width
            horizontalAlignment: root.align
            wrapMode: Text.WordWrap
            maximumLineCount: Math.max(1, root.spare)
            say: root.quote ? "“" + root.words + "”" : root.words
            color: root.widget.textInk("titleColor", Tui.fg)
            font.bold: true
        }
    }
    TText {
        x: root.indent * Tui.cw
        y: (root.rows - 1) * Tui.ch
        width: root.room * Tui.cw
        horizontalAlignment: root.align
        say: (root.accents && !root.label && root.footer.length > 0 ? "-- " : "") + root.footer
        color: root.widget.textInk("footerColor", Tui.dim)
    }
}
