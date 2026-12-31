import QtQuick
import Quickshell.Widgets
import inir.services
import inir.modules.common.widgets
import inir.modules.waffle.looks

Item {
    id: root

    required property var toplevel
    property bool live: false
    readonly property int windowId: root.toplevel?.niriWindowId || (NiriService.findNiriWindow(root.toplevel)?.niriWindow?.id ?? -1)
    readonly property string appId: root.toplevel?.appId ?? ""
    property string still: ""
    signal brought()

    function bring(): void {
        if (CompositorService.isNiri && root.windowId > 0) NiriService.focusWindow(root.windowId)
        else root.toplevel?.activate()
        root.brought()
    }
    function shut(): void {
        if (CompositorService.isNiri && root.windowId > 0) NiriService.closeWindow(root.windowId)
        else root.toplevel?.close()
    }
    function fetch(): void {
        if (root.windowId <= 0) return
        const url = WindowPreviewService.getPreviewUrl(root.windowId)
        if (url) root.still = url
    }

    implicitWidth: Lattice.s(200) + Lattice.space2 * 2
    implicitHeight: head.height + Lattice.s(110) + Lattice.space2 * 3
    Accessible.role: Accessible.Button
    Accessible.name: root.toplevel?.title ?? ""
    Accessible.onPressAction: root.bring()
    Component.onCompleted: Qt.callLater(root.fetch)

    Connections {
        target: WindowPreviewService
        function onPreviewUpdated(updatedId: int): void {
            if (updatedId === root.windowId) root.fetch()
        }
        function onCaptureComplete(): void {
            root.fetch()
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: Lattice.radiusCard
        color: pointer.held ? Lattice.subtlePressed : pointer.hovered ? Lattice.subtleHover : "transparent"
        Behavior on color { ColorAnimation { duration: Lattice.quick } }
    }

    LPointer {
        id: pointer
        anchors.fill: parent
        onClicked: root.bring()
    }

    Item {
        id: head
        x: Lattice.space2
        y: Lattice.space2
        width: parent.width - Lattice.space2 * 2
        height: Lattice.controlHeight

        LAppIcon {
            id: badge
            x: Lattice.space2
            anchors.verticalCenter: parent.verticalCenter
            appId: root.appId
            size: Lattice.iconSize
            monochrome: false
        }
        LText {
            anchors.left: badge.right
            anchors.leftMargin: Lattice.space3
            anchors.right: shut.visible ? shut.left : parent.right
            anchors.rightMargin: Lattice.space2
            anchors.verticalCenter: parent.verticalCenter
            text: root.toplevel?.title ?? ""
            kind: "caption"
            elide: Text.ElideRight
        }
        LButton {
            id: shut
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            visible: pointer.hovered || shut.hovered
            kind: "subtle"
            icon: "dismiss"
            tip: Translation.tr("Close window")
            onClicked: root.shut()
        }
    }

    ClippingRectangle {
        x: Lattice.space2
        y: head.y + head.height + Lattice.space2
        width: Lattice.s(200)
        height: Lattice.s(110)
        radius: Lattice.radiusSmall
        color: "transparent"

        LAppIcon {
            anchors.centerIn: parent
            visible: picture.status !== Image.Ready && !stream.streaming
            appId: root.appId
            size: Lattice.s(48)
            monochrome: false
            opacity: 0.5
        }
        Image {
            id: picture
            anchors.fill: parent
            visible: status === Image.Ready && !stream.streaming
            source: root.still
            asynchronous: true
            fillMode: Image.PreserveAspectFit
            mipmap: true
        }
        LiveWindowCapture {
            id: stream
            anchors.fill: parent
            windowId: root.windowId
            active: root.live
            Binding {
                target: "jayToplevel" in stream ? stream : null
                property: "jayToplevel"
                value: root.toplevel
                when: CompositorService.isJay
            }
            fillMode: Image.PreserveAspectFit
        }
    }
}
