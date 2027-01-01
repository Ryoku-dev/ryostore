/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import "../../theme"
import "../../primitives"

// One application: a bone slab with a chunky 2x pixel icon and its name.
// The selected tile turns ember and burns at the edges.
Item {
    id: tile

    property var entry: null
    property string iconSource: ""
    property bool selected: false
    property bool hovered: hover.hovered
    property bool lit: false               // flare when launched
    signal activated()
    signal pointed()

    BoneSlab {
        id: slab
        anchors.fill: parent
        selected: tile.selected
        hovered: tile.hovered && !tile.selected
        pressed: tap.pressed

        Rectangle {
            id: iconWell
            x: 12; y: 8
            width: 40; height: 40
            color: tile.selected ? Pyro.bone : Pyro.char0
            border.width: 2
            border.color: Pyro.ink

            PyroIcon {
                anchors.centerIn: parent
                width: 34; height: 34
                source: tile.iconSource
                sampleSize: 20
                pixel: 2
                selected: tile.selected
            }
        }

        Label {
            anchors {
                left: parent.left; right: parent.right
                top: iconWell.bottom; bottom: parent.bottom
                leftMargin: 12; rightMargin: 12; topMargin: 6; bottomMargin: 12
            }
            verticalAlignment: Text.AlignBottom
            voice: "label"
            size: 13
            text: tile.entry ? tile.entry.name : ""
            color: slab.textColor
            maximumLineCount: 2
            wrapMode: Text.Wrap
        }

        Label {
            anchors { right: parent.right; top: parent.top; margins: 12 }
            voice: "mono"
            size: 13
            visible: tile.selected
            text: "\u21B5"
            color: Pyro.core
        }
    }

    HoverHandler { id: hover; onHoveredChanged: if (hovered) tile.pointed() }
    TapHandler { id: tap; onTapped: tile.activated() }
}
