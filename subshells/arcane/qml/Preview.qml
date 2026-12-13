import QtQuick
import Quickshell
import "components/bar/arcane" as A
import "shared" as S

ShellRoot {
    FloatingWindow {
        id: win
        title: "Arcane · Nocturne"
        implicitWidth: 1280
        implicitHeight: 800
        color: "#302e26"
        S.ArcanePalette { id: scheme; night: true }
        Item {
            id: canvas
            anchors.centerIn: parent
            width: Math.min(parent.width,parent.height*16/9)
            height: width*9/16
            Rectangle { anchors.fill: parent; color: "#39372e" }
            Repeater {
                model: 8
                delegate: Rectangle {
                    required property int index
                    anchors.centerIn: parent
                    width: 160+index*116
                    height: width
                    radius: width/2
                    color: "transparent"
                    border.color: "#514735"
                }
            }
            A.Bar {
                id: bar
                x: 5; y: 5; width: parent.width-10; height: 48
                colors: scheme
                output: Quickshell.screens.length ? Quickshell.screens[0].name : ""
                opened: deck.visible || grimoire.visible
                preview: true
                showMedia: false
                showWeather: false
                onDraw: card => { grimoire.visible = false; deck.visible = !deck.visible || card !== ""; if (card !== "") { deck.choose(card); deck.activate() }; if (deck.visible) deck.forceActiveFocus() }
            }
            A.Reading {
                id: deck
                anchors.centerIn: parent; width: Math.min(parent.width-24,920); height: Math.min(parent.height-65,650)
                colors: scheme
                output: bar.output
                preview: true
                active: visible
                onCloseRequested: visible = false
                onGrimoireRequested: { visible = false; grimoire.visible = true; grimoire.focusSearch() }
            }
            S.GrimoireController {
                id: grimoire
                anchors.horizontalCenter: parent.horizontalCenter; y: parent.height*0.19; width: Math.min(parent.width-24,620); height: Math.min(430,parent.height-y-16)
                visible: false
                preview: true
                night: scheme.night
                onCloseRequested: { visible = false; deck.visible = true }
            }
            Timer {
                interval: 1400; running: true
                onTriggered: {
                    deck.choose("magician");
                    if (Quickshell.env("ARCANE_CAPTURE")) capture.start();
                }
            }
            Timer {
                id: capture
                interval: 800
                onTriggered: canvas.grabToImage(function(result) {
                    console.log("Arcane capture", result.saveToFile(Quickshell.env("ARCANE_CAPTURE")))
                }, Qt.size(1920,1080))
            }
        }
    }
}
