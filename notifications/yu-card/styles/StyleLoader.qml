import QtQuick
import "oriental-brutalismo" as Oriental
import "galdr" as Galdr
import "shizuka" as Shizuka

// Holds the three style objects and resolves an id to one of them.
// Unknown, empty or non-string ids resolve to the default style.
QtObject {
    id: root

    readonly property string defaultId: "oriental-brutalismo"
    readonly property var ids: ["oriental-brutalismo", "galdr", "shizuka"]

    readonly property Oriental.Style orientalBrutalismo: Oriental.Style {}
    readonly property Galdr.Style galdr: Galdr.Style {}
    readonly property Shizuka.Style shizuka: Shizuka.Style {}

    function isKnown(id) {
        return typeof id === "string" && ids.indexOf(id) >= 0;
    }

    function byId(id) {
        if (id === "galdr") return galdr;
        if (id === "shizuka") return shizuka;
        return orientalBrutalismo;
    }
}
