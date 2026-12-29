pragma Singleton

import QtQuick

// How a workspace's number is written (Settings → Bar → Numerals).
QtObject {
    function workspace(n) {
        // Kanji only where a font can draw them.
        const style = Settings.o.wsNumerals === "kanji" && !Theme.cjk ? "arabic" : Settings.o.wsNumerals;
        const tens = Math.floor(n / 10), ones = n % 10;
        if (style === "roman" && n > 0 && n < 100)
            return ["", "X", "XX", "XXX", "XL", "L", "LX", "LXX", "LXXX", "XC"][tens] + ["", "I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX"][ones];
        // 十一 is 11, 二十 is 20, 二十三 is 23.
        if (style === "kanji" && n > 0 && n < 100)
            return (tens > 1 ? "一二三四五六七八九"[tens - 1] : "") + (tens > 0 ? "十" : "") + (ones > 0 ? "一二三四五六七八九"[ones - 1] : "");
        return String(n);
    }
}
