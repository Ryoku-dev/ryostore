pragma ComponentBehavior: Bound
import QtQuick
import inir.services
import inir.modules.common
import inir.modules.iris.preview
import inir.modules.iris.prism.core
import inir.modules.iris.prism.model
import inir.modules.iris.prism.controls

// Login's head, as Lock opens on the lock screen: the greeter in miniature, drawn from the same settings it reads
// (LoginScene), so a style is seen before the next boot. Beside it the styles themselves, one press each; their row
// leaves the page's group (PrismModel's onStage). While the greeter is not installed the styles still show and say why
// they wait.
Rectangle {
    id: root

    readonly property var styleRow: PrismModel.find("lock.loginStyle")
    readonly property var screenRow: PrismModel.find("lock.loginScreen")
    readonly property string screen: String(root.screenRow ? PrismModel.read(root.screenRow) : "auto")
    // Cover, Frame and Lens are iRiS's own greeter; Classic and Waffle have one face each.
    readonly property bool styled: root.styleRow !== null && PrismModel.shown(root.styleRow)
    readonly property string style: String(root.styleRow ? PrismModel.read(root.styleRow) : "lens")
    readonly property bool locked: root.styleRow !== null && PrismModel.locked(root.styleRow)
    readonly property string waits: root.styleRow ? PrismModel.note(root.styleRow) : ""
    readonly property var glyphs: ({ cover: "wallpaper", frame: "frame_inspect", lens: "blur_on" })

    readonly property bool wide: root.width >= PrismTheme.dp(620)
    readonly property real pad: PrismTheme.dp(20)
    readonly property real edge: 0
    readonly property real gap: PrismTheme.dp(8)

    implicitHeight: root.wide ? Math.max(stage.height, side.implicitHeight) + 2 * root.edge
        : stage.height + side.implicitHeight + 2 * root.edge + root.pad
    radius: PrismTheme.cardRadius
    // Nothing boxed (the language): the thing itself stands on the page, aligned with the rows under it.
    color: "transparent"

    IrisGroupPreview {
        id: stage
        x: root.edge
        y: root.edge
        width: root.wide ? Math.round((root.width - 2 * root.edge - root.pad) * 0.62) : root.width - 2 * root.edge
        // The greeter's own screen shape.
        height: Math.round(stage.width * 9 / 16)
        radius: PrismTheme.dp(14)
        section: "login"
        group: "Login Screen"
        holdsStill: true
        framed: false
        captionOutside: true
        playing: root.visible
    }

    Column {
        id: side
        x: root.wide ? stage.x + stage.width + root.pad : root.edge
        y: root.wide ? root.edge : stage.y + stage.height + root.pad
        width: root.wide ? root.width - x - root.edge : root.width - 2 * root.edge
        spacing: root.gap

        PrismText {
            width: parent.width
            text: root.styled ? Translation.tr("Login style") : Translation.tr("Login screen")
            color: PrismTheme.ink3
            font.pixelSize: PrismTheme.small
            font.weight: Font.DemiBold
        }
        // What the greeter looks like now, in one line under its name.
        PrismText {
            width: parent.width
            text: stage.caption
            font.pixelSize: PrismTheme.row
            font.weight: Font.Medium
            wrapMode: Text.WordWrap
            maximumLineCount: 3
        }
        Item { width: 1; height: PrismTheme.dp(4) }
        // The styles as a short list, not as boxes: each a mark and a name, the one in use lit and ticked.
        Repeater {
            model: root.styled ? (root.styleRow?.choices ?? []) : []
            delegate: Item {
                id: choice
                required property var modelData
                readonly property bool on: root.style === String(choice.modelData.value)
                readonly property bool engaged: press.containsMouse || choice.activeFocus
                width: side.width
                height: PrismTheme.dp(42)
                enabled: !root.locked
                opacity: root.locked ? 0.5 : 1
                activeFocusOnTab: true
                Keys.onReturnPressed: choice.pick()
                Keys.onSpacePressed: choice.pick()
                function pick(): void { if (!choice.on) PrismModel.write(root.styleRow, choice.modelData.value) }
                Rectangle {
                    anchors.fill: parent
                    anchors.leftMargin: -PrismTheme.dp(10)
                    radius: PrismTheme.dp(10)
                    color: choice.engaged ? PrismTheme.fillHover : Qt.alpha(PrismTheme.fillHover, 0)
                    border.width: choice.activeFocus ? 1 : 0
                    border.color: PrismTheme.navVoice
                    Behavior on color { enabled: !Recolour.moving; ColorAnimation { duration: PrismTheme.ms(140); easing.type: Easing.OutCubic } }
                }
                PrismGlyph {
                    id: mark
                    anchors.verticalCenter: parent.verticalCenter
                    width: PrismTheme.dp(22)
                    horizontalAlignment: Text.AlignHCenter
                    text: root.glyphs[String(choice.modelData.value)] ?? "login"
                    iconSize: PrismTheme.dp(19)
                    filled: choice.on
                    color: choice.on ? PrismTheme.navVoice : PrismTheme.ink2
                }
                PrismText {
                    x: mark.width + PrismTheme.dp(12)
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width - x - tick.width - PrismTheme.dp(12)
                    text: Translation.tr(String(choice.modelData.label))
                    color: choice.on || choice.engaged ? PrismTheme.ink : PrismTheme.ink2
                    font.pixelSize: PrismTheme.row
                    font.weight: choice.on ? Font.DemiBold : Font.Normal
                    elide: Text.ElideRight
                }
                PrismGlyph {
                    id: tick
                    anchors.right: parent.right
                    anchors.rightMargin: PrismTheme.dp(6)
                    anchors.verticalCenter: parent.verticalCenter
                    visible: choice.on
                    text: "check"
                    iconSize: PrismTheme.dp(18)
                    color: PrismTheme.navVoice
                }
                MouseArea {
                    id: press
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: choice.pick()
                }
            }
        }
        PrismText {
            visible: root.waits.length > 0
            width: parent.width
            text: root.waits
            color: PrismTheme.ink2
            font.pixelSize: PrismTheme.small
            wrapMode: Text.WordWrap
            maximumLineCount: 4
        }
    }
}
