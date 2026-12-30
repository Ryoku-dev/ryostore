pragma ComponentBehavior: Bound

import QtQuick
import "../../config"

// Upstream's NotifPopups: what one screen shows as popups, each with its own countdown.
QtObject {
    id: root

    property NotifStore store
    property bool fullscreen
    readonly property var groups: index.list

    readonly property var timers: new Map() // NotifData -> Timer
    readonly property NotifGroupIndex index: NotifGroupIndex {}

    function offer(notif: NotifData): void {
        if (fullscreen && GlobalConfig.notifs.fullscreen === NotifsFullscreen.Off)
            return;

        const timer = countdown.createObject(root, {
            notif
        });
        timers.set(notif, timer);
        index.add(notif);

        if (!GlobalConfig.notifs.expire)
            return;
        timer.interval = fullscreen && !notif.hasCustomTimeout ? GlobalConfig.notifs.fullscreenExpireTimeout : notif.expireTimeout;
        timer.started = Date.now();
        timer.start();
    }

    function hold(notif: NotifData): void {
        const timer = timers.get(notif);
        if (!timer?.running)
            return;
        timer.stop();
        timer.interval = Math.max(1, timer.interval - (Date.now() - timer.started));
        timer.held = true;
    }

    function release(notif: NotifData): void {
        const timer = timers.get(notif);
        if (!timer?.held)
            return;
        timer.held = false;
        timer.started = Date.now();
        timer.start();
    }

    function dismiss(notif: NotifData): void {
        store?.closePopup(notif);
    }

    function close(notif: NotifData): void {
        const timer = timers.get(notif);
        if (!timer)
            return;
        timers.delete(notif);
        timer.destroy();
        index.remove(notif);
    }

    function regroup(notif: NotifData): void {
        if (!index.groupOf(notif))
            return;
        index.remove(notif);
        index.add(notif);
    }

    readonly property Component countdown: Component {
        Timer {
            property NotifData notif
            property double started
            property bool held

            onTriggered: root.close(notif)
        }
    }

    onStoreChanged: {
        if (store && !store.popups.includes(root))
            store.popups = [...store.popups, root];
    }

    Component.onDestruction: {
        if (store)
            store.popups = store.popups.filter(p => p !== root);
    }
}
