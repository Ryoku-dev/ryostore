import QtQuick
import Quickshell

// The wallpaper picker Ryoku opens with Super+W. The window exists only while
// the hand is up; the cards stay in Deck, so the next time it opens at once.
Scope {
    id: root

    property bool shown: false
    property string output: ""

    function show(mon) {
        root.output = mon || "";
        library.refresh(root.output);
        root.shown = true;
    }
    function hide() {
        window.lowering = root.shown;       // before shown, or the window goes without lowering the cards
        root.shown = false;
    }
    function toggle(mon) {
        if (root.shown) root.hide();
        else root.show(mon);
    }
    function stateDump() {
        return ({ shown: root.shown, output: root.output, cards: library.cards.length, online: library.online });
    }

    Deck { id: library; watching: root.shown }

    LazyLoader {
        id: window
        property bool lowering: false
        active: root.shown || window.lowering
        Hand {
            deck: library
            open: root.shown
            screen: Quickshell.screens.find(s => s.name === root.output) ?? Quickshell.screens[0]
            onLowered: window.lowering = false
            onDismissed: root.hide()
        }
    }
}
