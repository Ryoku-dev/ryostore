import QtQuick
import QtQuick.Layouts
import "../../../services"
import ".."
import "."

// Ryoku: the maker's own font, fetched on this click and named after its designer.
ColumnLayout {
    id: root

    required property string font

    Layout.fillWidth: true

    RippleButtonWithIcon {
        enabled: !MakerFonts.busy && !MakerFonts.have[root.font]
        materialIcon: MakerFonts.have[root.font] ? "check" : "download"
        mainText: (MakerFonts.have[root.font] ? Translation.tr("Using %1") : Translation.tr("Get %1")).arg(MakerFonts.fonts[root.font].title)
        onClicked: MakerFonts.fetch(root.font)
    }
    StyledText {
        Layout.fillWidth: true
        visible: !MakerFonts.have[root.font]
        text: MakerFonts.error || Translation.tr("From the maker's repository. Its designer states no licence.")
        wrapMode: Text.WordWrap
        font.pixelSize: Appearance.font.pixelSize.smaller
        color: Appearance.colors.colOnSurfaceVariant
    }
}
