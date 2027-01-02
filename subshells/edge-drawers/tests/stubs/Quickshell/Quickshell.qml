pragma Singleton
import QtQuick
import Quickshell.Io
QtObject {
    property var screens: [{ name: "TEST-1", width: 1920, height: 1080 }]
    function execDetached(command) { Fake.commands.push(command); }
    function env(name) { return name === "HOME" ? "/home/test" : ""; }
}
