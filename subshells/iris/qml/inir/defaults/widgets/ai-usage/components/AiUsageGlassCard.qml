pragma ComponentBehavior: Bound

import QtQuick
import inir.modules.iris.style

Rectangle {
    required property var page
    id: card
    radius: page.radius
    color: IrisStyle.fillQuiet
    antialiasing: true
}
