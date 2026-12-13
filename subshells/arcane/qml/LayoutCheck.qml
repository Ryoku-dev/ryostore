import QtQuick
import Quickshell
import "components/bar/arcane" as A
import "components/bar/arcane/Cards.js" as C
import "shared" as S

ShellRoot {
    FloatingWindow {
        implicitWidth: 1100
        implicitHeight: 650
        title: "Arcane layout validation"
        S.ArcanePalette { id: scheme; night: true }
        A.Reading {
            id: deck
            colors: scheme
            output: ""
            preview: true
            motion: false
            width: 1060
            height: 590
        }
        Timer {
            property int i: 0
            property int failures: 0
            property var sizes: [[920,720],[600,470],[340,400]]
            interval: 350
            running: deck.visible
            repeat: true
            onTriggered: {
                if (i > 0 && !deck.currentFaceReady()) { failures++; console.error("CARD_ART_FAIL",deck.selection); }
                if (i > 0 && deck.selection !== "magician") {
                    console.log("LAYOUT",deck.width,deck.height,deck.selection,"view",deck.controlsViewportHeight,"content",deck.controlsContentHeight);
                    if (deck.controlsViewportHeight < 42 || deck.controlsContentHeight <= 8
                        || (deck.width >= 600 && deck.controlsViewportHeight < deck.controlsContentHeight)) {
                        failures++;
                        console.error("ARCANE_LAYOUT_FAIL");
                    }
                }
                if (i >= sizes.length*C.cards.length) { console.log("ARCANE_LAYOUT_DONE",failures); Qt.exit(failures ? 1 : 0); return; }
                var size = sizes[Math.floor(i/C.cards.length)];
                deck.width = size[0]; deck.height = size[1];
                deck.choose(C.cards[i%C.cards.length].id);
                if (deck.selection !== "magician") deck.activate();
                i++;
            }
        }
    }
}
