import QtQuick
import Quickshell.Io

// Favourites first, then by use. Counts are kept in JSON beside upstream's SQLite path.
QtObject {
    id: root

    required property string path
    required property var entries
    required property list<string> favouriteApps
    property list<AppEntry> apps
    property var frequencies: ({})

    readonly property FileView store: FileView {
        path: root.path.replace(/\.sqlite$/, ".json")
        blockLoading: true
        printErrors: false
        onLoaded: {
            try {
                root.frequencies = JSON.parse(text());
            } catch (e) {
                console.warn("caelestia: app use counts are unreadable:", e);
            }
            root.sync();
        }
    }

    readonly property Component component: Component {
        AppEntry {}
    }

    function incrementFrequency(id: string): void {
        frequencies[id] = (frequencies[id] ?? 0) + 1;
        store.setText(JSON.stringify(frequencies));
        sync();
    }

    // A name, or a regular expression written ^like this$.
    function isFavourite(id: string): bool {
        return favouriteApps.some(f => {
            if (!(f.startsWith("^") && f.endsWith("$")))
                return f === id;
            try {
                return new RegExp(f).test(id);
            } catch (e) {
                return false;
            }
        });
    }

    function sync(): void {
        const old = new Map(Array.from(apps).map(a => [a.id, a]));
        const next = (entries ?? []).filter(Boolean).map(entry => {
            const app = old.get(entry.id) ?? component.createObject(root, {
                entry
            });
            old.delete(entry.id);
            app.entry = entry;
            app.frequency = frequencies[entry.id] ?? 0;
            return app;
        });
        const favourites = new Set(next.filter(a => isFavourite(a.id)));
        next.sort((a, b) => favourites.has(b) - favourites.has(a) || b.frequency - a.frequency || a.name.localeCompare(b.name));
        apps = next;
        for (const gone of old.values())
            gone.destroy(1000);
    }

    onEntriesChanged: Qt.callLater(sync)
    onFavouriteAppsChanged: Qt.callLater(sync)
    Component.onCompleted: sync()
}
