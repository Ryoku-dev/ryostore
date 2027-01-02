import QtQuick.Controls

// The scroll bar of a list or a page. One that is not needed is off: it would still take
// the clicks on what is under it, such as the cross at the end of a row.
ScrollBar { policy: size < 1 ? ScrollBar.AsNeeded : ScrollBar.AlwaysOff }
