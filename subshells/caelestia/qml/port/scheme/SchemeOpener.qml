import QtQuick

// Upstream's SchemeOpener: the palette of one row of the scheme list.
QtObject {
    property string name
    property string flavour
    property int mode

    readonly property var palette: Colours.preview(name, flavour)
}
