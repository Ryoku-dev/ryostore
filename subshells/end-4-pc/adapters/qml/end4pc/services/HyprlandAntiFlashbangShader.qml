pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell

// A screen shader is compositor config, which Ryoku owns. The toggle reads as
// off and its actions do nothing.
Singleton {
    id: root

    readonly property string shaderPath: ""
    readonly property string weakShaderPath: ""
    property bool enabled: false
    property bool weak: false

    function enable() {
    }

    function enableWeak() {
    }

    function disable() {
    }

    function toggle() {
    }

    function cycle() {
    }
}
