// SPDX-FileCopyrightText: 2026 Brando Giuffrida
// SPDX-License-Identifier: GPL-3.0-or-later
// Adapted for Waffle from upstream shell/qml/Alphabet.qml (c010b92).

pragma ComponentBehavior: Bound

import QtQuick
import inir.modules.waffle.looks
import inir.services

// The alphabet beside Start's "All apps" (docs/start-menu.md §5.3): every
// letter that has apps, sized to fit. Under the pointer the letters near it
// swell and push out towards the list in a wave, the one under it on a
// pill; nothing else moves until a press: a press chooses that letter (the
// list keeps only its apps), a drag along it chooses each letter it passes,
// a click on the chosen one lets go when `clickAgain`. The wheel steps to
// the letter before or after when `wheelSteps` and a letter is chosen,
// else it asks the list to scroll. With reduced motion only the pill marks
// the letter under the pointer. A dot marks a letter with a new app (§5.6).
//
// Cost: at most the alphabet's letters move, by scale and translation, never
// by layout; the hover changes nothing outside it.
Item {
    id: alphabet

    // [{letter, isNew}], AppModel.letters.
    property var letters: []
    // The letter chosen, "" for none (AppModel.letter).
    property string current: ""
    property bool clickAgain: true
    property bool wheelSteps: true
    // The letter under the pointer, -1 when it's away.
    readonly property int hoveredIndex: pointer >= 0 ? Math.max(0, Math.min(letters.length - 1, Math.floor(pointer))) : -1
    readonly property int currentIndex: letters.findIndex(l => l.letter === current)
    // Where the pointer is, in letters from the top; -1 when it's away.
    property real pointer: -1
    // A letter to keep only its apps, "" to let go.
    signal chosen(string letter)
    // The wheel over it, for the list, in pixels (positive: up).
    signal scrollRequested(real delta)

    // The letter `by` places after the chosen one, the first or the last
    // when none is; none past the ends.
    function stepLetter(by) {
        if (letters.length === 0) {
            return
        }
        const from = currentIndex
        const to = from < 0 ? (by > 0 ? 0 : letters.length - 1) : from + by
        if (to >= 0 && to < letters.length && to !== from) {
            chosen(letters[to].letter)
        }
    }

    implicitWidth: 24
    readonly property real step: letters.length > 0 ? Math.min(Lattice.s(22), height / letters.length) : 0
    // How far the wave reaches, in letters, and how much it swells.
    readonly property real reach: 3

    Accessible.role: Accessible.List
    Accessible.name: Translation.tr("Jump to a letter")

    Column {
        id: column
        objectName: "alphabetLetters"
        width: parent.width
        y: Math.max(0, (alphabet.height - alphabet.step * alphabet.letters.length) / 2)

        Repeater {
            model: alphabet.letters

            delegate: Item {
                id: entry
                required property var modelData
                required property int index
                readonly property bool chosen: modelData.letter === alphabet.current
                readonly property bool hovered: index === alphabet.hoveredIndex
                // 1 under the pointer, 0 beyond the wave.
                readonly property real near: alphabet.pointer < 0 ? 0
                    : Math.max(0, 1 - Math.abs(index + 0.5 - alphabet.pointer) / alphabet.reach)
                readonly property real swell: near * (Lattice.motion ? 1 : 0)
                // The chosen letter's filled pill, unless the wave swells it
                // into its neighbours: then its colour alone marks it.
                readonly property bool filled: chosen && (hovered || swell < 0.5)
                width: column.width
                height: alphabet.step
                z: near

                Accessible.role: Accessible.Button
                Accessible.name: modelData.letter
                Accessible.checkable: true
                Accessible.checked: chosen
                Accessible.onPressAction: alphabet.chosen(chosen && alphabet.clickAgain ? "" : modelData.letter)

                // The pill and its letter swell together.
                Item {
                    anchors.fill: parent
                    scale: 1 + 1.2 * entry.swell
                    transform: Translate { x: (alphabet.LayoutMirroring.enabled ? 1 : -1) * Lattice.s(26) * entry.swell }

                    Rectangle {
                        objectName: "alphabetPill"
                        anchors.centerIn: parent
                        width: Math.min(parent.width, alphabet.step + 2)
                        height: width
                        radius: width / 2
                        visible: entry.filled || entry.hovered
                        color: entry.filled ? Lattice.accent : Qt.rgba(Lattice.accent.r, Lattice.accent.g, Lattice.accent.b, 0.18)
                    }
                    Text {
                        objectName: "alphabetLetter"
                        anchors.centerIn: parent
                        text: entry.modelData.letter
                        color: entry.filled ? Lattice.accentInk : entry.chosen || entry.hovered ? Lattice.accent : Lattice.textSecondary
                        font.pixelSize: Math.max(8, Math.min(Lattice.caption, alphabet.step * 0.8))
                        font.weight: entry.chosen || entry.hovered ? Font.Bold : Font.DemiBold
                    }
                }
                Rectangle {
                    objectName: "alphabetNew"
                    visible: entry.modelData.isNew === true
                    anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                    width: 4
                    height: 4
                    radius: 2
                    color: Lattice.accent
                }
            }
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        preventStealing: true
        cursorShape: Qt.PointingHandCursor
        // The press began on the chosen letter: a click there lets go, a
        // drag away chooses as it goes.
        property bool onChosen: false
        property bool moved: false
        // The wheel's turn not yet a letter, in eighths of a degree.
        property real turned: 0

        function place(y) {
            if (alphabet.step > 0) {
                alphabet.pointer = Math.max(0, Math.min(alphabet.letters.length - 0.001, (y - column.y) / alphabet.step))
            }
        }

        onPositionChanged: mouse => {
            const before = alphabet.hoveredIndex
            place(mouse.y)
            if (pressed && alphabet.hoveredIndex !== before && alphabet.hoveredIndex >= 0) {
                moved = true
                alphabet.chosen(alphabet.letters[alphabet.hoveredIndex].letter)
            }
        }
        onPressed: mouse => {
            place(mouse.y)
            moved = false
            if (alphabet.hoveredIndex < 0) {
                return
            }
            const letter = alphabet.letters[alphabet.hoveredIndex].letter
            onChosen = letter === alphabet.current
            if (!onChosen) {
                alphabet.chosen(letter)
            }
        }
        onReleased: {
            if (onChosen && !moved && alphabet.clickAgain) {
                alphabet.chosen("")
            }
            onChosen = false
        }
        onExited: alphabet.pointer = -1

        // The wheel: a mouse's notch a letter; a touchpad's moves add up to
        // one every 30 pixels. Qt on Wayland gives both pixels: a notch is
        // 120 units for 15 pixels, a touchpad 12 units a pixel.
        onWheel: wheel => {
            const angle = wheel.angleDelta.y
            const pixels = wheel.pixelDelta.y
            const touchpad = pixels === 0 ? Math.abs(angle) < 120 : Math.abs(angle) >= 10 * Math.abs(pixels)
            if (!alphabet.wheelSteps || alphabet.current === "") {
                turned = 0
                // A notch three rows, as the list's own wheel.
                alphabet.scrollRequested(touchpad && pixels !== 0 ? pixels : angle / 120 * 48 * 3)
                return
            }
            const notch = touchpad ? 360 : 120
            turned += angle
            while (Math.abs(turned) >= notch) {
                alphabet.stepLetter(turned > 0 ? -1 : 1)
                turned -= turned > 0 ? notch : -notch
            }
        }
    }
}
