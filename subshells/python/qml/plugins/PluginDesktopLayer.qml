import QtQuick
import Quickshell
import Quickshell.Wayland
import "../"
import "../widgets"
import "../reusables/canvas/CanvasGeometry.js" as CanvasGeometry

// Ryoku: one bottom-layer window per placed plugin widget. A widget whose plugin is
// off or gone has no face and no window; a face that fails to load leaves the others
// alone. Hovering shows the move grip and the remove button.
Variants {
    model: PluginDesktop.ids

    PanelWindow {
        id: win

        required property string modelData
        readonly property var entry: PluginDesktop.entry(modelData)
        readonly property string type: entry ? entry.type : ""
        readonly property url face: type ? WidgetRegistry.faceFile(type, entry.variant) : ""
        readonly property real posX: entry ? entry.x : 0
        readonly property real posY: entry ? entry.y : 0
        property bool moving: false

        screen: Quickshell.screens.find(s => entry && s.name === entry.monitor) || Quickshell.screens[0]
        visible: String(face) !== ""
        // The window covers the screen and never moves: the compositor measures a held pointer
        // from where the window stood at the press. Only the widget takes clicks.
        anchors {
            top: true
            left: true
            right: true
            bottom: true
        }
        mask: Region {
            item: body
        }
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Bottom
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand
        WlrLayershell.namespace: "python-plugin-widget"

        Item {
            id: body
            property real dragX: 0
            property real dragY: 0
            x: win.moving ? dragX : win.posX
            y: win.moving ? dragY : win.posY
            width: win.entry ? win.entry.w : 0
            height: win.entry ? win.entry.h : 0

            Loader {
                id: faceLoader
                anchors.fill: parent
                readonly property url url: win.face

                function apply() {
                    WidgetRegistry.applyFace(faceLoader, win.type, url);
                }

                onUrlChanged: apply()
                Component.onCompleted: apply()
                onLoaded: {
                    if (item.widgetId !== undefined)
                        item.widgetId = win.modelData;
                    CanvasGeometry.applyCustomProps(item, WidgetRegistry.variantProps(win.type, win.entry.variant, ({})));
                }
            }

            HoverHandler {
                id: hover
            }

            Row {
                anchors.top: parent.top
                anchors.right: parent.right
                anchors.margins: 4
                spacing: 4
                visible: hover.hovered || grip.pressed

                Rectangle {
                    width: 24
                    height: 24
                    radius: ThemeBackend.borderRadius
                    color: ThemeBackend.surface1
                    Text {
                        anchors.centerIn: parent
                        text: "󰆾"
                        color: ThemeBackend.text
                        font.family: ThemeBackend.iconFont
                        font.pixelSize: 14
                    }
                    MouseArea {
                        id: grip
                        property point hold
                        anchors.fill: parent
                        cursorShape: Qt.SizeAllCursor
                        onPressed: mouse => {
                            hold = grip.mapToItem(body, mouse.x, mouse.y);
                            body.dragX = win.posX;
                            body.dragY = win.posY;
                            win.moving = true;
                        }
                        onPositionChanged: mouse => {
                            const at = grip.mapToItem(null, mouse.x, mouse.y);
                            body.dragX = Math.max(0, Math.min(win.screen.width - body.width, at.x - hold.x));
                            body.dragY = Math.max(0, Math.min(win.screen.height - body.height, at.y - hold.y));
                        }
                        onReleased: {
                            PluginDesktop.move(win.modelData, body.dragX, body.dragY);
                            win.moving = false;
                        }
                    }
                }

                Rectangle {
                    width: 24
                    height: 24
                    radius: ThemeBackend.borderRadius
                    color: ThemeBackend.surface1
                    Text {
                        anchors.centerIn: parent
                        text: "󰅖"
                        color: ThemeBackend.red
                        font.family: ThemeBackend.iconFont
                        font.pixelSize: 14
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: PluginDesktop.remove(win.modelData)
                    }
                }
            }
        }
    }
}
