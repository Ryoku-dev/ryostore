import QtQuick
import QtQuick.Layouts
import "../"
import "../reusables"
import shell.barkit as BarKit

// Ryoku: a plugin's "dock.item" (upstream DockItemButton's part branch), drawn like
// the app buttons of PythonDock: its picture or glyph, badge, running mark, hover.
Item {
    id: root

    required property var host
    required property var dock
    required property var part
    property string partIcon: ""
    property int itemIndex: 0

    readonly property int btnSize: host.s(host.dockElementSize)
    readonly property int cornerRadius: Math.round(btnSize * 0.28)
    readonly property real hoverScale: {
        if (dock.hoveredItemIndex < 0) return 1.0;
        let diff = Math.abs(itemIndex - dock.hoveredItemIndex);
        let extra = Math.max(0.0, host.dockHoverScaleMultiplier - 1.0);
        if (diff === 0) return 1.0 + extra;
        if (host.dockCascadeScale && diff === 1) return 1.0 + extra * 0.45;
        if (host.dockCascadeScale && diff === 2) return 1.0 + extra * 0.15;
        return 1.0;
    }

    implicitWidth: btnSize
    implicitHeight: btnSize
    Layout.preferredWidth: btnSize
    Layout.preferredHeight: btnSize
    Layout.alignment: Qt.AlignCenter
    z: Math.round(shape.scale * 100)

    BarKit.StyleRect {
        id: shape
        anchors.fill: parent
        radius: root.cornerRadius
        color: root.host.dockIconsOnly ? "transparent" : Qt.alpha(mouse.pressed ? Qt.darker(ThemeBackend.dockLauncherSurface0, 1.12) : (mouse.containsMouse ? Qt.lighter(ThemeBackend.dockLauncherSurface0, 1.12) : ThemeBackend.dockLauncherSurface0), ThemeBackend.elementOpacity)
        scale: root.hoverScale * (mouse.pressed ? 1.04 : 1.0)
        Behavior on scale { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }

        Image {
            id: picture
            anchors.fill: parent
            anchors.margins: root.host.s(Math.round(root.host.dockElementSize * 0.14))
            source: root.part.image
            sourceSize: Qt.size(Math.ceil(width * 2), Math.ceil(height * 2))
            fillMode: Image.PreserveAspectFit
            asynchronous: true
            visible: status === Image.Ready
        }

        Text {
            anchors.centerIn: parent
            visible: !picture.visible && picture.status !== Image.Loading
            text: root.part.icon || root.partIcon
            textFormat: Text.PlainText
            font.family: ThemeBackend.iconFont
            font.pixelSize: root.host.s(Math.round(root.host.dockElementSize * 0.5))
            color: root.part.color
        }
    }

    Rectangle {
        visible: root.part.badge !== ""
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.rightMargin: -root.host.s(2)
        anchors.topMargin: -root.host.s(2)
        width: Math.min(parent.width, Math.max(height, badge.implicitWidth + root.host.s(8)))
        height: root.host.s(16)
        radius: height / 2
        color: ThemeBackend.mauve
        z: 2

        Text {
            id: badge
            anchors.centerIn: parent
            width: Math.min(implicitWidth, parent.width - root.host.s(4))
            text: root.part.badge
            textFormat: Text.PlainText
            elide: Text.ElideRight
            font.family: ThemeBackend.fontFamily
            font.pixelSize: root.host.s(10)
            font.weight: Font.Bold
            color: ThemeBackend.crust
        }
    }

    Rectangle {
        visible: root.part.running && root.host.showRunningIndicators
        readonly property bool upright: root.host.isVertical
        width: root.host.s(upright ? 3.5 : 6)
        height: root.host.s(upright ? 6 : 3.5)
        radius: root.host.s(2)
        color: ThemeBackend.dockLauncherAccent
        x: !upright ? (parent.width - width) / 2 : root.host.dockPosition === "left" ? root.host.s(2) : parent.width - width - root.host.s(2)
        y: upright ? (parent.height - height) / 2 : root.host.dockPosition === "top" ? root.host.s(2) : parent.height - height - root.host.s(2)
        z: 2
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
        cursorShape: Qt.PointingHandCursor
        onEntered: {
            root.dock.cancelHoverReset();
            root.dock.hoveredItemIndex = root.itemIndex;
        }
        onExited: if (root.dock.hoveredItemIndex === root.itemIndex) root.dock.checkHoverReset();
        onClicked: event => {
            if (DockAppMenuController.isVisible) DockAppMenuController.hide();
            if (event.button === Qt.LeftButton) {
                Sounds.playSfx("reusables/iconbutton/click.wav");
                root.part.clicked();
            } else if (event.button === Qt.RightButton) {
                root.part.rightClicked();
            } else {
                root.part.middleClicked();
            }
        }
    }
}
