pragma ComponentBehavior: Bound
import QtQuick
import Quickshell.Io
import Ryoku.Ui.Singletons
import "../kit"

// Everyone whose work hangs here, by name.
Column {
    id: root
    property var works: []
    spacing: Look.px(10)
    FileView { path: Qt.resolvedUrl("../../data/credits.json").toString().replace(/^file:\/\//, ""); onLoaded: { try { root.works = JSON.parse(text()) } catch (e) {} } }
    component Credit: Item {
        id: c
        property string role
        property string who
        property string what
        property string url
        property bool big: false
        width: parent?.width ?? 0; implicitHeight: words.height + Look.px(20)
        Column {
            id: words
            anchors.verticalCenter: parent.verticalCenter; width: parent.width - Look.px(50)
            Say { width: parent.width; size: 12.5; color: Look.ash; text: c.role }
            Say { width: parent.width; size: c.big ? 30 : 17; weight: 700; text: c.who; wrapMode: Text.WordWrap }
            Say { width: parent.width; visible: text !== ""; size: 12.5; color: Look.ash; text: c.what; wrapMode: Text.WordWrap }
        }
        Scrawl { visible: c.url !== ""; kind: "arrow"; anchors { right: parent.right; rightMargin: Look.px(8); verticalCenter: parent.verticalCenter } width: Look.px(26); height: Look.px(14); hot: press.hot; ink: press.hot ? Look.paper : Look.dim }
        Rectangle { width: parent.width; height: 1; anchors.bottom: parent.bottom; color: press.hot && c.url ? Look.paper : Look.line }
        Press { id: press; anchors.fill: parent; enabled: c.url !== ""; activeFocusOnTab: enabled; Accessible.role: Accessible.Link; Accessible.name: c.who; onActed: Qt.openUrlExternally(c.url) }
    }
    Item {
        width: parent.width; height: Look.px(170)
        Worn { id: big; height: Look.px(150); width: Math.min(height * aspect * 1.15, parent.width * 0.45); text: "STOA" }
        Say { anchors { left: big.right; leftMargin: Look.px(30); right: parent.right; bottom: big.bottom } voice: "serif"; size: 26; wrapMode: Text.WordWrap; text: I18n.tr("Named after the painted porch in Athens where the Stoics taught, among the pictures.") }
    }
    Credit { role: I18n.tr("Created by"); who: "neur0map"; big: true; what: I18n.tr("Design, code and layout. AGPL-3.0-only with credit terms: a copy or a changed version names Stoa and its creator."); url: "https://github.com/neur0map" }
    Item { width: 1; height: Look.px(8) }
    Say { voice: "narrow"; size: 26; text: I18n.tr("The works") }
    Say { width: parent.width; size: 13.5; color: Look.ash; wrapMode: Text.WordWrap; text: I18n.tr("Photographs of real sculptures and drawings, given to everyone (CC0 and public domain) by the museums named beside them. They were cut out and printed in black and white for Stoa. Press one to see it at its museum.") }
    Grid {
        id: wall
        width: parent.width; columns: 2; columnSpacing: Look.px(22); rowSpacing: Look.px(4)
        Repeater {
            model: root.works
            Item {
                id: w
                required property var modelData
                required property int index
                width: (wall.width - wall.columnSpacing) / 2; height: Look.px(106)
                activeFocusOnTab: true
                Accessible.role: Accessible.Link; Accessible.name: modelData.title + ", " + modelData.by
                Keys.onReturnPressed: Qt.openUrlExternally(modelData.url)
                Item { id: box; width: Look.px(92); height: width; anchors.verticalCenter: parent.verticalCenter; clip: true; Rectangle { anchors.fill: parent; color: Look.panel }
                    Etching { anchors.fill: parent; visible: w.modelData.art !== "horse"; source: visible ? Look.art(w.modelData.art) : ""; how: "grain"; cy: 0.2; wide: 300; scale: wp.containsMouse ? 1.12 : 1; Behavior on scale { NumberAnimation { duration: Look.swift; easing.type: Easing.OutCubic } } }
                    Horse { visible: w.modelData.art === "horse"; anchors.centerIn: parent; width: parent.width; height: parent.height * 0.7; load: wp.containsMouse ? 0.9 : 0 } }
                Column {
                    anchors { left: box.right; leftMargin: Look.px(14); right: parent.right; verticalCenter: parent.verticalCenter }
                    Say { width: parent.width; voice: "micro"; size: 9.5; color: Look.dim; text: I18n.tr(w.modelData.use) }
                    Say { width: parent.width; size: 14.5; weight: 680; text: w.modelData.title; wrapMode: Text.WordWrap; maximumLineCount: 2 }
                    Say { width: parent.width; size: 12.5; color: Look.ash; text: w.modelData.by + ", " + w.modelData.date }
                    Say { width: parent.width; size: 12.5; color: Look.ash; text: w.modelData.at }
                }
                Rectangle { width: parent.width; height: 1; anchors.bottom: parent.bottom; color: wp.containsMouse || w.activeFocus ? Look.paper : Look.line }
                Press { id: wp; anchors.fill: parent; onActed: Qt.openUrlExternally(w.modelData.url) }
            }
        }
    }
    Item { width: 1; height: Look.px(8) }
    Say { voice: "narrow"; size: 26; text: I18n.tr("The words") }
    Credit { role: "Marcus Aurelius, Thoughts"; who: I18n.tr("Translated by George Long, 1862"); url: "https://www.gutenberg.org/ebooks/15877" }
    Credit { role: I18n.tr("The other lines"); who: [...new Set(Posters.all.map(p => p.by))].filter(b => b !== "Marcus Aurelius").join(", "); what: I18n.tr("Old enough to belong to everyone. Each poster names its author and the place in the book.") }
    Item { width: 1; height: Look.px(8) }
    Say { voice: "narrow"; size: 26; text: I18n.tr("The letters") }
    Credit { role: "League Gothic, SIL Open Font License"; who: "The League of Moveable Type"; url: "https://www.theleagueofmoveabletype.com/league-gothic" }
    Credit { role: "Archivo, SIL Open Font License"; who: "Omnibus-Type"; url: "https://www.omnibus-type.com/fonts/archivo/" }
    Credit { role: "Imbue, SIL Open Font License"; who: "Tyler Finck"; url: "https://fonts.google.com/specimen/Imbue" }
    Credit { role: "Zen Kaku Gothic New, SIL Open Font License"; who: "Yoshimichi Ohira"; what: I18n.tr("Cut down to the characters on the posters and renamed."); url: "https://fonts.google.com/specimen/Zen+Kaku+Gothic+New" }
    Credit { role: I18n.tr("Icons, Apache License 2.0"); who: "Material Symbols, Google"; url: "https://fonts.google.com/icons" }
}
