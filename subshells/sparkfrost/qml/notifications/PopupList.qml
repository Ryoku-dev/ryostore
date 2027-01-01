pragma ComponentBehavior: Bound

import QtQuick
import "../common"
import "../services"

// The cards on screen, newest first. The service's list changes as a whole;
// here each card is kept while its neighbours come and go, and stays until it
// has played its leaving.
Item {
    id: root

    readonly property alias count: rows.count
    // Where the cards are, for the window's clickable part.
    readonly property alias column: column
    property var held: ({})
    property int serial: 0

    implicitHeight: column.implicitHeight

    function sync() {
        const now = Array.from(Notifs.popups);
        for (let i = 0; i < rows.count; i++) {
            const serial = rows.get(i).serial;
            if (rows.get(i).leaving || now.includes(root.held[serial]))
                continue;
            // No longer its keeper: should the same one come again while this
            // card leaves, it gets a card of its own.
            delete root.held[serial];
            rows.setProperty(i, "leaving", true);
        }
        const shown = Object.values(root.held);
        for (const n of now.reverse()) {
            if (shown.includes(n))
                continue;
            root.serial++;
            root.held[root.serial] = n;
            rows.insert(0, {
                serial: root.serial,
                leaving: false
            });
        }
    }
    // Those that have left go together, after their signals have returned.
    // Qt.callLater keeps only the last of several calls to one function, so
    // each writes itself down first: of cards that left in the same moment
    // all but one used to stay, unseen, and take the clicks.
    property var finished: []
    function sweep() {
        const done = root.finished;
        root.finished = [];
        for (let i = rows.count - 1; i >= 0; i--) {
            if (done.includes(rows.get(i).serial))
                rows.remove(i);
        }
    }
    Connections {
        target: Notifs
        function onPopupsChanged() {
            root.sync();
        }
    }
    Component.onCompleted: root.sync()

    ListModel {
        id: rows
    }
    Column {
        id: column
        width: root.width
        spacing: 10
        move: Transition {
            NumberAnimation {
                property: "y"
                duration: Theme.t300
                easing.type: Easing.OutCubic
            }
        }

        Repeater {
            model: rows

            delegate: PopupCard {
                id: card
                required property var model
                serial: card.model.serial
                leaving: card.model.leaving
                width: column.width
                notification: root.held[card.serial] ?? null
                onGone: {
                    root.finished.push(card.serial);
                    Qt.callLater(root.sweep);
                }
            }
        }
    }
}
