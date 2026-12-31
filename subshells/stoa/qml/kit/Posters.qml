pragma Singleton
import QtQuick
import Ryoku.Ui.Singletons

// The series. Every quotation is word for word from a translation in the public domain, every figure a museum's own photograph.
QtObject {
    id: root
    // x, y, tall: where the figure stands, in shares of the poster's width and height. eye: where the eyes are on the figure.
    readonly property var all: [
        { id: "stoicism", word: "STOICISM", kanji: "克己", art: "noble", eyes: "eyes-noble", mode: 1, smear: 0.42, plan: "top", tall: 0.60, x: 0.55, y: 0.205, eye: 0.49,
          quote: I18n.tr("Look within. Within is the fountain of good, and it will ever bubble up, if thou wilt ever dig."), by: "Marcus Aurelius", at: "Thoughts VII, 59",
          what: "Portrait head of a noble or official. Marble, AD 175–200. Cleveland Museum of Art" },
        { id: "freedom", word: "FREEDOM", kanji: "自由", art: "medusa", eyes: "eyes-gallus", mode: 2, smear: 0, tear: 0.16, plan: "top", band: true, tall: 0.50, x: 0.5, y: 0.255, eye: 0.53,
          quote: I18n.tr("The things within our power are by nature free, unrestricted, unhindered."), by: "Epictetus", at: "Enchiridion I",
          what: "Head of Medusa. Art Institute of Chicago" },
        { id: "discipline", word: "DISCIPLINE", kanji: "規律", art: "antinous", eyes: "eyes-antinous", mode: 0, smear: 0, plan: "top", halo: true, block: true, tall: 0.60, x: 0.53, y: 0.225, eye: 0.54,
          quote: I18n.tr("In the morning when thou risest unwillingly, let this thought be present: I am rising to the work of a human being."), by: "Marcus Aurelius", at: "Thoughts V, 1",
          what: "Portrait head of Antinous. Art Institute of Chicago" },
        { id: "silence", word: "SILENCE", kanji: "沈黙", art: "silence", eyes: "eyes-hood", mode: 0, smear: 0, plan: "side", tunnel: true, tall: 0.42, x: 0.62, y: 0.20, eye: 0.44,
          quote: I18n.tr("Be mostly silent, or speak merely what is needful, and in few words."), by: "Epictetus", at: "Enchiridion XXXIII",
          what: "Silence. Art Institute of Chicago" },
        { id: "fearless", word: "FEARLESS", kanji: "不屈", art: "gallus", eyes: "eyes-stern", mode: 1, smear: 0, red: true, plan: "top", tall: 0.66, x: 0.5, y: 0.19, eye: 0.345,
          quote: I18n.tr("Fire tries gold, misfortune tries brave men."), by: "Seneca", at: "Of Providence V",
          what: "Portrait head of C. Cornelius Gallus (?). Marble, about 30 BC. Cleveland Museum of Art" },
        { id: "echoes", word: "ECHOES", kanji: "残響", art: "venus", eyes: "eyes-faustina", mode: 0, smear: 0, plan: "top", ring: true, tall: 0.64, x: 0.5, y: 0.205, eye: 0.42,
          quote: I18n.tr("Such as are thy habitual thoughts, such also will be the character of thy mind; for the soul is dyed by the thoughts."), by: "Marcus Aurelius", at: "Thoughts V, 16",
          what: "Head of a woman. Marble, 300–200 BC. Cleveland Museum of Art" },
        { id: "memento", word: "MEMENTO", kanji: "死", art: "hood", eyes: "eyes-hood", mode: 3, smear: 0, plan: "foot", tall: 0.66, x: 0.5, y: 0.05, eye: 0.42,
          quote: I18n.tr("Do not act as if thou wert going to live ten thousand years. Death hangs over thee."), by: "Marcus Aurelius", at: "Thoughts IV, 17",
          what: "Bust from the Adams Memorial. Augustus Saint-Gaudens. Art Institute of Chicago" },
        { id: "revolt", word: "REVOLT", kanji: "反抗", art: "youth", eyes: "eyes-mignon", mode: 0, smear: 0, plan: "top", bar: true, tall: 0.60, x: 0.5, y: 0.235, eye: 0.325,
          quote: I18n.tr("The best way of avenging thyself is not to become like the wrong-doer."), by: "Marcus Aurelius", at: "Thoughts VI, 6",
          what: "Bust of a youth (Saint John the Baptist?). Art Institute of Chicago" },
        { id: "virtue", word: "VIRTUE", kanji: "徳", art: "abdiel", eyes: "eyes-hadrian", mode: 2, smear: 0, plan: "side", tall: 0.62, x: 0.60, y: 0.17, eye: 0.36,
          quote: I18n.tr("No longer talk at all about the kind of man that a good man ought to be, but be such."), by: "Marcus Aurelius", at: "Thoughts X, 16",
          what: "Abdiel. Art Institute of Chicago" }
    ]
    // a workspace's poster: its number picks it, or one poster hangs on all of them
    function of(space) {
        const one = root.all.find(p => p.id === Prefs.series);
        if (one) return one;
        const n = Math.max(1, Number(space?.index ?? 1) || 1);
        return root.all[(n - 1) % root.all.length];
    }
}
