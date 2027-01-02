pragma Singleton
import QtQuick
QtObject {
    property var screens: [{ name: "TEST-1", width: 1920, height: 1080 }]
    function env(name) { return name === "HOME" ? "/home/test" : ""; }
}
