import QtQml

QtObject {
    id: root

    property int capacity: 0
    property var values: []
    readonly property int count: values.length
    readonly property real maximum: values.reduce((a, b) => Math.max(a, b), 0)

    function push(value: real): void {
        if (capacity > 0)
            values = values.concat([value]).slice(-capacity);
    }

    function clear(): void {
        if (values.length)
            values = [];
    }

    function at(index: int): real {
        return values[index] ?? 0;
    }

    onCapacityChanged: clear()
}
