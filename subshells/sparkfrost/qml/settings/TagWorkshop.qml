pragma ComponentBehavior: Bound

import QtQuick
import "../common"
import "../services"

// The tag workshop (Settings → Identity → Tags): the tag in use, live and
// large (its words are in the row above), and five short pages under it: a
// look to start from, its colours, its shape and frame, its writing, its
// effects. What few need is folded at the end of each.
// Every change is saved at once (Tags.edit); the first change to the plain
// capsule makes it one of your tags.
Column {
    id: root

    property real baseDelay: 0
    property string tab: "look"
    // The effect whose sliders are out.
    property string fx: ""
    readonly property var lit: Tags.effects.filter(e => root.cur.fx?.[e]?.on)
    readonly property string fxNow: root.lit.includes(root.fx) ? root.fx : root.lit[0] ?? ""
    // A tag of your own was started: its words come next.
    signal wordsAsked
    readonly property var cur: Tags.current
    // The same, for the small tags: a slider being pulled changes it many
    // times a second, and they need only where it stops.
    property var calm: null
    property var mine: []
    // The lists below are as long as these and each chip looks its tag up by
    // its place: a list given anew would throw away every chip, and the click
    // being made on one of them with it.
    readonly property var beside: Tags.apart(root.mine.filter(t => t.id !== Settings.o.tagCurrent && !Tags.same(t, root.calm ?? root.cur)), Array.from(Settings.o.tagExtra ?? []))
    readonly property var ribbons: Tags.apart(root.mine, [Settings.o.ribbonTag])
    function settle() {
        root.calm = root.cur;
        root.mine = Tags.saved;
    }
    onCurChanged: later.restart()
    Component.onCompleted: root.settle()
    Timer {
        id: later
        interval: 140
        // Nothing moves between a press and its release.
        onTriggered: {
            if (stageEye.page?.pressed)
                later.restart();
            else
                root.settle();
        }
    }
    Connections {
        target: Tags
        function onSavedChanged() {
            // One more or one less is seen at once.
            if (Tags.saved.length !== root.mine.length)
                root.settle();
            else
                later.restart();
        }
    }
    // The tag in use without its effects and with something changed: what a
    // choice would look like on it.
    function hex(c) {
        const q = Qt.darker(c, 1), h = v => Math.round(v * 255).toString(16).padStart(2, "0");
        return "#" + h(q.r) + h(q.g) + h(q.b);
    }
    function sample(over) {
        return Tags.make(Object.assign({}, root.calm ?? root.cur, {
            icon: "none",
            caps: false,
            size: 100,
            fx: {}
        }, over));
    }

    // A saved tag among the others: all at one size, so that the rows below
    // stay where they are while the size is being pulled.
    function small(t) {
        return Tags.make(Object.assign({}, t, {
            size: 100
        }));
    }

    width: parent ? parent.width : 800
    spacing: 0

    // ── The stage: the tag as the Terminal shows it, twice the size.
    Item {
        id: stage
        width: root.width
        height: 172

        Rectangle {
            anchors.fill: parent
            anchors.margins: Theme.s4
            radius: Theme.rCard
            color: Theme.alpha(Theme.deepest, 0.72)
            border.width: 1
            border.color: Theme.hairline

            Txt {
                x: Theme.s4
                y: Theme.s3
                text: I18n.t("tagLive")
                font.pixelSize: 11
                font.letterSpacing: 1.2
                color: Theme.text3
            }
            Item {
                anchors.centerIn: parent
                width: stageTag.implicitWidth * 2.2
                height: stageTag.implicitHeight * 2.2

                OnPage {
                    id: stageEye
                }
                TitleTag {
                    id: stageTag
                    visible: stageEye.seen
                    room: (root.width - 120) / 2.2
                    design: root.cur
                    text: Profile.titleTag
                    scale: 2.2
                    transformOrigin: Item.TopLeft
                }
            }
        }
    }

    TagPin {
        page: stageEye.page
        after: stage
        within: root.parent
    }

    Item {
        width: root.width
        height: 52
        Seg {
            anchors.centerIn: parent
            label: I18n.t("secTags")
            options: ["look", "colour", "form", "text", "fx"].map(k => ({
                        label: I18n.t("tagTab_" + k),
                        value: k
                    }))
            current: root.tab
            onPicked: v => root.tab = v
        }
    }

    // ── A look to start from: yours first.
    Column {
        visible: root.tab === "look"
        width: root.width

        Head {
            text: I18n.t("tagMine")
        }
        Flow {
            x: Theme.s5
            width: root.width - 2 * Theme.s5
            spacing: 10

            Chip {
                design: Tags.house
                chosen: !Tags.custom && Settings.o.tagCurrent !== "plain"
                onPicked: Tags.select("")
            }
            Chip {
                design: null
                chosen: Settings.o.tagCurrent === "plain"
                label: I18n.t("tagPlain")
                onPicked: Tags.select("plain")
            }
            Repeater {
                model: root.mine.length
                Chip {
                    required property int index
                    of: root.mine[index] ?? null
                    chosen: Settings.o.tagCurrent === one
                    onPicked: Tags.select(one)
                    removable: true
                    onRemoved: Tags.remove(one)
                }
            }
        }
        Head {
            text: I18n.t("tagTemplates")
        }
        Hint {
            text: I18n.t("tagTemplatesDesc")
        }
        Shelf {
            of: Tags.themed[Theme.ryoku ? "ryoku" : "sparkfrost"]
        }
        Shelf {
            of: Tags.templates
        }
        Shelf {
            of: Theme.ryoku ? Tags.blanks.slice(0, 1) : Tags.blanks.slice(1)
            own: true
        }
        Fold {
            more: I18n.t("tagOther")
            Shelf {
                of: Tags.themed[Theme.ryoku ? "sparkfrost" : "ryoku"]
            }
            Shelf {
                of: Theme.ryoku ? Tags.blanks.slice(1) : Tags.blanks.slice(0, 1)
                own: true
            }
        }
        Fold {
            visible: Tags.saved.length > 0
            more: I18n.t("tagMany")
            Column {
                x: Theme.s5
                width: root.width - 2 * Theme.s5
                spacing: Theme.s2
                Txt {
                    text: I18n.t("tagExtra")
                    weight: Font.Medium
                }
                Txt {
                    width: parent.width
                    wrapMode: Text.WordWrap
                    text: others.count > 0 ? I18n.t("tagExtraDesc") : I18n.t("tagExtraNone")
                    font.pixelSize: Theme.fsSmall
                    color: Theme.text3
                }
                Flow {
                    width: parent.width
                    visible: others.count > 0
                    topPadding: 4
                    spacing: 10
                    Repeater {
                        id: others
                        model: root.beside.length
                        Chip {
                            required property int index
                            of: root.beside[index] ?? null
                            chosen: (Settings.o.tagExtra ?? []).includes(one)
                            onPicked: Tags.toggleExtra(one)
                        }
                    }
                }
                Txt {
                    topPadding: Theme.s2
                    text: I18n.t("ribbonLook")
                    weight: Font.Medium
                }
                Flow {
                    width: parent.width
                    spacing: 10
                    Btn {
                        ends: false
                        text: I18n.t("frameClassic")
                        primary: !Tags.ribbon
                        onClicked: Settings.o.ribbonTag = ""
                    }
                    Repeater {
                        model: root.ribbons.length
                        Chip {
                            required property int index
                            of: root.ribbons[index] ?? null
                            words: Profile.ribbon
                            chosen: Settings.o.ribbonTag === one
                            onPicked: Settings.o.ribbonTag = one
                        }
                    }
                }
            }
            Row {
                readonly property string key: ""
                x: Theme.s5
                topPadding: Theme.s3
                bottomPadding: Theme.s4
                spacing: Theme.s2
                visible: Tags.custom

                Btn {
                    ends: false
                    text: I18n.t("tagDuplicate")
                    onClicked: Tags.addFrom(root.cur, true)
                }
                Btn {
                    ends: false
                    id: del
                    property string asked: ""
                    readonly property bool armed: del.asked !== "" && del.asked === String(root.cur?.id ?? "")
                    Timer {
                        interval: 5000
                        running: del.armed
                        onTriggered: del.asked = ""
                    }
                    text: del.armed ? I18n.t("confirm") : I18n.t("tagDelete")
                    primary: del.armed
                    onClicked: {
                        if (del.armed) {
                            Tags.remove(root.cur.id);
                            del.asked = "";
                        } else {
                            del.asked = String(root.cur?.id ?? "");
                        }
                    }
                }
            }

        }
    }

    // ── Its colours.
    Column {
        visible: root.tab === "colour"
        width: root.width
        SettingRow {
            index: 2
            baseDelay: root.baseDelay
            label: I18n.t("tagColors")
            desc: I18n.t("tagColorsDesc")
            Row {
                spacing: 8
                Repeater {
                    model: ["auto"].concat(Tags.toneNames, ["custom", "wallpaper"])
                    ToneSwatch {
                        of: root.cur
                        required property string modelData
                        tone: modelData
                        chosen: root.cur.tone === modelData
                        onPicked: Tags.edit({
                                tone: modelData
                            })
                    }
                }
            }
        }
        // Three to choose by hand, once "yours" is picked.
        Column {
            visible: root.cur.tone === "custom"
            width: root.width
            SettingRow {
                index: 3
                baseDelay: root.baseDelay
                label: I18n.t("tagLeft")
                desc: I18n.t("tagLeftDesc")
                HuePick {
                    value: root.hex(Tags.colorsOf(root.cur)[0])
                    onPicked: hex => Tags.paint("deep", hex)
                }
            }
            SettingRow {
                index: 3
                baseDelay: root.baseDelay
                label: I18n.t("tagRight")
                desc: I18n.t("tagRightDesc")
                HuePick {
                    value: root.hex(Tags.colorsOf(root.cur)[1])
                    onPicked: hex => Tags.paint("light", hex)
                }
            }
            SettingRow {
                index: 3
                baseDelay: root.baseDelay
                label: I18n.t("tagThird")
                // Without a scene only these are lit by it.
                off: root.cur.scene === "none" && !["rays", "maple", "veil", "aurora", "rockets"].some(e => root.cur.fx?.[e]?.on && !root.cur.fx[e].color)
                desc: off ? I18n.t("tagThirdOff") : I18n.t("tagThirdDesc")
                HuePick {
                    value: root.hex(Tags.colorsOf(root.cur)[2])
                    onPicked: hex => Tags.paint("third", hex)
                }
            }
        }
    }

    // ── Its shape, what is inside and what goes round it.
    Column {
        visible: root.tab === "form"
        width: root.width
        Head {
            text: I18n.t("tagShape")
        }
        Flow {
            x: Theme.s5
            width: root.width - 2 * Theme.s5
            spacing: 6
            Repeater {
                model: Tags.shapes
                Chip {
                    required property string modelData
                    design: root.sample({
                        text: I18n.t("shape_" + modelData),
                        shape: modelData,
                        scene: "none"
                    })
                    chosen: root.cur.shape === modelData
                    onPicked: Tags.edit({
                            shape: modelData
                        })
                }
            }
        }
        // The scenes, each drawn in this tag's own colours.
        Column {
            x: Theme.s5
            width: root.width - 2 * Theme.s5
            topPadding: Theme.s3
            bottomPadding: Theme.s3
            spacing: Theme.s1

            Txt {
                text: I18n.t("tagScene")
                weight: Font.Medium
            }
            Txt {
                width: parent.width
                wrapMode: Text.WordWrap
                text: I18n.t("tagSceneDesc")
                font.pixelSize: Theme.fsSmall
                color: Theme.text3
            }
            Flow {
                width: parent.width
                spacing: 6
                Repeater {
                    model: Tags.scenes
                    Chip {
                        required property string modelData
                        design: root.sample({
                            text: I18n.t("scene_" + modelData),
                            scene: modelData
                        })
                        chosen: root.cur.scene === modelData
                        onPicked: Tags.edit({
                                scene: modelData
                            })
                    }
                }
            }
        }
        // The frames, on this very tag.
        Column {
            x: Theme.s5
            width: root.width - 2 * Theme.s5
            topPadding: Theme.s3
            bottomPadding: Theme.s3
            spacing: Theme.s1

            Txt {
                text: I18n.t("tagFrame")
                weight: Font.Medium
            }
            Txt {
                width: parent.width
                wrapMode: Text.WordWrap
                text: I18n.t("tagFrameDesc")
                font.pixelSize: Theme.fsSmall
                color: Theme.text3
            }
            Flow {
                width: parent.width
                spacing: 14
                topPadding: 6
                Repeater {
                    model: Tags.frames
                    Chip {
                        required property string modelData
                        design: root.sample({
                            text: I18n.t("frame_" + modelData),
                            frame: modelData,
                            frameColor: root.calm?.frame === modelData ? root.calm.frameColor : "",
                            trim: Math.max(45, root.calm?.trim ?? 60)
                        })
                        chosen: root.cur.frame === modelData
                        // Another frame starts in its own colour.
                        onPicked: if (root.cur.frame !== modelData)
                            Tags.edit({
                                frame: modelData,
                                frameColor: "",
                                trim: root.cur.trim < 10 ? 60 : root.cur.trim
                            })
                    }
                }
            }
        }
        SettingRow {
            visible: root.cur.frame !== "none"
            index: 2
            baseDelay: root.baseDelay
            label: I18n.t("tagTrim")
            desc: I18n.t("tagTrimDesc")
            AmountSlider {
                value: root.cur.trim
                onMoved: v => Tags.edit({
                        trim: v
                    })
            }
        }
        Fold {
            SettingRow {
                visible: root.cur.frame !== "none"
                index: 2
                baseDelay: root.baseDelay
                label: I18n.t("tagFrameColor")
                desc: I18n.t("tagFrameColorDesc")
                Row {
                    spacing: Theme.s3
                    Btn {
                        ends: false
                        anchors.verticalCenter: parent.verticalCenter
                        text: I18n.t("tagColorAuto2")
                        primary: root.cur.frameColor === ""
                        onClicked: Tags.edit({
                            frameColor: ""
                        })
                    }
                    HuePick {
                        anchors.verticalCenter: parent.verticalCenter
                        value: root.cur.frameColor !== "" ? root.cur.frameColor : root.hex(Tags.colorsOf(root.cur)[1])
                        onPicked: hex => Tags.edit({
                                frameColor: hex
                            })
                    }
                }
            }
            SettingRow {
                index: 6
                baseDelay: root.baseDelay
                label: I18n.t("tagOutline")
                desc: I18n.t("tagOutlineDesc")
                AmountSlider {
                    value: root.cur.outline
                    onMoved: v => Tags.edit({
                            outline: v
                        })
                }
            }
            SettingRow {
                index: 7
                baseDelay: root.baseDelay
                label: I18n.t("tagGlow")
                desc: I18n.t("tagGlowDesc")
                AmountSlider {
                    value: root.cur.glow
                    onMoved: v => Tags.edit({
                            glow: v
                        })
                }
            }
        }
    }

    // ── Its writing.
    Column {
        visible: root.tab === "text"
        width: root.width
        FontPick {
            index: 9
            baseDelay: root.baseDelay
            value: root.cur.font
            words: Tags.current.text !== "" ? Tags.current.text : Profile.titleTag
            onPicked: f => Tags.edit({
                    font: f
                })
        }
        SettingRow {
            index: 5
            baseDelay: root.baseDelay
            label: I18n.t("tagIcon")
            desc: I18n.t("tagIconDesc")
            Column {
                spacing: 8
                Seg {
                    label: I18n.t("tagIcon")
                    options: ["star", "emoji", "image", "none"].map(s => ({
                                label: I18n.t("icon_" + s),
                                value: s
                            }))
                    current: root.cur.icon
                    onPicked: v => Tags.edit({
                            icon: v
                        })
                }
                Field {
                    visible: root.cur.icon === "emoji"
                    live: true
                    width: 120
                    text: root.cur.emoji
                    placeholderText: "❄"
                    onEditingFinished: {
                        if (text !== root.cur.emoji)
                            Tags.edit({
                                emoji: text
                            });
                    }
                }
                ImagePick {
                    visible: root.cur.icon === "image"
                    value: root.cur.image
                    placeholder: I18n.t("tagImageHint")
                    onPicked: path => Tags.edit({
                            image: path
                        })
                }
            }
        }
        SettingRow {
            index: 8
            baseDelay: root.baseDelay
            label: I18n.t("tagSize")
            desc: I18n.t("tagSizeDesc")
            AmountSlider {
                from: 70
                to: 160
                step: 5
                value: root.cur.size
                onMoved: v => Tags.edit({
                        size: v
                    })
            }
        }
        Fold {
            SettingRow {
                index: 9
                baseDelay: root.baseDelay
                label: I18n.t("tagInk")
                desc: I18n.t("tagInkDesc")
                Row {
                    spacing: Theme.s3
                    Btn {
                        ends: false
                        anchors.verticalCenter: parent.verticalCenter
                        text: I18n.t("tagCaps")
                        primary: root.cur.caps
                        onClicked: Tags.edit({
                            caps: !root.cur.caps
                        })
                    }
                    HuePick {
                        anchors.verticalCenter: parent.verticalCenter
                        value: root.cur.ink !== "" ? root.cur.ink : "#ffffff"
                        onPicked: hex => Tags.edit({
                                ink: hex
                            })
                    }
                    Btn {
                        ends: false
                        visible: root.cur.ink !== ""
                        anchors.verticalCenter: parent.verticalCenter
                        text: I18n.t("tagInkWhite")
                        onClicked: Tags.edit({
                            ink: ""
                        })
                    }
                }
            }
            SettingRow {
                index: 9
                baseDelay: root.baseDelay
                label: I18n.t("tagWeight")
                desc: I18n.t("tagWeightDesc")
                Row {
                    spacing: Theme.s3
                    Seg {
                        anchors.verticalCenter: parent.verticalCenter
                        label: I18n.t("tagWeight")
                        options: ["light", "", "bold"].map(s => ({
                                    label: I18n.t("weight_" + (s !== "" ? s : "auto")),
                                    value: s
                                }))
                        current: root.cur.weight
                        onPicked: v => Tags.edit({
                                weight: v
                            })
                    }
                    Btn {
                        ends: false
                        anchors.verticalCenter: parent.verticalCenter
                        text: I18n.t("tagItalic")
                        primary: root.cur.italic
                        onClicked: Tags.edit({
                            italic: !root.cur.italic
                        })
                    }
                }
            }
            SettingRow {
                index: 9
                baseDelay: root.baseDelay
                label: I18n.t("tagSpread")
                desc: I18n.t("tagSpreadDesc")
                AmountSlider {
                    value: root.cur.spread
                    onMoved: v => Tags.edit({
                            spread: v
                        })
                }
            }
        }
    }

    // ── Its effects: a click turns one on or off. The one last turned on
    // has its sliders out; any other that is on shows them when named above.
    Column {
        visible: root.tab === "fx"
        width: root.width
        Head {
            text: root.lit.length > 0 ? I18n.t("tagFxOn") : I18n.t("tagFxNone")
        }
        Flow {
            visible: root.lit.length > 0
            x: Theme.s5
            width: root.width - 2 * Theme.s5
            bottomPadding: 8
            spacing: 8
            Repeater {
                model: root.lit
                Btn {
                    required property string modelData
                    ends: false
                    text: I18n.t("fx_" + modelData)
                    primary: root.fxNow === modelData
                    onClicked: root.fx = modelData
                }
            }
        }
        Item {
            id: fxRow
            // Kept under the pointer when pressed (SettingsPage.qml, rowAt).
            readonly property string key: ""
            readonly property string one: root.fxNow
            readonly property var f: root.cur.fx?.[fxRow.one] ?? Tags.fx(false)
            property bool picking: false
            visible: fxRow.one !== ""
            width: root.width
            height: line.height + (fxRow.picking ? hue.height + Theme.s2 : 0) + Theme.s4
        Row {
            id: line
            x: Theme.s5
            height: 40
            spacing: Theme.s3

            Column {
                anchors.verticalCenter: parent.verticalCenter
                width: 232
                Txt {
                    text: I18n.t("fx_" + fxRow.one)
                    color: fxRow.f.on ? Theme.text1 : Theme.text2
                }
                Txt {
                    width: parent.width
                    elide: Text.ElideRight
                    text: I18n.t("fx_" + fxRow.one + "Desc")
                    font.pixelSize: 11
                    color: Theme.text3
                }
            }
            Txt {
                anchors.verticalCenter: parent.verticalCenter
                text: I18n.t("tagSpeed")
                font.pixelSize: Theme.fsSmall
                color: Theme.text3
            }
            Slider {
                wheels: false
                anchors.verticalCenter: parent.verticalCenter
                width: 112
                from: 25
                to: 300
                step: 5
                value: fxRow.f.speed ?? 100
                label: I18n.t("tagSpeed")
                muted: !fxRow.f.on
                onMoved: v => Tags.editFx(fxRow.one, {
                        speed: v
                    })
            }
            Txt {
                anchors.verticalCenter: parent.verticalCenter
                text: I18n.t("tagAmount")
                font.pixelSize: Theme.fsSmall
                color: Theme.text3
            }
            Slider {
                wheels: false
                anchors.verticalCenter: parent.verticalCenter
                width: 112
                from: 0
                to: 100
                value: fxRow.f.amount ?? 70
                label: I18n.t("tagAmount")
                muted: !fxRow.f.on
                onMoved: v => Tags.editFx(fxRow.one, {
                        amount: v
                    })
            }
            // Its colour: the tag's own unless one is chosen.
            Rectangle {
                visible: !["wave", "hop", "typing"].includes(fxRow.one)
                anchors.verticalCenter: parent.verticalCenter
                width: 22
                height: 22
                radius: 11
                color: (fxRow.f.color ?? "") !== "" ? fxRow.f.color : "transparent"
                border.width: 1
                border.color: swatchMouse.containsMouse ? Theme.hoverEdge : Theme.hairline
                Txt {
                    visible: (fxRow.f.color ?? "") === ""
                    anchors.centerIn: parent
                    text: "A"
                    font.pixelSize: 10
                    color: Theme.text3
                }
                MouseArea {
                    id: swatchMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: fxRow.picking = !fxRow.picking
                }
            }
        }
        Row {
            id: hue
            visible: fxRow.picking
            x: Theme.s5 + 44
            y: line.height
            spacing: Theme.s3
            HuePick {
                value: (fxRow.f.color ?? "") !== "" ? fxRow.f.color : "#9be7eb"
                onPicked: hex => Tags.editFx(fxRow.one, {
                        color: hex
                    })
            }
            Btn {
                ends: false
                text: I18n.t("tagColorAuto")
                onClicked: {
                    Tags.editFx(fxRow.one, {
                        color: ""
                    });
                    fxRow.picking = false;
                }
            }
        }
        }
        Hint {
            text: I18n.t("tagFxHint")
        }
        Repeater {
            model: [Theme.ryoku ? 0 : 1, 2, 3]
            FxShelf {
                required property int modelData
                of: Tags.effectGroups[modelData]
            }
        }
        Fold {
            more: I18n.t("tagOther")
            FxShelf {
                of: Tags.effectGroups[Theme.ryoku ? 1 : 0]
            }
        }
    }

    // Templates in a row, all alive.
    component Shelf: Flow {
        id: shelf
        property var of: []
        property bool own: false
        x: Theme.s5
        width: root.width - 2 * Theme.s5
        bottomPadding: 10
        spacing: 14
        Repeater {
            model: shelf.of
            Chip {
                required property var modelData
                design: modelData
                alive: root.tab === "look"
                label: shelf.own ? I18n.t("tagYours") : ""
                onPicked: {
                    Tags.addFrom(modelData);
                    if (shelf.own)
                        root.wordsAsked();
                }
            }
        }
    }
    // Effects, each shown on this very tag.
    component FxShelf: Column {
        id: fxs
        property var of: null
        width: root.width
        Head {
            text: I18n.t(fxs.of.key)
            font.pixelSize: Theme.fsSmall
            color: Theme.gold
        }
        Flow {
            x: Theme.s5
            width: root.width - 2 * Theme.s5
            spacing: 8
            Repeater {
                model: fxs.of.list
                Chip {
                    required property string modelData
                    design: root.sample({
                        text: I18n.t("fx_" + modelData),
                        scene: "none",
                        frame: "none",
                        fx: {
                            [modelData]: Tags.fx(true, 100, 85)
                        }
                    })
                    chosen: root.lit.includes(modelData)
                    onPicked: {
                        root.fx = modelData;
                        Tags.editFx(modelData, {
                            on: !chosen
                        });
                    }
                }
            }
        }
    }

    // A tag to pick: still, framed when it is the one in use.
    component Chip: Item {
        id: chip
        // Kept under the pointer when pressed (SettingsPage.qml, rowAt).
        readonly property string key: ""
        // One of yours, with other words on it if any are given.
        property var of: null
        property string words: ""
        readonly property string one: chip.of?.id ?? ""
        onOneChanged: cross.armed = false
        property var design: !chip.of ? null : chip.words === "" ? root.small(chip.of) : Object.assign(root.small(chip.of), {
            text: chip.words
        })
        property bool chosen: false
        property string label: ""
        property bool alive: false
        // One of yours: a small cross, pressed twice, takes it away.
        property bool removable: false
        signal removed
        signal picked

        width: tag.implicitWidth + 16
        height: tag.implicitHeight + 16

        Rectangle {
            anchors.fill: parent
            radius: Theme.rBtn
            color: "transparent"
            border.width: 2
            border.color: chip.chosen ? Theme.khaki : (chipMouse.containsMouse ? Theme.hoverEdge : "transparent")
        }
        OnPage {
            id: eye
        }
        TitleTag {
            id: tag
            visible: eye.seen
            anchors.centerIn: parent
            design: chip.design
            tone: Settings.o.tagTone
            text: chip.label !== "" ? chip.label : Profile.titleTag
            animate: chip.alive || chipMouse.containsMouse
        }
        MouseArea {
            id: chipMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: chip.picked()
        }
        Rectangle {
            id: cross
            property bool armed: false
            visible: chip.removable && eye.seen
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: -4
            width: cross.armed ? sure.implicitWidth + 16 : 20
            height: 20
            radius: 10
            color: cross.armed ? Theme.badge : Theme.deepest
            border.width: 1
            border.color: crossMouse.containsMouse ? Theme.hoverEdge : Theme.hairlineStrong
            opacity: cross.armed || crossMouse.containsMouse || chipMouse.containsMouse ? 1 : 0.55
            Icon {
                visible: !cross.armed
                anchors.centerIn: parent
                name: "x"
                size: 11
                color: Theme.text2
            }
            Txt {
                id: sure
                visible: cross.armed
                anchors.centerIn: parent
                text: I18n.t("confirm")
                font.pixelSize: 11
                color: "white"
            }
            MouseArea {
                id: crossMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                Accessible.role: Accessible.Button
                Accessible.name: I18n.t("tagDelete")
                onExited: cross.armed = false
                onClicked: {
                    if (cross.armed)
                        chip.removed();
                    else
                        cross.armed = true;
                }
            }
        }
    }

    // What few need stays folded under one word.
    component Fold: Column {
        id: fold
        property bool open: false
        property string more: I18n.t("tagMore")
        property string less: I18n.t("tagLess")
        default property alias inside: kept.data
        width: root.width
        Item {
            width: root.width
            height: 52
            Btn {
                x: Theme.s5
                anchors.verticalCenter: parent.verticalCenter
                ends: false
                text: fold.open ? fold.less : fold.more
                onClicked: fold.open = !fold.open
            }
        }
        Column {
            id: kept
            visible: fold.open
            width: root.width
        }
    }
    component Head: Txt {
        x: Theme.s5
        width: root.width - 2 * Theme.s5
        topPadding: Theme.s3
        bottomPadding: Theme.s2
        wrapMode: Text.WordWrap
        weight: Font.Medium
    }
    component Hint: Txt {
        x: Theme.s5
        width: root.width - 2 * Theme.s5
        bottomPadding: Theme.s2
        wrapMode: Text.WordWrap
        font.pixelSize: Theme.fsSmall
        color: Theme.text3
    }
}
