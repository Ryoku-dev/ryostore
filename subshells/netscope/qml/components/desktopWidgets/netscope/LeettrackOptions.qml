pragma ComponentBehavior: Bound

import QtQuick
import ".."
import Ryoku.Ui.Singletons

Column {
    id: opts

    property string widget: ""

    width: parent ? parent.width : 0
    spacing: Theme.s1

    MenuSection {
        label: "LeetTrack"
        gloss: "LeetCode"
    }
}