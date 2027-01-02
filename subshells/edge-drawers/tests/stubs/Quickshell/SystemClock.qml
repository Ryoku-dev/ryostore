import QtQuick
QtObject { enum Precision { Hours, Minutes, Seconds } property int precision; property bool enabled: true; property date date: new Date(2026, 11, 23, 14, 5) }
