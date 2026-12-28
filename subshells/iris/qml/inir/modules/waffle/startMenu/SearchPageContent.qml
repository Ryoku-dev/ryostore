import QtQuick
import QtQuick.Layouts
import inir.modules.waffle.looks

ColumnLayout {
    id: root

    property alias context: searchResults.context
    property alias currentIndex: searchResults.currentIndex

    readonly property int resultCount: searchResults.resultCount
    spacing: Lattice.space4

    TagStrip {
        visible: root.height > Lattice.s(320)
        context: root.context
        Layout.fillWidth: true
        Layout.leftMargin: Lattice.space7
        Layout.rightMargin: Lattice.space7
    }

    SearchResults {
        id: searchResults
        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.leftMargin: Lattice.space7
        Layout.rightMargin: Lattice.space7
        Layout.bottomMargin: Lattice.space3
    }
    StartFooter {
        visible: root.height >= Lattice.s(300)
        Layout.fillWidth: true
    }
}
