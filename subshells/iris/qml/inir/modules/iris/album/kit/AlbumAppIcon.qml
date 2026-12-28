import QtQuick
import Quickshell
import inir.modules.common.widgets
import inir.modules.iris.style
import inir.modules.iris.components

// An app's icon the way Album shows one: whatever shape it was drawn in, on one soft plate, so a page of them reads as a set.
// An app with no icon wears its initial.
Rectangle {
    id: root

    property string icon: ""
    property string name: ""
    property real size: Math.round(60 * IrisStyle.density)
    // How much of the plate the picture takes.
    property real share: 0.78
    width: root.size
    height: root.size
    radius: Math.round(root.size * 0.27)
    gradient: Gradient {
        GradientStop { position: 0; color: IrisTone.light ? "#ffffff" : IrisTone.hover } // iris-literal: an app icon's plate, white as paper by day
        GradientStop { position: 1; color: IrisTone.light ? "#f1f0f2" : IrisTone.key } // iris-literal: its foot
    }
    readonly property string themed: art.resolvedSource.replace(/^image:\/\/icon\//, "").replace(/\?.*$/, "")
    readonly property bool found: art.isFileUrl || root.themed.length > 0 && Quickshell.iconPath(root.themed, true).length > 0
    SmartAppIcon {
        id: art
        anchors.centerIn: parent
        visible: root.found
        icon: root.icon
        fallback: ""
        iconSize: 2 * Math.round(root.size * root.share / 2)
    }
    IrisText {
        anchors.centerIn: parent
        visible: !root.found
        text: root.name.charAt(0).toUpperCase()
        color: IrisTone.ink
        font.family: IrisStyle.fontTitle
        font.pixelSize: Math.round(root.size * 0.46)
        font.weight: IrisStyle.weight(Font.Bold)
    }
}
