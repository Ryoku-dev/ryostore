pragma Singleton

import Quickshell

// Which monitor's bar holds a pinned panel, so only one takes the keyboard.
Singleton {
    property string screen: ""
}
