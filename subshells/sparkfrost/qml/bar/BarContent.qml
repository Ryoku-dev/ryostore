import QtQuick
import "../common"

// What the bar shows, in the style chosen in Settings → Bar:
//   "line"   A, the resonance line;
//   "band"   B, the Terminal band;
//   "shards" C, crystal shards;
//   "engraved" the Ryoku edition's: a sea cut in lines, and the sun of the day.
Item {
    id: frame

    property var screen: null

    // The bar comes down out of the light when it is first shown, and again
    // when its style changes.
    property real born: 0
    NumberAnimation {
        id: arrive
        target: frame
        property: "born"
        from: 0
        to: 1
        duration: Math.max(1, Math.round(700 * Theme.k))
        easing.type: Easing.OutCubic
    }

    Loader {
        id: style
        width: parent.width
        height: parent.height
        y: -10 * (1 - frame.born)
        opacity: frame.born
        onLoaded: arrive.restart()
        sourceComponent: Theme.barStyle === "band" ? band : (Theme.barStyle === "shards" ? shards : (Theme.barStyle === "engraved" ? engraved : line))
    }

    Component {
        id: line

        BarLine {
            screen: frame.screen
        }
    }
    Component {
        id: band

        BarBand {
            screen: frame.screen
        }
    }
    Component {
        id: engraved

        BarEngraved {
            screen: frame.screen
            born: frame.born
        }
    }
    Component {
        id: shards

        BarShards {
            screen: frame.screen
        }
    }
}
