import QtQuick
import "../../../modules/ii/bar"

// The tablet family's status bar: ii's bar, always horizontal and pinned to the top
// (upstream TabletFamily's `Bar { forceTop: true }`).
Bar {
    forceTop: true
}
