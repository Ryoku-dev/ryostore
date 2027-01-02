import QtQuick
QtObject {
    id: lazy
    property bool active
    default property Component component
    property var item: null
    onActiveChanged: { const old = lazy.item; lazy.item = lazy.active ? lazy.component.createObject(null) : null; if (old) old.destroy(); }
}
