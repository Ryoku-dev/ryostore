import QtQuick
import inir.services
import inir.modules.ansi.style
import inir.modules.ansi.state

// Where the pictures come from: a folder, the ones kept with a heart, the last ones worn, or the web. Always in sight.
TSegmented {
    id: root
    property var shelf: null
    property bool brief: false
    focusable: false
    width: implicitWidth
    accessibleName: Translation.tr("Source")
    options: [{ value: "", label: Translation.tr("Folder") }, { value: "hearts", label: "♥ " + (root.brief ? "" : Translation.tr("Favorites") + " ") + (root.shelf?.hearts.length ?? 0) }, { value: "recent", label: Translation.tr("Recent") }]
        .concat(AnsiState.webOffered ? [{ value: "web", label: Translation.tr("Web") }] : [])
    current: AnsiState.online ? "web" : root.shelf?.kind === "below" ? "" : root.shelf?.kind ?? ""
    onPicked: value => root.go(value)
    function go(kind: string): void {
        if (kind === "web") AnsiState.browseWeb()
        else if (AnsiState.online) AnsiState.leaveWeb(kind)
        else root.shelf.show(kind)
    }
    // There and back with the same key.
    function flip(kind: string): void { root.go(root.current === kind ? "" : kind) }
    function turn(by: int): void { root.go(root.options[(root.at + by + root.options.length) % root.options.length].value) }
}
