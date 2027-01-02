import QtQuick
import Quickshell
import Quickshell.Wayland
import Lithic
import shell.services as Ryoku
import shell.barkit as Style

// The hand: cards fanned along the bottom edge, with their title plate above.
PanelWindow {
    id: root

    required property var deck
    property bool open: false
    signal lowered()
    signal dismissed()

    readonly property var filters: ["All", "Images", "Wallpaper Engine"]
    property int filter: 0
    readonly property var cards: root.deck.online ? root.deck.results
        : root.filter === 0 ? root.deck.cards
        : root.deck.cards.filter(c => (c.kind === "image") === (root.filter === 1))

    property int selected: 0
    property bool glide: false
    property bool placed: false
    property real position: root.selected
    Behavior on position { enabled: root.glide; NumberAnimation { duration: Ryoku.Motion.dur(280); easing.type: Easing.OutCubic } }
    property real rise: 0
    Behavior on rise { NumberAnimation { duration: Ryoku.Motion.dur(root.open ? 420 : 260); easing.type: Easing.OutCubic } }

    readonly property real unit: Math.max(0.7, Math.min(1.6, root.height / 1080))
    readonly property var card: root.cards[root.selected] ?? null

    color: "transparent"
    anchors { left: true; right: true; top: true; bottom: true }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "ryoku-tefuda"
    WlrLayershell.keyboardFocus: root.open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    Component.onCompleted: { root.deck.online = false; root.place(); root.rise = root.open ? 1 : 0; keys.forceActiveFocus(); }
    onOpenChanged: {
        if (!root.open && root.rise === 0) root.lowered();
        root.rise = root.open ? 1 : 0;
        if (root.open) { root.deck.online = false; root.placed = false; root.place(); keys.forceActiveFocus(); }
    }
    onRiseChanged: if (!root.open && root.rise === 0) root.lowered()
    onCardsChanged: {
        if (!root.placed && !root.deck.online) root.place();
        else if (root.selected >= root.cards.length) root.go(root.cards.length - 1, false);
    }
    onSelectedChanged: if (root.deck.online && root.selected >= root.cards.length - 5) root.deck.more()

    function go(index, animated) {
        root.glide = animated;
        root.selected = Math.max(0, Math.min(root.cards.length - 1, index));
        root.glide = true;
    }
    // Start on the wallpaper in use.
    function place() {
        root.go(Math.max(0, root.cards.findIndex(c => c.path === root.deck.current)), false);
        root.placed = root.cards.length > 0;
    }
    function setFilter(index) {
        root.filter = (index + root.filters.length) % root.filters.length;
        root.place();
    }
    function play(alsoUse) {
        if (!root.card) return;
        if (root.deck.online) root.deck.save(root.card, alsoUse);
        else { root.deck.use(root.card); root.dismissed(); }
    }
    function setOnline(on) {
        root.deck.online = on;
        root.deck.error = "";
        if (on) { root.go(0, false); field.text = ""; root.deck.find(""); field.forceActiveFocus(); }
        else { root.place(); keys.forceActiveFocus(); }
    }

    MouseArea { anchors.fill: parent; enabled: root.open; onClicked: root.dismissed() }

    Item {
        id: keys
        anchors.fill: parent
        focus: true
        Keys.onPressed: event => {
            const ctrl = event.modifiers & Qt.ControlModifier;
            switch (event.key) {
            case Qt.Key_Right: case Qt.Key_Down: case Qt.Key_L: root.go(root.selected + 1, true); break;
            case Qt.Key_Left: case Qt.Key_Up: case Qt.Key_H: root.go(root.selected - 1, true); break;
            case Qt.Key_PageDown: root.go(root.selected + 5, true); break;
            case Qt.Key_PageUp: root.go(root.selected - 5, true); break;
            case Qt.Key_Home: root.go(0, true); break;
            case Qt.Key_End: root.go(root.cards.length - 1, true); break;
            case Qt.Key_Return: case Qt.Key_Enter: case Qt.Key_Space: root.play(event.modifiers & Qt.ShiftModifier); break;
            case Qt.Key_Tab: if (!root.deck.online) root.setFilter(root.filter + 1); break;
            case Qt.Key_Backtab: if (!root.deck.online) root.setFilter(root.filter - 1); break;
            case Qt.Key_Slash: if (root.deck.online) field.forceActiveFocus(); else root.setOnline(true); break;
            case Qt.Key_D: if (!ctrl) return; root.setOnline(!root.deck.online); break;
            case Qt.Key_Escape: if (root.deck.online) root.setOnline(false); else root.dismissed(); break;
            default: return;
            }
            event.accepted = true;
        }
    }

    Item {
        id: table
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
        height: 560 * root.unit

        property real wheel: 0
        WheelHandler {
            acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
            onWheel: event => {
                table.wheel -= event.angleDelta.y !== 0 ? event.angleDelta.y : event.angleDelta.x;
                const steps = Math.trunc(table.wheel / 120);
                table.wheel -= steps * 120;
                if (steps) root.go(root.selected + steps, true);
            }
        }

        Repeater {
            model: 13
            Card {
                id: slot
                required property int index
                readonly property int place: Math.round(root.position) + slot.index - 6
                readonly property real offset: slot.place - root.position
                readonly property real far: Math.abs(slot.offset)
                // The outer cards leave the edge a little later.
                readonly property real up: Math.max(0, Math.min(1, root.rise * 1.5 - Math.min(slot.far, 5) * 0.1))

                card: root.cards[slot.place] ?? null
                unit: root.unit
                front: slot.far < 0.5
                inUse: !root.deck.online && slot.card !== null && slot.card.path === root.deck.current
                status: !slot.card || slot.card.kind !== "wallhaven" ? ""
                    : slot.card.owned ? "saved" : root.deck.saving[slot.card.path] ?? ""

                visible: slot.card !== null && slot.far < 6
                x: table.width / 2 - width / 2 + slot.offset * width * 0.56
                y: table.height - height - 34 * root.unit + Math.pow(Math.min(slot.far, 5), 1.6) * 12 * root.unit
                    - (1 - Math.min(slot.far, 1)) * 26 * root.unit + (1 - slot.up) * (height + 160 * root.unit)
                z: 100 - slot.far * 10
                rotation: Math.max(-40, Math.min(40, slot.offset * 7.5))
                scale: Math.max(0.6, 1.14 - Math.min(slot.far, 4) * 0.11)
                opacity: Math.min(1, 6 - slot.far)
                transformOrigin: Item.Bottom
                onClicked: if (slot.front) root.play(false); else root.go(slot.place, true)
            }
        }
    }

    Style.StyleRect {
        id: plate
        anchors { horizontalCenter: parent.horizontalCenter; bottom: table.top; bottomMargin: -24 * root.unit }
        width: content.width + LithicTokens.space.s4 * 2
        height: content.height + LithicTokens.space.s3 * 2
        radius: Ryoku.Theme.designRadius(14, Ryoku.Theme.cuts.mid)
        color: Ryoku.Theme.surface
        border.width: 1
        border.color: Ryoku.Theme.outlineVariant
        opacity: root.rise

        MouseArea { anchors.fill: parent }      // a near miss here keeps the hand up

        Column {
            id: content
            anchors.centerIn: parent
            spacing: LithicTokens.space.s2

            Search {
                id: field
                visible: root.deck.online
                width: 460
                anchors.horizontalCenter: parent.horizontalCenter
                placeholderText: "Search Wallhaven, or press Enter for this month's best"
                accessibleName: "Search Wallhaven"
                Keys.onReturnPressed: {
                    if (field.text.trim() !== root.deck.query) { root.go(0, false); root.deck.find(field.text); }
                    keys.forceActiveFocus();
                }
                Keys.onDownPressed: keys.forceActiveFocus()
                Keys.onEscapePressed: root.setOnline(false)
            }
            Row {
                visible: !root.deck.online
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: LithicTokens.space.s4
                Repeater {
                    model: root.filters
                    PlateButton {
                        required property string modelData
                        required property int index
                        text: modelData
                        on: index === root.filter
                        onClicked: root.setFilter(index)
                    }
                }
                PlateButton { text: "Wallhaven"; onClicked: root.setOnline(true) }
                PlateButton {
                    text: "Settings"
                    onClicked: { Quickshell.execDetached(["ryogami", "wallpaper", "settings"]); root.dismissed(); }
                }
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                color: root.deck.error ? Ryoku.Theme.error : Ryoku.Theme.onSurfaceVariant
                font { family: Ryoku.Theme.fontPrimary; pixelSize: 13 }
                text: {
                    if (root.deck.error) return root.deck.error;
                    const count = root.cards.length ? (root.selected + 1) + " of " + root.cards.length : "";
                    if (root.deck.online) {
                        if (!count) return root.deck.searching ? "Searching…" : "Nothing found. Try other words.";
                        return count + "  ·  Enter saves  ·  Shift+Enter saves and uses it  ·  / searches  ·  Esc goes back";
                    }
                    if (!count) return !root.deck.loaded ? "Shuffling…" : "No wallpapers here. Press / to find some.";
                    return count + (root.deck.missing ? "  ·  drawing " + root.deck.missing + " more" : "")
                        + "  ·  Enter uses it  ·  Tab filters  ·  / searches Wallhaven  ·  Esc closes";
                }
            }
        }
    }

    component PlateButton: Text {
        id: button
        property bool on: false
        signal clicked()
        color: button.on || area.containsMouse ? Ryoku.Theme.primary : Ryoku.Theme.onSurface
        font { family: Ryoku.Theme.fontPrimary; pixelSize: 15; bold: button.on }
        Accessible.role: Accessible.Button
        Accessible.name: button.text
        Accessible.onPressAction: button.clicked()
        MouseArea {
            id: area
            anchors { fill: parent; margins: -6 }
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: button.clicked()
        }
    }
}
