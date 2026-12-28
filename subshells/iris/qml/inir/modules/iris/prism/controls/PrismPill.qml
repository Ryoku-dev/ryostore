import QtQuick
import inir.services
import inir.modules.iris.prism.core

// Pills (`.claude/ref/language`): `solid` is the white key that acts, `art` the same white over art in every scheme,
// `quiet` a key on Prism's own page; each stands on its lip and sinks when pressed. `dark` is the smoked glass that
// says a value over art. `accent` is the quiet key in the accent's wash: the way back to iNiR's values, seen at once.
// A glyph leads when given.
Item {
    id: root
    property string text: ""
    property string glyph: ""
    property string tone: "solid" // solid | bare (words on the page, underlined when pointed) | art (white on the art in every scheme) | dark | quiet | accent
    property bool enabled_: true
    signal clicked()

    readonly property bool hovered: area.containsMouse
    readonly property color face: root.tone === "art" ? PrismTheme.paper : root.tone === "solid" ? PrismTheme.solid
        : root.tone === "accent" ? PrismTheme.accentPlate : PrismTheme.keyQuiet
    readonly property color ink: root.tone === "art" ? PrismTheme.night : root.tone === "solid" ? PrismTheme.inkSolid : root.tone === "dark" ? PrismTheme.paper
        : root.tone === "accent" ? PrismTheme.accentInk : PrismTheme.ink

    implicitHeight: PrismTheme.dp(34)
    implicitWidth: row.implicitWidth + (root.tone === "bare" ? 0 : PrismTheme.dp(root.glyph.length > 0 ? 30 : 36))
    enabled: root.enabled_
    opacity: root.enabled_ ? 1 : 0.38
    activeFocusOnTab: root.enabled && root.visible
    Accessible.role: Accessible.Button
    Accessible.name: root.text
    Keys.onSpacePressed: root.clicked()
    Keys.onReturnPressed: root.clicked()

    PrismKey {
        id: key
        visible: root.tone !== "dark" && root.tone !== "bare"
        anchors.fill: parent
        face: root.face
        hovered: root.hovered
        down: area.pressed
    }
    Rectangle {
        visible: root.tone === "dark"
        anchors.fill: parent
        radius: height / 2
        color: area.pressed ? PrismTheme.spotPress : root.hovered ? PrismTheme.spotHover : PrismTheme.spot
        Behavior on color { enabled: !Recolour.moving; ColorAnimation { duration: PrismTheme.ms(120); easing.type: Easing.OutCubic } }
    }
    Rectangle {
        visible: root.tone === "bare"
        x: row.x
        y: row.y + row.height + PrismTheme.dp(3)
        width: row.width
        height: 1
        color: root.hovered ? PrismTheme.ink : PrismTheme.ink3
    }
    Row {
        id: row
        anchors.centerIn: parent
        // On a key the words ride its cap, a lip above the foot, and sink with it.
        anchors.verticalCenterOffset: root.tone === "dark" || root.tone === "bare" ? 0 : (area.pressed ? PrismTheme.keyLip / 2 : -PrismTheme.keyLip / 2)
        spacing: PrismTheme.dp(6)
        PrismGlyph {
            visible: root.glyph.length > 0
            anchors.verticalCenter: parent.verticalCenter
            text: root.glyph
            filled: true
            iconSize: PrismTheme.dp(16)
            color: root.ink
        }
        PrismText {
            anchors.verticalCenter: parent.verticalCenter
            text: root.text
            color: root.ink
            font.pixelSize: PrismTheme.small
            font.weight: Font.DemiBold
        }
    }
    Rectangle {
        visible: root.activeFocus
        anchors.fill: parent
        anchors.margins: root.tone === "bare" ? -PrismTheme.dp(5) : 0
        radius: root.tone === "bare" ? PrismTheme.dp(8) : height / 2
        color: "transparent"
        border.width: PrismTheme.dp(2)
        border.color: PrismTheme.accent
    }
    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
