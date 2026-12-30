import QtQuick

// Upstream's NotifGroup: one app's notifications, newest first. NotifGroupIndex keeps it.
QtObject {
    id: group

    property string appName
    property var notifs: []

    // The newest picture and icon anything in the group has, and its highest urgency.
    readonly property string image: notifs.find(n => n.image)?.image ?? ""
    readonly property string icon: notifs.find(n => n.appIcon)?.appIcon ?? ""
    readonly property int urgency: notifs.reduce((most, n) => Math.max(most, n.urgency), NotifData.Low)

    property bool released
    readonly property var refs: new Set()

    function ref(item: QtObject): void {
        if (refs.has(item))
            return;
        refs.add(item);
        item.Component.destruction.connect(() => unref(item));
    }

    function unref(item: QtObject): void {
        if (refs.delete(item) && released && !refs.size)
            destroy();
    }

    function release(): void {
        released = true;
        if (!refs.size)
            destroy();
    }

    function isSameImage(path: string): bool {
        return notifs.find(n => n.image)?.isSameImage(path) ?? false;
    }

    function isSameAppIcon(path: string): bool {
        return notifs.find(n => n.appIcon)?.isSameAppIcon(path) ?? false;
    }
}
