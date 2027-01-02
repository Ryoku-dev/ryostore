import QtQuick
QtObject { property QtObject menu: null; readonly property var children: ({ values: menu && menu.entries ? menu.entries : [] }) }
