pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.modules.common
import inir.modules.ansi.style
import inir.modules.ansi.state

// The wallpapers over the whole screen: slats, a map or a tuner over the same shelf of pictures. The line above is a
// prompt: it says the folder, finds a picture by its name or its folder's, and goes to a path written there. Tab opens the
// folders.
FocusScope {
    id: root
    property bool open: false
    property int top0: 0
    property int bottom0: 0
    signal finished()

    readonly property bool online: AnsiState.online
    readonly property string look: root.online ? "web" : AnsiState.gallery === "list" ? "slats" : AnsiState.gallery
    readonly property bool idle: (way.item?.idle ?? false) && !root.drawer
    readonly property var blurs: (head.blurs ? [head.region] : []).concat(drawer.blurs ? [drawer.region] : []).concat(Array.from(way.item?.blurs ?? []))
    // Words worth a key each; what does not fit is left out whole.
    readonly property string hints: Tui.say((root.online ? ["⏎ " + Translation.tr("Wear"), "^f " + (Wallpapers.isFavorite(way.item?.entry?.key ?? "") ? "-" : "+") + "♥", "⇥ " + Translation.tr("Ideas"), way.item?.orders?.length > 0 ? "^o " + Translation.tr("Order") : "",
        way.item?.sources?.length > 1 ? "^←→ " + Translation.tr("Source") : "", "^h ♥ " + Translation.tr("Favorites"), "^w " + Translation.tr("Folder"), "esc " + Translation.tr("Close")] : ["⏎ " + Translation.tr("Wear"), "⇥ " + Translation.tr("Folders"), "^f " + (shelf.hearted(shelf.here) ? "-" : "+") + "♥", "^h ♥ " + Translation.tr("Favorites"), AnsiState.webOffered ? "^w " + Translation.tr("Web") : "",
        "^r " + Translation.tr("Random"), "^d " + Translation.tr("Dark or light"), "^s " + Translation.tr("Style")]).filter(hint => hint.length > 0).join("  "))
    function press(words: string): void {
        const key = words.split(" ")[0]
        if (key === "⏎") root.online ? way.item.wear(false) : shelf.wear(false)
        else if (key === "⇥") root.online ? way.item.pick(way.item.idea + 1) : root.asked = !root.asked
        else if (key === "^←→") way.item.turn(1)
        else if (key === "^o") way.item.sort(way.item.orders[(way.item.orders.findIndex(one => one[0] === way.item.order) + 1) % way.item.orders.length][0])
        else if (key === "^p") folders.pin()
        else if (key === "esc") root.away()
        else if (key.startsWith("^")) root.control(key[1])
    }
    function control(letter: string): bool {
        switch (letter) {
        case "h": sources.flip("hearts"); return true
        case "w": if (AnsiState.webOffered) sources.flip("web"); return true
        case "d": MaterialThemeLoader.setDarkMode(!Appearance.m3colors.darkmode); return true
        case "f": root.online ? way.item?.heart() : shelf.heart(); return true
        }
        if (root.online) return false
        switch (letter) {
        case "s": AnsiState.wearGallery(AnsiState.galleries[(AnsiState.galleries.indexOf(root.look) + 1) % AnsiState.galleries.length]); return true
        case "r": shelf.dice(); return true
        case "p": if (root.drawer) folders.pin(); return root.drawer
        }
        return false
    }

    // ── The folders ─────────────────────────────────────────────────────
    readonly property Item pictures: shelf
    property bool asked: false
    readonly property bool pathy: !root.online && shelf.pathy(find.text)
    readonly property bool drawer: root.open && !root.online && (root.asked || root.pathy)
    onOnlineChanged: { root.asked = false; shelf.words = root.online ? "" : find.text }
    function wrote(text: string): void { if (!root.online) shelf.words = shelf.pathy(text) ? "" : text }
    function write(text: string): void { find.text = text; root.wrote(text) }
    function away(): void {
        if (find.text.length > 0) root.write("")
        else if (root.asked) root.asked = false
        else root.finished()
    }

    function key(event: var): bool {
        if (event.key === Qt.Key_Escape) { root.away(); return true }
        if (event.modifiers & Qt.ControlModifier && (event.key === Qt.Key_Tab || event.key === Qt.Key_Backtab)) { sources.turn(event.key === Qt.Key_Backtab ? -1 : 1); return true }
        if (root.online) {
            if (event.modifiers & Qt.ControlModifier && event.key >= Qt.Key_A && event.key <= Qt.Key_Z && root.control(String.fromCharCode(event.key).toLowerCase())) return true
            // Inside the words, the arrows are the words'.
            if (find.text.length > 0 && !(event.modifiers & Qt.ControlModifier) && (event.key === Qt.Key_Left || event.key === Qt.Key_Right && find.input.cursorPosition < find.text.length)) return false
            return way.item?.key(event) ?? false
        }
        if (event.key === Qt.Key_Tab || event.key === Qt.Key_Backtab) {
            if (root.pathy) folders.complete()
            else root.asked = !root.asked
            return true
        }
        if (event.modifiers & Qt.AltModifier) switch (event.key) {
        case Qt.Key_Up: shelf.leave(); return true
        case Qt.Key_Left: shelf.back(-1); return true
        case Qt.Key_Right: shelf.back(1); return true
        }
        if (event.modifiers & Qt.ControlModifier && event.key >= Qt.Key_A && event.key <= Qt.Key_Z && root.control(String.fromCharCode(event.key).toLowerCase())) return true
        if (event.key === Qt.Key_Backspace && find.text.length === 0) { shelf.leave(); return true }
        if (root.drawer) return folders.key(event)
        if (way.item?.key(event)) return true
        switch (event.key) {
        case Qt.Key_Return: case Qt.Key_Enter: shelf.wear((event.modifiers & Qt.ShiftModifier) !== 0); return true
        case Qt.Key_Home: shelf.go(0); return true
        case Qt.Key_End: shelf.go(shelf.files.length - 1); return true
        }
        return false
    }

    Keys.onPressed: event => event.accepted = root.key(event)
    function take(): void {
        const asked = AnsiState.asked
        if (!asked || AnsiState.view !== "gallery") return
        AnsiState.asked = null
        if (root.online) way.item?.source(asked.source)
        else shelf.show(shelf.kindOf(asked.source))
        root.write(asked.words)
    }
    Connections { target: AnsiState; function onAskedChanged(): void { Qt.callLater(root.take) } }
    Component.onCompleted: root.take()

    Shelf { id: shelf; open: root.open; curious: root.drawer; output: AnsiState.output; onWorn: stays => { if (!stays) root.finished() } }

    Showing {
        anchors.fill: parent
        source: way.item?.backdrop ?? ""
        noisy: way.item?.noisy ?? false
        opacity: root.open && !root.online && String(source).length > 0 ? 1 : 0
        visible: opacity > 0
        Behavior on opacity { NumberAnimation { duration: Tui.ms(240) } }
    }
    TScan { anchors.fill: parent; visible: strength > 0 && root.open }
    MouseArea { anchors.fill: parent; enabled: root.asked; onClicked: root.asked = false }
    Loader {
        id: way
        anchors.fill: parent
        anchors.topMargin: root.top0 + (root.look === "tuner" ? 0 : Tui.ch + Tui.cw * 2)
        sourceComponent: ({ slats: slats, map: map, tuner: tuner, web: web })[root.look] ?? null
        onLoaded: {
            item.shelf = shelf
            item.open = Qt.binding(() => root.open)
            item.foot = Qt.binding(() => root.bottom0)
            item.hints = Qt.binding(() => root.hints)
            item.drawer = Qt.binding(() => root.drawer ? drawer.width + Tui.cw : 0)
            item.pressed.connect(root.press)
            item.wrote?.connect(root.write)
        }
    }
    Component { id: slats; Slats {} }
    Component { id: map; PictureMap {} }
    Component { id: tuner; Tuner {} }
    Component { id: web; Web { words: root.online ? find.text : "" } }

    Rectangle {
        x: Tui.snapW((parent.width - width) / 2)
        y: Tui.snapH(parent.height / 2)
        visible: bare.shown && root.open && !root.online
        width: (bare.say.length + 4) * Tui.cw
        height: Tui.ch
        color: Tui.bg
        // A folder says it is empty once it had time to be read, and then the folders come by themselves.
        Timer { id: bare; property bool shown: false; readonly property bool empty: shelf.files.length === 0 && !shelf.looking; property string say: Tui.say(shelf.wanted.length > 0 ? Translation.tr("Nothing like that") : Translation.tr("No wallpapers in this folder")); interval: 350; running: bare.empty && !root.online; onTriggered: { bare.shown = true; if (find.text.length === 0) root.asked = true } onEmptyChanged: if (!bare.empty) bare.shown = false }
        TText { x: Tui.cw * 2; say: bare.say; color: Tui.soft }
    }

    TReveal {
        id: head
        open: root.open && !root.idle
        x: Tui.cw
        y: root.top0
        // The tuner writes its number at the other end.
        width: Tui.snapW(root.width) - Tui.cw * 2 - (root.look === "tuner" ? Tui.cw * 34 : 0)
        height: Tui.ch + Tui.cw
        MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons }
        TBox { anchors.fill: parent; tight: true }
        Item {
            x: Tui.cw * 2
            y: Math.round(Tui.cw / 2)
            width: parent.width - Tui.cw * 4
            height: Tui.ch
            Where {
                id: where
                shelf: root.pictures
                most: Math.floor(Tui.cols(parent.width) * 0.36)
                visible: !root.pathy && !root.online
                onAsked: root.asked = !root.asked
                onPicked: path => shelf.enter(path)
            }
            TField {
                id: find
                x: where.visible ? where.width + Tui.cw : 0
                width: Math.max(Tui.cw * 12, sources.x - x - Tui.cw * 2)
                focus: true
                placeholder: root.online ? Translation.tr("Search %1").arg(Wallhaven.providerName(way.item?.provider ?? "wallhaven")) : Translation.tr("Search in %1, or type a path").arg(shelf.title)
                onEdited: text => root.wrote(text)
                input.Keys.priority: Keys.BeforeItem
                // The field answers the arrows and Enter by itself, so they come here first.
                input.Keys.forwardTo: [root]
                Component.onCompleted: input.forceActiveFocus()
            }
            Sources {
                id: sources
                x: (root.online ? parent.width : tab.x - Tui.cw * 2) - width
                shelf: root.pictures
                brief: Tui.cols(root.width) < 190
            }
            TButton {
                id: tab
                visible: !root.online
                x: ways.x - width - Tui.cw * 2
                focusable: false
                hot: "⇥"
                label: Translation.tr("Folders")
                on: root.drawer
                onClicked: root.asked = !root.asked
            }
            TSegmented {
                id: ways
                visible: !root.online
                x: parent.width - width
                width: implicitWidth
                focusable: false
                accessibleName: Translation.tr("Style")
                options: AnsiState.galleries.map(name => ({ value: name, label: AnsiState.galleryNames[name] }))
                current: root.look
                onPicked: value => AnsiState.wearGallery(value)
            }
        }
    }

    TReveal {
        id: drawer
        open: root.drawer
        x: Tui.cw
        y: head.y + head.height + Tui.cw
        width: Tui.cw * Math.min(58, Tui.cols(root.width) - 4)
        readonly property int most: Tui.rows(way.y + (way.item?.spare ?? 0) - drawer.y)
        // As tall as what it says; beside the map, as tall as the map.
        property int tall: root.look === "map" ? drawer.most : Math.min(drawer.most, folders.wants + 2)
        Behavior on tall { enabled: drawer.still && Tui.motion > 0; NumberAnimation { duration: Tui.ms(140); easing.type: Easing.OutCubic } }
        height: drawer.tall * Tui.ch
        MouseArea { anchors.fill: parent; onWheel: wheel => {} }
        TFrame {
            anchors.fill: parent
            ground: true
            focused: true
            pressable: true
            title: Translation.tr("Folders")
            status: shelf.looking ? "…" : ""
            footer: Tui.say(["⏎ " + Translation.tr("Open"), root.pathy ? "⇥ " + Translation.tr("Complete the path") : "^p " + (folders.pinned ? Translation.tr("Unpin") : Translation.tr("Pin")), "esc " + Translation.tr("Close")].join("  "))
            onHinted: words => words.startsWith("⏎") ? folders.use(folders.here, false) : words.startsWith("⇥") ? folders.complete() : root.press(words)
            Folders {
                id: folders
                anchors.fill: parent
                shelf: root.pictures
                room: Math.min(drawer.most, 40) - 2
                open: root.drawer
                text: find.text
                onWent: stays => { root.write(""); root.asked = stays }
                onWrote: text => root.write(text)
            }
        }
    }
}
