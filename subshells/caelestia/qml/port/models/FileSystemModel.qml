import QtQuick
import Quickshell

// The plugin's folder model: one FileSystemEntry per file, the same object for as long as
// its path stays listed, so views keep their delegates.
ScriptModel {
    id: root

    enum Filter {
        NoFilter = 0,
        Images = 1,
        Videos = 2,
        Files = 4,
        Dirs = 8
    }

    property alias path: listing.path
    property alias recursive: listing.recursive
    property alias showHidden: listing.showHidden
    property alias sortReverse: listing.sortReverse
    property alias filter: listing.filter
    property alias nameFilters: listing.nameFilters
    property bool watchChanges: true
    property list<FileSystemEntry> entries

    readonly property FolderListing listing: FolderListing {
        id: listing

        onEntriesChanged: Qt.callLater(root.sync)
    }

    readonly property Component component: Component {
        FileSystemEntry {}
    }

    function sync(): void {
        const old = new Map(Array.from(entries).map(e => [e.path, e]));
        const next = listing.entries.map(e => {
            const kept = old.get(e.path);
            old.delete(e.path);
            return kept ? Object.assign(kept, e) : component.createObject(root, e);
        });
        entries = next;
        values = next;
        for (const entry of old.values()) {
            if (entry.refs > 0)
                entry.gone = true;
            else
                entry.destroy(1000);
        }
    }

    Component.onCompleted: sync()
}
