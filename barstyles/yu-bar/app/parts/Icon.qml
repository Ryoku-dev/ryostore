import QtQuick

// The side menu icons, 18 x 18 line drawings.
Poly {
    property string name

    readonly property var paths: ({
        style: "M9 1 L17 9 L9 17 L1 9 Z",
        launcher: "M1.5 1.5 h6 v6 h-6 Z M10.5 1.5 h6 v6 h-6 Z M1.5 10.5 h6 v6 h-6 Z M10.5 10.5 h6 v6 h-6 Z",
        dock: "M1.5 2.5 h15 v13 h-15 Z M4.5 12 h9",
        bell: "M3 13.5 L4.5 11.5 V7.5 C4.5 4.8 6.4 3 9 3 C11.6 3 13.5 4.8 13.5 7.5 V11.5 L15 13.5 Z M7.5 15.5 Q9 17 10.5 15.5",
        bar: "M1.5 2.5 h15 v13 h-15 Z M1.5 6.5 h15"
    })

    width: 18
    height: 18
    d: paths[name] || ""
    line: 1.4
}
