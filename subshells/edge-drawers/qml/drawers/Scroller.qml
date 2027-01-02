import QtQuick
import QtQuick.Controls

// A page that scrolls.
Flickable {
    id: flick
    clip: true
    boundsBehavior: Flickable.StopAtBounds
    ScrollBar.vertical: Bar {}
    function scroll(by) { flick.contentY = Math.max(0, Math.min(flick.contentHeight - flick.height, flick.contentY + by)); }
    function reveal(y, h) {
        if (y < flick.contentY) flick.contentY = y;
        else if (y + h > flick.contentY + flick.height) flick.contentY = y + h - flick.height;
    }
}
