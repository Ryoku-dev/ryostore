import QtQuick

// One component's hold on a shared upstream panel (see PanelHost): held while
// `active` and ii is booted, released when inactive or destroyed.
//
// ii's singletons create each other in chains near QML's limit of ten nested
// creations, and one that fails stays broken ("Property 'tr' of object
// Translation is not a function"). So nothing of upstream's is touched from
// inside a component's creation: the claim asks PanelHost.boot() for an
// event-loop turn of its own and acquires once it is done. An entry's own
// bindings on ii's singletons start with `PanelHost.booted &&` for the same reason.
QtObject {
    id: claim

    required property string name
    // Relative to the item's qml/ folder.
    required property string path
    property bool active: true
    property bool held: false
    // Set once the panel exists; a panel that only draws when opened is created a
    // moment after the bar (see PanelHost.shownAtOnce).
    readonly property var instance: claim.held ? (PanelHost.instances[claim.name] ?? null) : null

    readonly property bool wanted: claim.active && PanelHost.booted

    function sync() {
        if (claim.wanted && !claim.held) {
            claim.held = true;
            PanelHost.acquire(claim.name, claim.path);
        } else if (!claim.wanted && claim.held) {
            claim.held = false;
            PanelHost.release(claim.name);
        }
    }

    onWantedChanged: claim.sync()
    Component.onCompleted: {
        if (!PanelHost.booted)
            Qt.callLater(() => PanelHost.boot());
        claim.sync();
    }
    Component.onDestruction: {
        if (claim.held)
            PanelHost.release(claim.name);
    }
}
