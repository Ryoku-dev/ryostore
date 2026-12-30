import QtQuick
import Quickshell

// Upstream's FilterModel: the entries of a model whose `propertyName` holds the filter, ignoring case.
ScriptModel {
    id: root

    property var sourceModel
    property string filter
    property string propertyName

    values: {
        const all = Array.from(sourceModel?.values ?? []);
        const wanted = filter.toLowerCase();
        return wanted ? all.filter(entry => String(entry[propertyName]).toLowerCase().includes(wanted)) : all;
    }

    function indexOf(entry: var): int {
        return Array.from(values).indexOf(entry);
    }

    function entryAt(index: int): var {
        return values[index] ?? null;
    }
}
