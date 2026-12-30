pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Services.Notifications
import "../core"
import "../i18n"
import "../../config"
import "../../utils"

// Upstream's Caelestia.Models NotifData. Created by NotifStore; `backer` is the server's Notification.
// Left out: `x-caelestia-action-*` hints, which would run any sender's command line when its action is clicked.
QtObject {
    id: notif

    enum Urgency {
        Low,
        Normal,
        Critical
    }

    property var backer: null
    readonly property string pictures: `${Paths.cache}/imagecache/notifs`
    property string id: `${Date.now().toString(36)}-${Math.floor(Math.random() * 1e9).toString(36)}`
    property double createdAt: Date.now()
    property string summary
    property string body
    property string appIcon
    property string appName
    property string image
    property string originalImage
    property var hints: ({}) // not persisted across restarts
    property int progress: -1
    property int expireTimeout: GlobalConfig.notifs.defaultExpireTimeout
    property bool hasCustomTimeout
    property int urgency: NotifData.Normal
    property bool resident
    property bool hasActionIcons
    property var actions: []
    property string timeStr

    property bool released
    readonly property var refs: new Set()

    signal changed
    signal closed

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

    function dismiss(): void {
        if (released)
            return;
        if (backer)
            backer.dismiss();
        else
            onBackerClosed();
    }

    function onBackerClosed(): void {
        backer = null;
        closed();
        release();
    }

    function invokeDefaultAction(): void {
        (actions.find(a => a.identifier === "default") ?? actions[0])?.invoke();
    }

    function isSameImage(path: string): bool {
        return path === image || path === originalImage;
    }

    function isSameAppIcon(path: string): bool {
        return path === appIcon;
    }

    function timeStrInterval(): int {
        const mins = Math.floor((Date.now() - createdAt) / 60000);
        if (mins < 1)
            return 5000;
        if (mins >= 1440)
            return 3600000;
        if (mins >= 60)
            return 300000;
        return mins < 10 ? 30000 : 60000;
    }

    function refreshTimeStr(): void {
        const mins = Math.floor((Date.now() - createdAt) / 60000);
        const hours = Math.floor(mins / 60);
        const days = Math.floor(hours / 24);
        if (mins < 1)
            timeStr = Tr.tr("now");
        else if (days > 0)
            timeStr = Tr.trCtx("%1d", "abbreviated notification age, days").arg(days);
        else if (hours > 0)
            timeStr = Tr.trCtx("%1h", "abbreviated notification age, hours").arg(hours);
        else
            timeStr = Tr.trCtx("%1m", "abbreviated notification age, minutes").arg(mins);
    }

    // What the sender sent, or sent again (an update in place).
    function sync(): void {
        if (!backer)
            return;
        summary = backer.summary;
        body = backer.body;
        appIcon = backer.appIcon.startsWith("file://") ? backer.appIcon.slice(7) : backer.appIcon;
        appName = backer.appName;
        if (originalImage !== backer.image) {
            originalImage = backer.image;
            image = backer.image;
            if (image && !image.startsWith("image://icon/") && !image.startsWith(notif.pictures))
                imageCache.active = true;
        }
        hints = backer.hints;
        progress = hints.value !== undefined ? Math.round(hints.value) : -1;
        // Quickshell gives seconds; none or 0 keeps the default.
        if (backer.expireTimeout > 0) {
            hasCustomTimeout = true;
            expireTimeout = Math.round(backer.expireTimeout * 1000);
        }
        urgency = backer.urgency;
        resident = backer.resident;
        hasActionIcons = backer.hasActionIcons;
        actions = Array.from(backer.actions).map(action => ({
                    identifier: action.identifier,
                    text: action.text,
                    invoke: () => action.invoke()
                }));
        changed();
    }

    readonly property Connections conn: Connections {
        function onClosed(): void {
            notif.onBackerClosed();
        }

        function onSummaryChanged(): void {
            notif.sync();
        }

        function onBodyChanged(): void {
            notif.sync();
        }

        function onAppIconChanged(): void {
            notif.sync();
        }

        function onAppNameChanged(): void {
            notif.sync();
        }

        function onImageChanged(): void {
            notif.sync();
        }

        function onActionsChanged(): void {
            notif.sync();
        }

        function onHintsChanged(): void {
            notif.sync();
        }

        function onUrgencyChanged(): void {
            notif.sync();
        }

        target: notif.backer
    }

    // A provider's picture dies with the sender, so it is drawn once and saved.
    readonly property LazyLoader imageCache: LazyLoader {
        active: false

        // qmllint disable uncreatable-type
        PanelWindow {
            // qmllint enable uncreatable-type
            implicitWidth: TokenConfig.sizes.notifs.image
            implicitHeight: TokenConfig.sizes.notifs.image
            color: "transparent"
            mask: Region {}

            Image {
                function tryCache(): void {
                    if (status !== Image.Ready || width != TokenConfig.sizes.notifs.image || height != TokenConfig.sizes.notifs.image)
                        return;

                    const cacheKey = notif.appName + notif.summary + notif.id + notif.originalImage;
                    let h1 = 0xdeadbeef, h2 = 0x41c6ce57, ch;
                    for (let i = 0; i < cacheKey.length; i++) {
                        ch = cacheKey.charCodeAt(i);
                        h1 = Math.imul(h1 ^ ch, 2654435761);
                        h2 = Math.imul(h2 ^ ch, 1597334677);
                    }
                    h1 = Math.imul(h1 ^ (h1 >>> 16), 2246822507);
                    h1 ^= Math.imul(h2 ^ (h2 >>> 13), 3266489909);
                    h2 = Math.imul(h2 ^ (h2 >>> 16), 2246822507);
                    h2 ^= Math.imul(h1 ^ (h1 >>> 13), 3266489909);
                    const hash = (h2 >>> 0).toString(16).padStart(8, 0) + (h1 >>> 0).toString(16).padStart(8, 0);

                    const cache = `${notif.pictures}/${hash}.png`;
                    CUtils.saveItem(this, Qt.resolvedUrl(cache), () => {
                        notif.image = cache;
                        notif.imageCache.active = false;
                        notif.changed();
                    });
                }

                anchors.fill: parent
                source: Qt.resolvedUrl(notif.originalImage)
                fillMode: Image.PreserveAspectCrop
                cache: false
                asynchronous: true
                opacity: 0

                onStatusChanged: tryCache()
                onWidthChanged: tryCache()
                onHeightChanged: tryCache()
            }
        }
    }

    Component.onCompleted: {
        if (backer) {
            backer.tracked = true;
            sync();
        }
    }
}
