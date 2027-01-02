pragma Singleton
import QtQuick
QtObject {
    property var asked: []
    function requestWidgetCustomize(mon, widget) { asked = asked.concat([[mon, widget]]); }
}
