import QtQuick

// A list option (bar.statusIcons, utilities.vpn.provider...) with the plugin's list
// node API. An entry carries every field of its type; assigning one writes the list.
QtObject {
    id: list

    required property QtObject store
    required property var path
    // the entry type's options and their defaults
    required property var fields
    property var defaults: []

    readonly property var _rows: store._v(path, defaults)
    readonly property var values: _rows.map((row, index) => _entry(row, index))
    readonly property int count: values.length

    function _entry(row: var, index: int): var {
        const entry = {};
        for (const key in fields)
            Object.defineProperty(entry, key, {
                enumerable: true,
                get: () => row[key] ?? fields[key],
                set: value => _edit(rows => rows[index] = Object.assign({}, rows[index], {
                        [key]: value
                    }))
            });
        Object.defineProperty(entry, "resetOption", {
            value: key => _edit(rows => {
                rows[index] = Object.assign({}, rows[index]);
                delete rows[index][key];
            })
        });
        return entry;
    }

    function _edit(change: var): void {
        const rows = _rows.slice();
        change(rows);
        store.set(path, rows);
    }

    function at(index: int): var {
        return values[index];
    }

    function insert(props: var, index: int): var {
        const end = index === undefined || index < 0 || index > count;
        _edit(rows => rows.splice(end ? rows.length : index, 0, props));
        return at(end ? count - 1 : index);
    }

    function remove(index: int): void {
        _edit(rows => rows.splice(index, 1));
    }

    function move(from: int, to: int): void {
        _edit(rows => rows.splice(to, 0, rows.splice(from, 1)[0]));
    }

    function clear(): void {
        store.set(path, []);
    }
}
