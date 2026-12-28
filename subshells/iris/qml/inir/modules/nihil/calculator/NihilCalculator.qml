pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import inir.modules.common
import inir.modules.common.functions
import inir.services
import inir.modules.nihil.style

// A calculator: a line to write on, the answer as it is written, the keys for a hand on the mouse, and what was worked
// out before. The line keeps the keyboard the whole time; Enter keeps a sum, and the arrows walk back through them.
FocusScope {
    id: root

    property var screen: null
    property bool open: false
    property bool slim: false

    readonly property bool narrow: root.slim || root.width < NihilStyle.s(600)
    readonly property real side: NihilStyle.s(16)
    readonly property real idealWidth: NihilStyle.s(348)
    readonly property real idealHeight: NihilStyle.s(508)
    readonly property var tape: Array.from(Config.options?.nihil?.calculator?.tape ?? [])
    // The line of the tape the arrows are on; none while a new one is written.
    property int at: -1
    property bool copied: false
    // Enter came before the answer: it is kept as soon as it is known.
    property bool hurried: false
    readonly property var keys: ["C", "(", ")", "÷", "7", "8", "9", "×", "4", "5", "6", "−", "1", "2", "3", "+", "0", ".", "%", "="]

    function find(): void { line.take() }
    function plain(value: string): string { return value.replace(/^[≈~]\s*/, "") }
    function write(tape: var): void { Config.setNestedValue("nihil.calculator.tape", tape) }
    function keep(): void {
        const words = line.text.trim()
        if (words.length === 0) return
        if (sum.answer.length === 0) { root.hurried = true; return }
        root.hurried = false
        root.write([{ of: words, is: sum.answer }].concat(root.tape.filter(entry => entry.of !== words)).slice(0, 60))
        root.show(root.plain(sum.answer))
    }
    // What was worked out goes on in the line: the next key adds to it.
    function show(words: string): void { root.at = -1; line.clear(); line.put(words); line.resume() }
    function press(key: string): void {
        if (key === "C") { line.clear(); root.at = -1 }
        else if (key === "=") root.keep()
        else line.put(key)
        line.resume()
    }
    function walk(by: int): void {
        const next = NihilStyle.clamp(root.at + by, -1, root.tape.length - 1)
        if (next === root.at) return
        root.at = next
        line.clear()
        if (next >= 0) line.put(String(root.tape[next].of))
        line.resume()
        rows.positionViewAtIndex(Math.max(0, next), ListView.Contain)
    }
    function copy(value: string): void {
        if (value.length === 0) return
        Quickshell.clipboardText = root.plain(value)
        root.copied = true
        said.restart()
    }

    onOpenChanged: if (root.open) line.take()
    Timer { id: said; interval: 1400; onTriggered: root.copied = false }
    Sum {
        id: sum
        words: root.open ? line.text.trim() : ""
        onWorked: if (root.hurried) root.keep()
    }

    NEmpty {
        anchors.centerIn: parent
        visible: sum.lacking
        icon: "calculator"
        title: Translation.tr("Calculator")
        note: Translation.tr("It needs qalc, from the package libqalculate")
    }

    Item {
        id: desk
        visible: !sum.lacking
        x: root.side
        y: root.side
        width: root.narrow ? root.width - root.side * 2 : Math.min(NihilStyle.s(420), Math.round((root.width - root.side * 3) * 0.54))
        height: root.height - root.side * 2

        NHead {
            id: head
            width: parent.width
            title: Translation.tr("Calculator")
            note: root.copied ? Translation.tr("Copied") : ""
            NButton {
                visible: sum.answer.length > 0
                height: NihilStyle.s(28)
                tone: "transparent"
                icon: "copy"
                Accessible.name: Translation.tr("Copy")
                onClicked: { root.copy(sum.answer); line.resume() }
            }
        }
        NField {
            id: line
            y: head.height + NihilStyle.s(8)
            width: parent.width
            height: NihilStyle.s(48)
            radius: NihilStyle.radiusCard
            focus: true
            mono: true
            clearable: true
            textSize: NihilStyle.s(18)
            placeholder: "12.5% of 80, 3 USD to EUR"
            onEdited: root.hurried = false
            onEntered: root.keep()
            onStepped: by => root.walk(-by)
        }
        // The answer, as large as its room lets it be.
        NDisplay {
            id: result
            readonly property string words: sum.answer.length > 0 ? sum.answer : "0"
            y: line.y + line.height + NihilStyle.s(8)
            width: parent.width - NihilStyle.s(8)
            height: NihilStyle.s(48)
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
            size: NihilStyle.s(result.words.length > 22 ? 18 : result.words.length > 14 ? 24 : 34)
            elide: Text.ElideLeft
            text: result.words
            color: sum.answer.length > 0 ? NihilStyle.accent : NihilStyle.textTertiary
            MouseArea {
                anchors.fill: parent
                enabled: sum.answer.length > 0
                cursorShape: Qt.PointingHandCursor
                Accessible.role: Accessible.Button
                Accessible.name: Translation.tr("Copy") + " " + sum.answer
                onClicked: root.copy(sum.answer)
            }
        }
        Grid {
            id: pad
            readonly property real slot: Math.floor((width - spacing * 3) / 4)
            readonly property real row: Math.floor(Math.min(NihilStyle.s(56), (desk.height - y - (root.narrow ? NihilStyle.s(96) : 0) - spacing * 4) / 5))
            y: result.y + result.height + NihilStyle.s(10)
            width: parent.width
            columns: 4
            spacing: NihilStyle.s(6)
            Repeater {
                model: root.keys
                NButton {
                    required property string modelData
                    readonly property bool figure: /[\d.]/.test(modelData)
                    width: pad.slot
                    height: pad.row
                    highlighted: modelData === "="
                    NText { anchors.centerIn: parent; figures: true; text: modelData; font.pixelSize: NihilStyle.s(18); color: parent.highlighted ? NihilStyle.accentText : NihilStyle.text }
                    tone: figure ? NihilStyle.fill : NihilStyle.fillHover
                    activeFocusOnTab: false
                    Accessible.name: modelData === "C" ? Translation.tr("Clear") : modelData
                    onClicked: root.press(modelData)
                }
            }
        }
    }

    // What was worked out before: under the keys in a narrow panel, beside them in the dashboard.
    Item {
        visible: !sum.lacking
        x: root.narrow ? root.side : desk.x + desk.width + root.side
        y: root.narrow ? desk.y + pad.y + pad.height + NihilStyle.s(10) : root.side
        width: root.width - x - root.side
        height: root.height - y - root.side
        NHead {
            id: before
            visible: !root.narrow
            width: parent.width
            title: Translation.tr("History")
            NButton {
                visible: root.tape.length > 0
                height: NihilStyle.s(28)
                tone: "transparent"
                label: Translation.tr("Clear")
                onClicked: { root.write([]); root.at = -1; line.resume() }
            }
        }
        NText {
            visible: !root.narrow && root.tape.length === 0
            anchors.centerIn: parent
            text: Translation.tr("What you work out stays here")
            font.pixelSize: NihilStyle.textSmall
            color: NihilStyle.textTertiary
        }
        ListView {
            id: rows
            y: root.narrow ? 0 : before.height + NihilStyle.s(8)
            width: parent.width
            height: parent.height - y
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            model: root.tape
            delegate: MouseArea {
                id: entry
                required property var modelData
                required property int index
                width: rows.width
                height: NihilStyle.s(38)
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                Accessible.role: Accessible.Button
                Accessible.name: entry.modelData.of + " = " + entry.modelData.is
                onClicked: root.show(root.plain(String(entry.modelData.is)))
                Rectangle {
                    anchors.fill: parent
                    radius: NihilStyle.radiusSmall
                    color: root.at === entry.index ? NihilStyle.fillHover : entry.containsMouse ? NihilStyle.fill : "transparent"
                    Behavior on color { ColorAnimation { duration: NihilStyle.durationShort } }
                }
                NText {
                    x: NihilStyle.s(10)
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width - worth.width - NihilStyle.s(32)
                    text: String(entry.modelData.of)
                    font.pixelSize: NihilStyle.textSmall
                    color: NihilStyle.textSecondary
                }
                NText {
                    id: worth
                    anchors.right: parent.right
                    anchors.rightMargin: NihilStyle.s(10)
                    anchors.verticalCenter: parent.verticalCenter
                    width: Math.min(implicitWidth, parent.width * 0.55)
                    figures: true
                    text: String(entry.modelData.is)
                    font.weight: Font.DemiBold
                }
            }
        }
    }
}
