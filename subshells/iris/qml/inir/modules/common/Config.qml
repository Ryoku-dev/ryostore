pragma Singleton
pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Io
import inir.services
import "functions/ConfigMigrations.js" as ConfigMigrations
import "../../services/ryoku"
import "../../services/ryoku/RyokuDefaults.js" as RyokuDefaults
import "../../services/ryoku/SettingsBridge.js" as Bridge

Singleton {
    id: root
    property string filePath: store.path
    property alias options: configOptionsJsonAdapter
    property bool ready: false
    property int revision: 0
    property bool isSettingsProcess: (Quickshell.env("INIR_STANDALONE_WINDOW") ?? "") === "1"
    property int readWriteDelay: 50 // milliseconds
    property bool blockWrites: false
    // Custom widget data stored outside JsonAdapter to avoid VME crash on property var
    property var customWidgetData: ({})
    property bool customWidgetDataSynced: false
    // Extra mascot desktop-widget instances (dynamic id keys), same VME-crash
    // workaround as customWidgetData above — kept as an independent parallel
    // bucket rather than folded into customWidgetData's control flow, so the
    // proven custom-widget path stays untouched.
    property var mascotInstances: ({})
    property bool mascotInstancesSynced: false

    signal configChanged

    function _bumpRevision(): void {
        root.revision = (root.revision + 1) % 2147483647;
    }

    function flushWritesAndWait(): void {
        root.flushWrites();
    }

    function flushWrites(): void {
        fileWriteTimer.stop();
        root._storeBuckets();
        store.flush();
    }

    function _applyNestedKey(nestedKey, value, quiet) {
        let keys = [];
        if (Array.isArray(nestedKey)) {
            keys = nestedKey;
        } else if (typeof nestedKey === "string") {
            keys = nestedKey.split(".");
        } else {
            console.warn("[Config] setNestedValue called with invalid nestedKey:", nestedKey);
            return;
        }

        if (keys.length === 0) {
            console.warn("[Config] setNestedValue called with empty key");
            return;
        }

        let convertedValue = value;
        if (typeof value === "string") {
            let trimmed = value.trim();
            if (trimmed === "true" || trimmed === "false" || !isNaN(Number(trimmed))) {
                try {
                    convertedValue = JSON.parse(trimmed);
                } catch (e) {
                    convertedValue = value;
                }
            }
        }

        // Route custom widget paths to standalone property (outside adapter)
        if (keys.length >= 3 && keys[0] === "background" && keys[1] === "widgets" && keys[2] === "custom") {
            const subKeys = keys.slice(3);
            if (subKeys.length === 0) {
                root.customWidgetData = (typeof convertedValue === "object" && convertedValue !== null) ? convertedValue : {};
                root._customSnapshotForInject = root._cloneObject(root.customWidgetData);
                root._pendingCustomInject = root._hasObjectKeys(root._customSnapshotForInject);
                return;
            }
            let data = {};
            try {
                data = JSON.parse(JSON.stringify(root.customWidgetData ?? {}));
            } catch (e) {
                data = {};
            }
            let obj = data;
            for (let i = 0; i < subKeys.length - 1; ++i) {
                if (!obj[subKeys[i]] || typeof obj[subKeys[i]] !== "object")
                    obj[subKeys[i]] = {};
                obj = obj[subKeys[i]];
            }
            obj[subKeys[subKeys.length - 1]] = convertedValue;
            root.customWidgetData = data;
            root._customSnapshotForInject = root._cloneObject(data);
            root._pendingCustomInject = root._hasObjectKeys(root._customSnapshotForInject);
            return;
        }

        // Route extra mascot widget instances the same way as custom widgets
        if (keys.length >= 3 && keys[0] === "background" && keys[1] === "widgets" && keys[2] === "mascotInstances") {
            const subKeys = keys.slice(3);
            if (subKeys.length === 0) {
                root.mascotInstances = (typeof convertedValue === "object" && convertedValue !== null) ? convertedValue : {};
                root._mascotSnapshotForInject = root._cloneObject(root.mascotInstances);
                root._pendingMascotInject = root._hasObjectKeys(root._mascotSnapshotForInject);
                return;
            }
            let data = {};
            try {
                data = JSON.parse(JSON.stringify(root.mascotInstances ?? {}));
            } catch (e) {
                data = {};
            }
            let obj = data;
            for (let i = 0; i < subKeys.length - 1; ++i) {
                if (!obj[subKeys[i]] || typeof obj[subKeys[i]] !== "object")
                    obj[subKeys[i]] = {};
                obj = obj[subKeys[i]];
            }
            obj[subKeys[subKeys.length - 1]] = convertedValue;
            root.mascotInstances = data;
            root._mascotSnapshotForInject = root._cloneObject(data);
            root._pendingMascotInject = root._hasObjectKeys(root._mascotSnapshotForInject);
            return;
        }

        let obj = root.options;

        // Traverse to parent object. A schema object holds only what it declares: a key it lacks has no place, and
        // assigning it threw, which also cut a batch (setNestedValues) short at that key. It is named and skipped.
        for (let i = 0; i < keys.length - 1; ++i) {
            if (!obj[keys[i]] || typeof obj[keys[i]] !== "object") {
                if (root._isQtObject(obj) && !(keys[i] in obj))
                    return root._undeclared(keys, i, quiet);
                obj[keys[i]] = {};
            }
            obj = obj[keys[i]];
        }

        const lastKey = keys[keys.length - 1];
        if (root._isQtObject(obj) && !(lastKey in obj))
            return root._undeclared(keys, keys.length - 1, quiet);
        const isPlainObject = convertedValue !== null && typeof convertedValue === "object" && !Array.isArray(convertedValue);
        if (isPlainObject && root._isQtObject(obj[lastKey])) {
            root._assignObjectInto(obj[lastKey], convertedValue);
        } else {
            obj[lastKey] = convertedValue;
        }
        return true;
    }
    // A write to a key the schema does not declare: said once with the whole path (the caller writes it in the wrong
    // place: a widget's own keys go through DesktopWidgetLayout), never thrown. A preview of one passes quietly: the
    // drag's control shows the value and its write on release goes where that key lives.
    property var _undeclaredSaid: ({})
    function _undeclared(keys, at, quiet): bool {
        const path = keys.join(".");
        if (!quiet && !root._undeclaredSaid[path]) {
            root._undeclaredSaid[path] = true;
            console.warn("[Config] " + path + ": the schema declares no " + keys.slice(0, at + 1).join(".") + ", the write is dropped");
        }
        return false;
    }

    function _isQtObject(v) {
        // QObjects always expose objectName; plain JS objects/arrays don't
        return v !== null && typeof v === "object" && v.objectName !== undefined;
    }

    // The engine rejects wholesale QJSValue → JsonObject* assignment, so
    // object payloads aimed at schema-backed sections land key by key.
    function _assignObjectInto(target, value) {
        const ks = Object.keys(value);
        for (let i = 0; i < ks.length; ++i) {
            const k = ks[i];
            const v = value[k];
            if (v !== null && typeof v === "object" && !Array.isArray(v) && root._isQtObject(target[k])) {
                root._assignObjectInto(target[k], v);
            } else {
                target[k] = v;
            }
        }
    }

    // Rows bound to an option re-send it as they load (a switch's onCheckedChanged); writing those back pinned
    // defaults into the file and made every row re-read. A value the option already has is not a write, unless a
    // drag previewed it first.
    property var _previewedKeys: ({})
    function _alreadyHolds(nestedKey, value): bool {
        if (value !== null && typeof value === "object") return false;
        const path = Array.isArray(nestedKey) ? nestedKey.join(".") : String(nestedKey ?? "");
        if (!path || root._previewedKeys[path]) return false;
        const now = root.getNestedValue(nestedKey, undefined);
        return now !== undefined && (typeof now !== "object" || now === null) && now === value;
    }

    // A list handed over from QML (a typed config list, a list a signal carried) is a sequence, not an Array: the
    // mirror kept it as one and the file got it as {"0": ..., "1": ...}, which the schema's list then refused at the
    // next load. Every value is stored as plain JSON data.
    function _plain(value: var): var {
        if (value === null || typeof value !== "object" || root._isQtObject(value)) return value;
        if (Array.isArray(value)) return value.map(item => root._plain(item));
        if (typeof value.length === "number" && Object.getPrototypeOf(value) !== Object.prototype)
            return Array.from(value, item => root._plain(item));
        const out = {};
        for (const key of Object.keys(value)) out[key] = root._plain(value[key]);
        return out;
    }

    function setNestedValue(nestedKey, value) {
        value = root._plain(value);
        if (root._alreadyHolds(nestedKey, value)) return;
        delete root._previewedKeys[Array.isArray(nestedKey) ? nestedKey.join(".") : String(nestedKey ?? "")];
        if (_applyNestedKey(nestedKey, value) === false) return;
        _applyToMirror(nestedKey, value);
        fileWriteTimer.restart();
        root._bumpRevision();
        root.configChanged();
    }

    // A value shown while a control is being dragged: its consumers follow it, but nothing is written and the
    // revision stays (every Settings row re-reads on a revision). The drag ends with setNestedValue.
    function previewNestedValue(nestedKey, value) {
        root._previewedKeys[Array.isArray(nestedKey) ? nestedKey.join(".") : String(nestedKey ?? "")] = true;
        _applyNestedKey(nestedKey, root._plain(value), true);
    }

    // Batch multiple key-value pairs, emitting configChanged only once.
    // Usage: Config.setNestedValues({ "a.b.c": 1, "x.y": "hello" })
    function setNestedValues(updates) {
        if (!updates || typeof updates !== "object")
            return;
        updates = root._plain(updates);
        const paths = Object.keys(updates).filter(path => !root._alreadyHolds(path, updates[path]));
        for (let i = 0; i < paths.length; ++i) {
            delete root._previewedKeys[paths[i]];
            if (_applyNestedKey(paths[i], updates[paths[i]]) === false) continue;
            _applyToMirror(paths[i], updates[paths[i]]);
        }
        if (paths.length > 0) {
            fileWriteTimer.restart();
            root._bumpRevision();
            root.configChanged();
        }
    }

    // Extra mascot desktop-widget instances live outside the typed schema
    // (see mascotInstances above) — dedicated add/remove helpers so callers
    // never hand-roll delete-vs-set-undefined semantics on that bucket.
    function addMascotInstance(initial): string {
        const id = Date.now().toString(36) + Math.floor(Math.random() * 1000).toString(36);
        const data = root._cloneObject(root.mascotInstances);
        data[id] = Object.assign({ enable: true }, initial ?? {});
        root.mascotInstances = data;
        root._mascotSnapshotForInject = root._cloneObject(data);
        root._pendingMascotInject = true;
        fileWriteTimer.restart();
        root._bumpRevision();
        root.configChanged();
        return id;
    }

    function _putMascotInstance(id: string, value: var): void {
        const data = root._cloneObject(root.mascotInstances ?? {});
        data[id] = value;
        root.mascotInstances = data;
        root._mascotSnapshotForInject = data;
        root._pendingMascotInject = true;
        fileWriteTimer.restart();
        root._bumpRevision();
        root.configChanged();
    }

    function removeMascotInstance(id: string): void {
        if (!id || !root.mascotInstances || !(id in root.mascotInstances)) return;
        const data = root._cloneObject(root.mascotInstances);
        const gone = data[id];
        Undo.offer(Translation.tr("Removed a mascot"), () => { if (!(id in (root.mascotInstances ?? {}))) root._putMascotInstance(id, gone) });
        delete data[id];
        root.mascotInstances = data;
        root._mascotSnapshotForInject = data;
        root._pendingMascotInject = true;
        fileWriteTimer.restart();
        root._bumpRevision();
        root.configChanged();
    }

    // ---- Ryoku's store ------------------------------------------------------------------------------------------
    // Upstream keeps the whole of config.json here. On Ryoku the file is the daemon's, so only what the person changed
    // is stored (RyokuStore), and `options` is defaults/config.json, Ryoku's defaults and those changes, in that order.

    // What reaches the store after a write to the options: one patch per option, a reset when it is back at its default.
    function _applyToMirror(nestedKey, value): void {
        const keys = Array.isArray(nestedKey) ? nestedKey : String(nestedKey).split(".");
        // custom widgets and mascot instances live outside the schema: _storeBuckets compares them when writing
        if (keys.length >= 3 && keys[0] === "background" && keys[1] === "widgets" && root._buckets.includes(keys[2])) return;
        root._storeOption(keys, value);
    }

    function _storeOption(keys, value): void {
        let node = root.options;
        for (let i = 0; i < keys.length - 1; i++) {
            node = node?.[keys[i]];
            // inside a plain map (property var) the option is the whole map
            if (!root._isQtObject(node)) {
                keys = keys.slice(0, i + 1);
                break;
            }
        }
        let now = root.options;
        for (const key of keys) now = now?.[key];
        if (root._isQtObject(now)) {
            if (value === null || typeof value !== "object") return;
            for (const key of Object.keys(value)) root._storeOption(keys.concat(key), value[key]);
            return;
        }
        const path = keys.join(".");
        const plain = root._cloneObject({ v: root._plain(now) }).v;
        if (plain === undefined) return;
        store.set(root._applied, path, plain);
        if (path in Bridge.shared) store.putShared(path, plain);
        else if (root._equal(plain, ConfigFactory.value(path))) store.drop(path);
        else store.put(path, plain);
    }

    readonly property var _buckets: ["custom", "mascotInstances"]
    function _storeBuckets(): void {
        if (!root._slotsReady) return;
        for (const name of root._buckets) {
            const now = name === "custom" ? root.customWidgetData : root.mascotInstances;
            const path = "background.widgets." + name;
            const before = store.get(root._applied, path) ?? {};
            if (root._equal(now, before)) continue;
            store.set(root._applied, path, root._cloneObject(now));
            root._storeDifference(before, now, [path]);
        }
    }

    function _storeDifference(before, after, at): void {
        for (const key of new Set(Object.keys(before).concat(Object.keys(after)))) {
            const path = at.concat(key).join(".");
            const was = before[key], is = after[key];
            if (root._equal(was, is)) continue;
            if (is === undefined) store.drop(path);
            else if (root._isMap(was) && root._isMap(is)) root._storeDifference(was, is, at.concat(key));
            else store.put(path, is);
        }
    }

    function _isMap(v): bool {
        return v !== null && typeof v === "object" && !Array.isArray(v);
    }

    function _equal(a, b): bool {
        if (a === b) return true;
        if (a === null || b === null || typeof a !== "object" || typeof b !== "object") return false;
        if (Array.isArray(a) !== Array.isArray(b)) return false;
        const keys = Object.keys(a);
        return keys.length === Object.keys(b).length && keys.every(key => root._equal(a[key], b[key]));
    }

    // Person over defaults. A plain map the schema holds as one value is the person's whole, not a mix of the two.
    function _merged(node, base, person): var {
        if (person === undefined) return base;
        if (!root._isMap(base) || !root._isMap(person) || (node !== undefined && !root._isQtObject(node))) return person;
        const out = {};
        for (const key of new Set(Object.keys(base).concat(Object.keys(person))))
            out[key] = root._merged(node?.[key], base[key], person[key]);
        return out;
    }

    property var _baseTree: null
    function _readBase(): var {
        if (root._baseTree === null) {
            let tree = {};
            try { tree = JSON.parse(defaultsFile.text() || "{}"); }
            catch (e) { console.warn("[Config] defaults/config.json unreadable:", e.message); }
            root._baseTree = RyokuDefaults.over(tree);
        }
        return root._baseTree;
    }

    // What the options hold now, as plain data: only what differs from it is assigned, so a frame that changes
    // nothing of ours reaches no reader.
    property var _applied: ({})

    function _apply(): bool {
        // a widget's write still waiting for the timer must not be read over
        root._storeBuckets();
        const next = root._cloneObject(root._merged(configOptionsJsonAdapter, root._readBase(), store.person));
        for (const path of Object.keys(store.shared)) store.set(next, path, store.shared[path]);
        let changed = root._assign(configOptionsJsonAdapter, next, root._applied, []);
        for (const name of root._buckets) {
            const data = next.background?.widgets?.[name] ?? {};
            if (root._equal(data, name === "custom" ? root.customWidgetData : root.mascotInstances)) continue;
            if (name === "custom") root.customWidgetData = root._cloneObject(data);
            else root.mascotInstances = root._cloneObject(data);
            changed = true;
        }
        root.customWidgetDataSynced = true;
        root.mascotInstancesSynced = true;
        root._applied = next;
        return changed;
    }

    function _assign(node, next, before, at): bool {
        let changed = false;
        for (const key of new Set(Object.keys(next).concat(Object.keys(before)))) {
            if (at.length === 2 && at[0] === "background" && at[1] === "widgets" && root._buckets.includes(key)) continue;
            if (!(key in node) || root._equal(next[key], before[key])) continue;
            const path = at.concat(key);
            if (root._isQtObject(node[key])) {
                changed = root._assign(node[key], next[key] ?? {}, before[key] ?? {}, path) || changed;
                continue;
            }
            // gone from the store and from the defaults: back to what the schema declares
            const value = next[key] !== undefined ? next[key] : ConfigFactory.value(path.join("."));
            if (value === undefined) continue;
            try {
                node[key] = value !== null && typeof value === "object" ? root._cloneObject(value) : value;
                changed = true;
            } catch (e) {
                console.warn(`[Config] ${path.join(".")}: the stored value does not fit the schema`);
            }
        }
        return changed;
    }

    function readHotspot(): void { store.readHotspot(); }

    // A frame as the daemon sends it, for tools that measure what one costs (tests/test_config_store.py).
    function storeFrame(text: string): void {
        store._frame(text);
    }

    function _storeChanged(): void {
        if (!root._slotsReady) {
            root._installSlots(false);
            return;
        }
        if (root._apply()) {
            root._bumpRevision();
            root.configChanged();
        }
    }

    FileView {
        id: defaultsFile
        path: Qt.resolvedUrl("../../defaults/config.json")
        blockAllReads: true
    }

    readonly property bool persistencePending: fileWriteTimer.running || store.busy

    Timer {
        id: fileWriteTimer
        interval: root.readWriteDelay
        repeat: false
        onTriggered: {
            root._storeBuckets();
            store.flush();
        }
    }

    // upstream's custom widget and mascot functions above still set these
    property var _customSnapshotForInject: ({})
    property var _mascotSnapshotForInject: ({})
    property bool _pendingCustomInject: false
    property bool _pendingMascotInject: false

    function _hasObjectKeys(obj: var): bool {
        return obj && typeof obj === "object" && Object.keys(obj).length > 0;
    }

    function _cloneObject(obj: var): var {
        try {
            return JSON.parse(JSON.stringify(obj ?? {}));
        } catch (e) {
            return {};
        }
    }

    // Upstream's readers of config.json: shell.json is what Ryoku keeps, and preset-publish wants the chosen look,
    // which shell.json holds only when changed, so that much is written to a file of its own.
    readonly property string shellConfigPath: root.filePath
    readonly property string choicePath: Directories.stateUserPath + "/look-choice.json"
    readonly property string _choice: root.ready ? JSON.stringify({ appearance: {
        theme: root.options.appearance.theme, palette: { type: root.options.appearance.palette.type } } }) : ""
    on_ChoiceChanged: if (root._choice) choiceFile.setText(root._choice)

    FileView {
        id: choiceFile
        path: root.choicePath
        preload: false
        blockWrites: true
        atomicWrites: true
        printErrors: false
    }

    RyokuStore {
        id: store
        blocked: root.blockWrites
        onChanged: root._storeChanged()
        onBlockedChanged: if (!blocked) flush()
    }

    function getNestedValue(nestedKey, fallback) {
        let keys = [];
        if (Array.isArray(nestedKey)) {
            keys = nestedKey;
        } else if (typeof nestedKey === "string") {
            keys = nestedKey.split(".");
        } else {
            return fallback;
        }

        if (keys.length === 0)
            return fallback;

        let obj = root.options;
        let startIndex = 0;
        // Custom and mascot stores replace their entire snapshot on mutation.
        // Reads of their contents already depend on that snapshot.
        let snapshot = false;
        if (keys.length >= 3 && keys[0] === "background" && keys[1] === "widgets" && keys[2] === "custom") {
            obj = root.customWidgetData;
            startIndex = 3;
            snapshot = true;
        } else if (keys.length >= 3 && keys[0] === "background" && keys[1] === "widgets" && keys[2] === "mascotInstances") {
            obj = root.mascotInstances;
            startIndex = 3;
            snapshot = true;
        }

        for (let i = startIndex; i < keys.length; ++i) {
            if (obj === undefined || obj === null)
                return fallback;
            // Typed JsonObject properties carry their own change notification.
            // Only traversal inside a mutable plain value needs the global
            // revision; keep that fallback for nested lists/maps.
            if (!snapshot && !root._isQtObject(obj))
                void root.revision;
            obj = obj[keys[i]];
        }
        if (!snapshot && obj !== null && typeof obj === "object" && !root._isQtObject(obj))
            void root.revision;
        return (obj === undefined || obj === null) ? fallback : obj;
    }

    // Plugins' parts of the config (`iris`, `waffles` slots in the adapter) are filled before the file is read: the
    // plugin's schema (plugin.json `configKey` and part `config`), or, when no installed plugin owns the key, a holder
    // that reads and writes that subtree back whole, so removing a plugin loses none of its settings.
    // The slots are the adapter's empty JsonObject properties (ConfigOptions declares them without a value), so the
    // list has one owner.
    readonly property var _pluginSlots: Object.keys(configOptionsJsonAdapter).filter(k => /^[a-z]\w*$/.test(k)
        && !root._reservedNames.includes(k) && configOptionsJsonAdapter[k] === null)
    // The active family's own subtree (`material`, `waffles`, `iris`): what a shared surface reads for that family's
    // look of it, so the base never names a family.
    readonly property var family: {
        const key = String(Plugins.manifests?.[Plugins.active]?.configKey ?? "");
        return key.length > 0 && root._slotsReady ? configOptionsJsonAdapter[key] : null;
    }
    readonly property var _reservedNames: ["objectName", "property", "signal", "readonly", "alias", "function", "default",
        "required", "import", "as", "on", "enum", "component", "pragma", "var", "let", "const", "if", "else", "for", "while",
        "do", "return", "new", "delete", "typeof", "instanceof", "in", "of", "this", "null", "true", "false", "switch",
        "case", "break", "continue", "class", "extends", "super", "void", "with", "yield", "try", "catch", "finally",
        "throw", "debugger", "export", "static"]
    property bool _slotsReady: false

    Connections {
        target: Plugins
        function onReadyChanged(): void { root._installSlots(false) }
    }
    Component.onCompleted: root._installSlots(false)
    // Plugins should answer within a frame or two; if it never does, the config still loads (every slot a holder).
    Timer {
        interval: 3000
        running: !root._slotsReady
        onTriggered: {
            console.warn("[Config] plugins not read after 3 s; plugin settings load without their schemas");
            root._installSlots(true);
        }
    }

    function _installSlots(force: bool): void {
        if (root._slotsReady || !store.loaded || !(Plugins.ready || force)) return;
        let disk = root._migrateDisk();
        for (const key of root._pluginSlots) {
            const owner = Object.keys(Plugins.manifests).find(id => Plugins.manifests[id].configKey === key);
            let slot = null;
            if (owner) {
                const component = Qt.createComponent(Plugins.part(owner, "config"), Component.PreferSynchronous);
                slot = component.status === Component.Ready ? component.createObject(configOptionsJsonAdapter) : null;
                if (!slot) console.warn(`[Config] ${owner}'s config schema failed to load: ${component.errorString()}`);
            }
            if (!slot)
                slot = root._holderFor(disk?.[key]);
            configOptionsJsonAdapter[key] = slot;
        }
        const stored = root._cloneObject(store.person);
        const lists = root._cloneObject(store.person);
        if (ConfigMigrations.listsBack(lists, path => root._schemaHoldsList(path))) {
            root._storeDifference(stored, lists, []);
            console.log("[Config] lists stored as maps read back as lists");
        }
        root._slotsReady = true;
        root._apply();
        root._bumpRevision();
        root.ready = true;
        store.flush();
    }

    function _schemaHoldsList(path: string): bool {
        let node = configOptionsJsonAdapter;
        for (const key of path.split(".")) {
            if (node === null || typeof node !== "object" || !(key in node)) return false;
            node = node[key];
        }
        return node !== null && typeof node === "object" && !root._isQtObject(node) && typeof node.length === "number";
    }

    // Keys that changed owner move in the store before anything reads it (ConfigMigrations.js). Upstream migrates a
    // whole file; a subtree holds only changes, so it is migrated as that file would read and the difference stored.
    // An older Shima stored the whole tree (only it wrote iris.appearance.frontend): that one is upstream's case.
    function _migrateDisk(): var {
        const base = root._readBase();
        if (Object.keys(store.person).length > 0) {
            const legacy = store.person.iris?.appearance?.frontend !== undefined;
            const disk = root._cloneObject(legacy ? store.person : root._merged(undefined, base, store.person));
            const before = root._cloneObject(disk);
            const moved = ConfigMigrations.migrate(disk);
            if (root._depart(disk) || moved) {
                root._storeDifference(before, disk, []);
                console.log("[Config] moved keys to their owners (ConfigMigrations.js)");
            }
        }
        return root._merged(undefined, base, store.person);
    }

    // Data that leaves config.json (ConfigMigrations.departures) goes to its own file first, and out of config.json
    // only once that file reads back with it; a file that already holds a key keeps its value.
    function _depart(disk: var): bool {
        const leaving = ConfigMigrations.departing(disk);
        let changed = false;
        for (const item of leaving.filter(item => !item.file)) {
            ConfigMigrations.drop(disk, item.path);
            changed = true;
        }
        for (const file of [...new Set(leaving.filter(item => item.file).map(item => item.file))]) {
            const items = leaving.filter(item => item.file === file);
            departureFile.path = `${Directories.stateUserPath}/${file}`;
            departureFile.reload();
            let held = {};
            try { held = JSON.parse(departureFile.text() || "{}"); } catch (e) { continue; }
            for (const item of items)
                if (!(item.key in held)) held[item.key] = item.value;
            departureFile.setText(JSON.stringify(held));
            departureFile.reload();
            let written = null;
            try { written = JSON.parse(departureFile.text() || "null"); } catch (e) {}
            if (!written || items.some(item => !(item.key in written))) {
                console.warn(`[Config] could not write ${departureFile.path}; its data stays in config.json`);
                continue;
            }
            for (const item of items) ConfigMigrations.drop(disk, item.path);
            changed = true;
        }
        return changed;
    }

    FileView {
        id: departureFile
        preload: false
        blockAllReads: true
        blockWrites: true
        printErrors: false
    }

    function _holderFor(subtree): QtObject {
        const keys = subtree && typeof subtree === "object" && !Array.isArray(subtree)
            ? Object.keys(subtree).filter(k => /^[a-z_][A-Za-z0-9_]*$/.test(k) && !root._reservedNames.includes(k)) : [];
        return Qt.createQmlObject(`import Quickshell.Io\nJsonObject {\n${keys.map(k => `    property var ${k}`).join("\n")}\n}`,
            configOptionsJsonAdapter, "configHolder");
    }

    ConfigOptions {
        id: configOptionsJsonAdapter
    }
}
