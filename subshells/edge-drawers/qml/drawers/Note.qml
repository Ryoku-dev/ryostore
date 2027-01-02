import QtQuick

// One note: its text as typed, and what its file held when last read or saved.
QtObject {
    property string uid
    property string path: ""         // "" until first saved
    property string name: ""         // what the user called it before that
    property string category: ""     // and where it is to go; its folder says so later
    property string text: ""
    property string base: ""         // the file's text
    property string sum: ""          // of the file as it was then; "" if there was none
    property bool crlf: false        // its lines end as on Windows; kept so
    property bool lost: false        // its file has gone
    property bool moving: false      // its file is being renamed
    property real touched: 0
    readonly property bool unsaved: lost || text !== base
}
