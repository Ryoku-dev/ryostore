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
            if (!now.includes(root.held[rows.get(i).serial]))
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
    function drop(serial) {
        delete root.held[serial];
        for (let i = 0; i < rows.count; i++) {
            if (rows.get(i).serial === serial) {
                rows.remove(i);
                return;
            }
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
                // After the signal has returned: it removes the card itself.
                onGone: Qt.callLater(root.drop, card.serial)
            }
        }
    }
}
