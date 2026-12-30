pragma Singleton

import QtQuick

// The few words of the sign-in screen, and its dates.
QtObject {
    id: root

    readonly property string lang: Look.lang
    readonly property var locale: Qt.locale(root.lang === "ja" ? "ja_JP" : root.lang === "en" ? "en_US" : "ro_RO")
    readonly property var strings: Look.words

    function t(key) {
        return root.strings[key] ?? "";
    }
    function cap(s) {
        return s.length > 0 ? s[0].toUpperCase() + s.slice(1) : s;
    }
    function time(date, seconds) {
        return date ? date.toLocaleTimeString(root.locale, Settings.o.clock24 ? "HH:mm" : "h:mm AP") : "";
    }
    function longDate(date) {
        return date.toLocaleDateString(root.locale, root.lang === "ja" ? "yyyy年M月d日" : root.lang === "en" ? "MMMM d, yyyy" : "d MMMM yyyy");
    }
}
