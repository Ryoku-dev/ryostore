pragma Singleton
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import Quickshell

Singleton {
    id: root
    
    property StackView stackView: null

    // A page asked for from outside, which waits for the panel to be there.
    signal asked()
    property string page: ""
    function ask(name: string): void { root.page = name; root.asked() }

    function push(component) {
        if (stackView && stackView.depth !== undefined) {
            stackView.push(component)
        } else {
            console.warn("[ActionCenterContext] stackView not ready")
        }
    }

    function back() {
        if (stackView && stackView.depth > 1) {
            stackView.pop()
        }
    }
}
