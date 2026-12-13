import QtQuick
import Quickshell

pragma Singleton

// Ryoku adapter for Ambxst's BackendService. Upstream spoke line-delimited
// JSON-RPC to the ambxst Go daemon over $XDG_RUNTIME_DIR/ambxst.sock, with a
// reconnect timer that never stopped. Ryoku ships no such daemon: each method
// is answered from a Ryoku service through OxtaRpc's method table, and each
// subscription topic is fed by that service's changes. The call(), notify()
// and subscription API is unchanged, so every client stays as upstream wrote it.
//
// A method missing from the table fails loudly: the callback receives an
// error and the shell log names the method. An upstream update that adds a
// new daemon call therefore shows up instead of silently doing nothing.
Singleton {
    id: root

    // Nothing to connect to; kept for clients that read them.
    readonly property bool connected: true
    readonly property bool socketAvailable: true

    property var subscriptions: ({})
    property int nextSubId: 1

    function call(method, params, callback) {
        const handler = OxtaRpc.methods[method];
        if (typeof handler !== "function") {
            const error = "0xta: Ambxst RPC '" + method + "' has no Ryoku source";
            console.error(error);
            if (callback)
                Qt.callLater(() => callback(null, error));
            return;
        }
        // Upstream replies arrived asynchronously; keep that ordering.
        Qt.callLater(() => {
            try {
                handler(params || {}, (result, error) => {
                    if (error)
                        console.warn(error);
                    if (callback)
                        callback(result === undefined ? null : result, error || "");
                });
            } catch (e) {
                const error = "0xta: Ambxst RPC '" + method + "' failed: " + e;
                console.error(error);
                if (callback)
                    callback(null, error);
            }
        });
    }

    function notify(method, params) {
        root.call(method, params, undefined);
    }

    // Adds a subscription. Returns an integer handle.
    function addSubscription(services, callback) {
        const key = root.nextSubId++;
        const list = Array.isArray(services) ? services.map(s => String(s)) : [];
        for (let i = 0; i < list.length; i++) {
            if (OxtaRpc.topics.indexOf(list[i]) < 0)
                console.error("0xta: Ambxst topic '" + list[i] + "' has no Ryoku source");
        }
        const next = Object.assign({}, root.subscriptions);
        next[key] = { services: list, callback: callback, active: true };
        root.subscriptions = next;
        root.syncWatched();
        // The daemon sent each topic's current state on subscribe.
        Qt.callLater(() => root.prime(key));
        return key;
    }

    function prime(key) {
        const sub = root.subscriptions[key];
        if (!sub || !sub.active || typeof sub.callback !== "function")
            return;
        for (let i = 0; i < sub.services.length; i++) {
            const events = OxtaRpc.snapshot(sub.services[i]);
            for (let j = 0; j < events.length; j++)
                sub.callback(events[j][0], events[j][1]);
        }
    }

    function setSubscriptionActive(key, active) {
        const sub = root.subscriptions[key];
        if (!sub || sub.active === active)
            return;
        sub.active = active;
        root.syncWatched();
        if (active)
            Qt.callLater(() => root.prime(key));
    }

    function removeSubscription(key) {
        if (!root.subscriptions[key])
            return;
        const next = Object.assign({}, root.subscriptions);
        delete next[key];
        root.subscriptions = next;
        root.syncWatched();
    }

    // Tell OxtaRpc which topics have an active listener, so on-demand Ryoku
    // feeds (system monitor, clipboard reader) run only while watched.
    function syncWatched() {
        const on = {};
        for (const key in root.subscriptions) {
            const sub = root.subscriptions[key];
            if (sub.active)
                for (let i = 0; i < sub.services.length; i++)
                    on[sub.services[i]] = true;
        }
        for (let i = 0; i < OxtaRpc.topics.length; i++) {
            const topic = OxtaRpc.topics[i];
            const wanted = on[topic] === true;
            if ((OxtaRpc.watched[topic] === true) !== wanted)
                OxtaRpc.setWatched(topic, wanted);
        }
    }

    // OxtaRpc's feeds deliver here: `event` is the daemon's service name for
    // the event (for example "network.state"), `topic` the subscribed service.
    function publish(topic, event, data) {
        for (const key in root.subscriptions) {
            const sub = root.subscriptions[key];
            if (sub.active && sub.services.indexOf(topic) >= 0 && typeof sub.callback === "function")
                sub.callback(event, data);
        }
    }
}
