import QtQuick
import Quickshell.Widgets
import Ryoku.Ui.Singletons
import "../kit"

// Who made what. Names, links and the rights lines stay in full.
Column {
    id: root
    signal leave()
    component Credit: Item {
        id: c
        property string role
        property string who
        property string what
        property string url
        width: parent?.width ?? 0
        implicitHeight: words.height + Look.px(26)
        Rectangle { anchors.fill: parent; radius: Look.px(24); color: press.hot && c.url ? Look.blend(Look.shell, Look.paper, 0.05) : Look.shell; border.width: press.activeFocus ? Look.px(4) : 0; border.color: Look.volt }
        Column {
            id: words
            anchors { left: parent.left; leftMargin: Look.px(24); right: out.left; rightMargin: Look.px(12); verticalCenter: parent.verticalCenter }
            Say { width: parent.width; size: 12; color: Look.steel; text: c.role }
            Say { width: parent.width; size: 17; font.weight: Font.Bold; text: c.who; wrapMode: Text.WordWrap }
            Say { width: parent.width; visible: text !== ""; size: 13; font.weight: Font.Medium; color: Look.steel; text: c.what; wrapMode: Text.WordWrap }
        }
        Icon { id: out; visible: c.url !== ""; name: "open_in_new"; size: 20; color: press.hot ? Look.volt : Look.steel; anchors { right: parent.right; rightMargin: Look.px(22); verticalCenter: parent.verticalCenter } }
        Press { id: press; anchors.fill: parent; enabled: c.url !== ""; activeFocusOnTab: enabled; Accessible.role: Accessible.Link; Accessible.name: c.who; onActed: Qt.openUrlExternally(c.url) }
    }
    Item {
        width: parent.width; height: Look.px(150)
        Slab { width: Look.px(330); height: Look.px(112); lean: 0.28; radius: Look.px(10); color: Look.voltA; x: Look.px(14); y: Look.px(8)
            Say { anchors.centerIn: parent; voice: "stamp"; size: 92; text: "ERIDU"; color: Look.onVolt }
        }
        Column {
            anchors { left: parent.left; leftMargin: Look.px(384); right: parent.right; verticalCenter: parent.verticalCenter; verticalCenterOffset: -Look.px(10) }
            Say { width: parent.width; size: 19; font.weight: Font.Bold; text: I18n.tr("A free fan work") }
            Say { width: parent.width; size: 14; font.weight: Font.Medium; color: Look.steel; wrapMode: Text.WordWrap; text: I18n.tr("Made out of love for Zenless Zone Zero. Not made, checked or endorsed by HoYoverse, and never for sale.") }
        }
    }
    Group {
        title: I18n.tr("The game")
        Credit { role: I18n.tr("Zenless Zone Zero, its world, characters and designs"); who: "miHoYo / HoYoverse"; url: "https://zenless.hoyoverse.com"
            what: "© All rights reserved by miHoYo. Other properties and any right, title, and interest thereof and therein (intellectual property rights included) not derived from Zenless Zone Zero belong to their respective owners." }
        Credit { role: I18n.tr("The rules this follows"); who: "HoYoverse Fan Creations Guide"; url: "https://www.hoyolab.com/article/30075725" }
    }
    Group {
        title: I18n.tr("The agents")
        Credit { role: I18n.tr("3D models of all %1 agents").arg(Agents.roster.length); who: [...new Set(Agents.roster.map(a => a.by))].join(", ") + " (Bilibili)"; url: "https://search.bilibili.com/upuser?keyword=%E8%A7%82%E6%B5%B7%E5%AD%90"
            what: I18n.tr("Released for MikuMikuDance on the game's official event pages. Eridu does not contain them: your computer fetches the ones you pick and prepares them for the stage. Their makers forbid passing them on, taking parts from them, selling them and using them in adult works.") }
        Credit { role: I18n.tr("Jane's and Ju Fufu's poses and turns"); who: "miHoYo / unit_one, Elehayym"; url: "https://youtu.be/eEf-MVUxko0"
            what: I18n.tr("They follow her menu animation in the game, traced from the videos by unit_one and Elehayym (youtu.be/ipmfI06v3QE) with SAM 3D Body by Meta. Hair and tie were played out in Blender with mmd_tools.") }
        Credit { role: I18n.tr("Anby's, Rina's, Burnice's, Harumasa's, Miyabi's and Astra's poses and turns"); who: "miHoYo / Elehayym, Unsorted Gaming Archive"; url: "https://youtu.be/BVV2u8mdUME"
            what: I18n.tr("They follow their menu animations in the game, traced from the videos by Elehayym (youtu.be/ipmfI06v3QE) and Unsorted Gaming Archive with SAM 3D Body by Meta. Hair and clothes were played out in Unity.") }
        Credit { role: I18n.tr("Stage, light, cloth and the other movements"); who: "neur0map"; what: I18n.tr("Drawn and animated for Eridu. The portraits are pictures of the models above.") }
        Grid {
            width: parent.width; columns: width > Look.px(640) ? 10 : 6; spacing: Look.px(6)
            Repeater {
                model: Agents.roster
                ClippingRectangle {
                    id: chip
                    required property var modelData
                    width: (parent.width - (parent.columns - 1) * Look.px(6)) / parent.columns; height: width; radius: Look.px(12); color: Qt.darker(modelData.accent, 1.3)
                    Image { anchors.fill: parent; source: Qt.resolvedUrl("../select/faces/" + chip.modelData.id + ".webp"); fillMode: Image.PreserveAspectCrop; sourceSize.width: 160; asynchronous: true; mipmap: true }
                }
            }
        }
    }
    Group {
        title: I18n.tr("The desktop")
        Credit { role: I18n.tr("Code and drawings"); who: "neur0map"; what: I18n.tr("GPL-3.0-only. All shapes, icons, textures and the wallpaper are drawn new; nothing is taken from the game's files."); url: "https://github.com/neur0map" }
        Credit { role: I18n.tr("With thanks"); who: "iNiR, snowarch"; what: I18n.tr("Its ZZZ style brought the look to a Linux desktop first."); url: "https://github.com/snowarch/iNiR" }
        Credit { role: I18n.tr("Letters, all SIL Open Font License"); who: "Poppins, Barlow Condensed, Anton, Share Tech Mono"; what: "Indian Type Foundry, Jeremy Tribby, Vernon Adams, Carrois Type Design"; url: "https://fonts.google.com" }
        Credit { role: I18n.tr("Icons"); who: "Material Symbols, Google"; what: "Apache License 2.0"; url: "https://fonts.google.com/icons" }
    }
}
