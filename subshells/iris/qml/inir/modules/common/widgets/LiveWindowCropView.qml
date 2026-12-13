import QtQuick
import Quickshell.Wayland
import inir.services

// Capture the foreign toplevel through Ryoku's window model and clip the
// requested fractions of its surface. No compositor-specific capture API is used.
Item {
    id: view
    property Item host: null
    readonly property bool streaming: stream.hasContent
    readonly property rect shownRect: stream.hasContent ? Qt.rect(0, 0,
        stream.sourceSize.width * view.crop.width / view.base.width,
        stream.sourceSize.height * view.crop.height / view.base.height) : Qt.rect(0, 0, 0, 0)
    readonly property rect crop: view.host?.crop ?? Qt.rect(0, 0, 0, 0)
    readonly property size base: Qt.size(Math.max(1, view.host?.base.width ?? 0), Math.max(1, view.host?.base.height ?? 0))
    clip: true

    ScreencopyView {
        id: stream
        readonly property real xFraction: view.crop.x / view.base.width
        readonly property real yFraction: view.crop.y / view.base.height
        readonly property real widthFraction: Math.max(0.001, view.crop.width / view.base.width)
        readonly property real heightFraction: Math.max(0.001, view.crop.height / view.base.height)
        x: -view.width * xFraction / widthFraction
        y: -view.height * yFraction / heightFraction
        width: view.width / widthFraction
        height: view.height / heightFraction
        toplevelId: view.host ? NiriService.nativeWindowId(view.host.windowId) : ""
        live: view.host?.effectiveLive ?? false
        visible: stream.hasContent
    }
}
