import QtQuick
import inir.modules.common.widgets
import inir.modules.iris.style
import inir.modules.iris.components

// A key on Edit Mode's page: a glyph, a word or both, on a step of the page's own colour. `solid` is the one act of a
// place, nearly black on paper; `plain` has no plate until the hand is on it; `lit` is a switch that is on.
IrisButton {
    id: root

    property string glyph: ""
    property string words: ""
    property bool solid: false
    property bool plain: false
    property bool lit: false
    // Never narrower than this.
    property real least: 0
    property real glyphSize: Math.round(19 * root.d)
    property string tipPosition: "top"
    readonly property real d: IrisStyle.density
    readonly property bool filled: root.solid || root.lit
    readonly property color face: root.danger && root.buttonHovered ? IrisStyle.danger : root.filled ? IrisTone.solid : root.plain ? Qt.alpha(IrisTone.key, 0) : IrisTone.key
    readonly property color inkNow: root.danger ? (root.buttonHovered ? IrisStyle.inkOnDanger : IrisTone.danger) : root.filled ? IrisTone.solidInk : IrisTone.ink

    implicitHeight: Math.round(38 * root.d)
    implicitWidth: root.words.length > 0 ? Math.max(implicitHeight, root.least, row.implicitWidth + Math.round((root.glyph.length > 0 ? 34 : 36) * root.d)) : implicitHeight
    buttonRadius: IrisStyle.capsule(height)
    buttonRadiusPressed: buttonRadius
    opacity: root.enabled ? 1 : 0.38
    colBackground: root.face
    colBackgroundHover: root.danger ? root.face : root.filled ? Qt.tint(IrisTone.solid, Qt.alpha(IrisTone.solidInk, 0.14)) : IrisTone.hover
    colBackgroundToggled: root.colBackground
    colBackgroundToggledHover: root.colBackgroundHover
    colRipple: "transparent"
    foreground: root.inkNow
    Accessible.name: root.words

    Row {
        id: row
        anchors.centerIn: parent
        spacing: Math.round(8 * root.d)
        MaterialSymbol {
            visible: root.glyph.length > 0
            anchors.verticalCenter: parent.verticalCenter
            text: root.glyph
            fill: root.filled ? 1 : 0
            iconSize: root.glyphSize
            font.weight: IrisStyle.weight(root.solid ? Font.Bold : Font.Medium)
            color: root.inkNow
        }
        IrisText {
            visible: root.words.length > 0
            anchors.verticalCenter: parent.verticalCenter
            text: root.words
            color: root.inkNow
            font.pixelSize: IrisStyle.typeBody
            font.weight: IrisStyle.weight(Font.DemiBold)
        }
    }
    Loader {
        anchors.fill: parent
        active: root.words.length === 0
        sourceComponent: StyledToolTip { text: root.Accessible.name; position: root.tipPosition; extraVisibleCondition: root.buttonHovered }
    }
}
