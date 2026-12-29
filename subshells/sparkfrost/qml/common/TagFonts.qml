pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell

// The faces a tag can wear: nine that come with the shell (assets/fonts, all
// under the OFL), and whatever is installed. A tag keeps "" for the shell's
// own, "@cinzel" for one of ours, or the name of an installed one. Ours are
// read from the disk only once something asks for them.
Singleton {
    id: root

    // `fit` evens out how large they look at the same size.
    readonly property var ours: [
        {
            id: "@kaushan",
            name: "Kaushan Script",
            fit: 1.06
        },
        {
            id: "@caveat",
            name: "Caveat Brush",
            fit: 1.16
        },
        {
            id: "@cinzel",
            name: "Cinzel",
            fit: 1.0
        },
        {
            id: "@vibes",
            name: "Great Vibes",
            fit: 1.36
        },
        {
            id: "@rocker",
            name: "New Rocker",
            fit: 1.08
        },
        {
            id: "@tektur",
            name: "Tektur",
            fit: 1.0
        },
        {
            id: "@bebas",
            name: "Bebas Neue",
            fit: 1.22
        },
        {
            id: "@bungee",
            name: "Bungee",
            fit: 0.92
        },
        {
            id: "@pixel",
            name: "Pixelify Sans",
            fit: 1.08
        }
    ]
    property var wanted: ({})
    function need(id) {
        if (String(id ?? "").charAt(0) !== "@" || root.wanted[id])
            return;
        const w = Object.assign({}, root.wanted);
        w[id] = true;
        root.wanted = w;
    }
    function get(id) {
        return root.ours.find(f => f.id === id);
    }
    function family(id) {
        const f = String(id ?? "");
        if (f === "")
            return Theme.sans;
        if (f.charAt(0) !== "@")
            return f;
        const at = root.ours.findIndex(o => o.id === f);
        const l = at < 0 ? null : root.loaders[at];
        return l && l.status === FontLoader.Ready ? l.font.family : Theme.sans;
    }
    function fit(id) {
        return root.get(id)?.fit ?? 1;
    }
    function label(id) {
        return root.get(id)?.name ?? String(id ?? "");
    }
    readonly property var loaders: [kaushan, caveat, cinzel, vibes, rocker, tektur, bebas, bungee, pixel]
    FontLoader {
        id: kaushan
        source: root.wanted["@kaushan"] ? Qt.resolvedUrl("../assets/fonts/KaushanScript.ttf") : ""
    }
    FontLoader {
        id: caveat
        source: root.wanted["@caveat"] ? Qt.resolvedUrl("../assets/fonts/CaveatBrush.ttf") : ""
    }
    FontLoader {
        id: cinzel
        source: root.wanted["@cinzel"] ? Qt.resolvedUrl("../assets/fonts/Cinzel.ttf") : ""
    }
    FontLoader {
        id: vibes
        source: root.wanted["@vibes"] ? Qt.resolvedUrl("../assets/fonts/GreatVibes.ttf") : ""
    }
    FontLoader {
        id: rocker
        source: root.wanted["@rocker"] ? Qt.resolvedUrl("../assets/fonts/NewRocker.ttf") : ""
    }
    FontLoader {
        id: tektur
        source: root.wanted["@tektur"] ? Qt.resolvedUrl("../assets/fonts/Tektur.ttf") : ""
    }
    FontLoader {
        id: bebas
        source: root.wanted["@bebas"] ? Qt.resolvedUrl("../assets/fonts/BebasNeue.ttf") : ""
    }
    FontLoader {
        id: bungee
        source: root.wanted["@bungee"] ? Qt.resolvedUrl("../assets/fonts/Bungee.ttf") : ""
    }
    FontLoader {
        id: pixel
        source: root.wanted["@pixel"] ? Qt.resolvedUrl("../assets/fonts/PixelifySans.ttf") : ""
    }

    // The installed ones that can write words: no symbols, no emoji, and one
    // of each where a family comes in several cuts of the same thing.
    function installed() {
        const all = Qt.fontFamilies();
        const mine = root.ours.map(f => f.name);
        return all.filter(f => !/symbol|emoji|icon|dingbat|D050000L|Znamenny|Musical|^Noto (Sans|Serif|Kufi|Naskh|Nastaliq|Rashi|Traditional|Fangsong|Music) ?.+|Nerd Font (Mono|Propo)$|^\\.|^@/i.test(f) && !mine.includes(f)).sort((a, b) => a.localeCompare(b));
    }
}
