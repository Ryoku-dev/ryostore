pragma ComponentBehavior: Bound

import QtQuick
import "../common"
import "../panels"
import "../services"

// The frame workshop (Settings → Identity → Frame): the classic frame, your
// frames and the templates to start from; then everything about the one in
// use: its style, the shapes of the banner and the portrait, colours, width,
// size, glow, stones, speed and whether it follows the sound. The classic
// cannot be changed: a template makes a frame of your own (Frames.addFrom),
// and going back to the classic is always one click.
Column {
    id: root

    property real baseDelay: 0
    readonly property var cur: Frames.current

    width: parent ? parent.width : 800
    spacing: 0

    Column {
        x: Theme.s5
        width: root.width - 2 * Theme.s5
        topPadding: Theme.s4
        bottomPadding: Theme.s4
        spacing: Theme.s2

        Txt {
            text: I18n.t("frameMine")
            weight: Font.Medium
        }
        Flow {
            width: parent.width
            spacing: 12

            Thumb {
                design: null
                chosen: !Frames.current
                label: I18n.t("frameClassic")
                onPicked: Frames.select("")
            }
            Repeater {
                model: Frames.saved
                Thumb {
                    required property var modelData
                    design: Frames.make(modelData)
                    chosen: Settings.o.frameCurrent === modelData.id
                    label: I18n.t("frame_" + design.style)
                    onPicked: Frames.select(modelData.id)
                }
            }
        }
        Txt {
            topPadding: Theme.s2
            text: I18n.t("frameTemplates")
            weight: Font.Medium
        }
        Txt {
            width: parent.width
            wrapMode: Text.WordWrap
            text: I18n.t("frameTemplatesDesc")
            font.pixelSize: Theme.fsSmall
            color: Theme.text3
        }
        Flow {
            width: parent.width
            spacing: 12

            Repeater {
                model: Frames.templates
                Thumb {
                    required property var modelData
                    design: modelData
                    label: I18n.t("frame_" + modelData.style)
                    onPicked: Frames.addFrom(modelData)
                }
            }
        }
    }

    // ── The one in use, unless it is the classic.
    Loader {
        width: root.width
        active: !!root.cur
        visible: active
        sourceComponent: Column {
            id: own
            readonly property var d: root.cur ?? Frames.templates[0]

            Rule {
                width: own.width
            }
            // The frame, live, right above what changes it.
            Rectangle {
                x: Theme.s4
                width: own.width - 2 * Theme.s4
                height: 318
                radius: Theme.rBtn
                color: Theme.alpha(Theme.deepest, 0.5)
                border.width: 1
                border.color: Theme.hairline

                Txt {
                    x: Theme.s4
                    y: Theme.s3
                    text: I18n.t("frameLive")
                    font.pixelSize: 10
                    font.letterSpacing: 1.2
                    color: Theme.text3
                }
                OnPage {
                    id: archEye
                }
                ProfileArch {
                    visible: archEye.seen
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 42
                }
            }
            SettingRow {
                index: 0
                baseDelay: root.baseDelay
                label: I18n.t("frameStyle")
                desc: I18n.t("frameStyleDesc")
                Stepper {
                    label: I18n.t("frameStyle")
                    options: Frames.styles.map(s => ({
                                label: I18n.t("frame_" + s),
                                value: s
                            }))
                    current: own.d.style
                    onPicked: v => Frames.edit({
                            style: v
                        })
                }
            }
            SettingRow {
                index: 1
                baseDelay: root.baseDelay
                label: I18n.t("frameBanner")
                desc: I18n.t("frameBannerDesc")
                Seg {
                    label: I18n.t("frameBanner")
                    options: Frames.bannerShapes.map(s => ({
                                label: I18n.t("banner_" + s),
                                value: s
                            }))
                    current: own.d.banner
                    onPicked: v => Frames.edit({
                            banner: v
                        })
                }
            }
            SettingRow {
                index: 2
                baseDelay: root.baseDelay
                label: I18n.t("frameAvatar")
                desc: I18n.t("frameAvatarDesc")
                Seg {
                    label: I18n.t("frameAvatar")
                    options: Frames.avatarShapes.map(s => ({
                                label: I18n.t("avatar_" + s),
                                value: s
                            }))
                    current: own.d.avatar
                    onPicked: v => Frames.edit({
                            avatar: v
                        })
                }
            }
            SettingRow {
                index: 3
                baseDelay: root.baseDelay
                label: I18n.t("tagColors")
                desc: I18n.t("tagColorsDesc")
                Row {
                    spacing: 8
                    Repeater {
                        model: Tags.toneNames.concat(["custom", "wallpaper"])
                        ToneSwatch {
                            required property string modelData
                            of: own.d
                            tone: modelData
                            chosen: own.d.tone === modelData
                            onPicked: Frames.edit({
                                    tone: modelData
                                })
                        }
                    }
                }
            }
            SettingRow {
                visible: own.d.tone === "custom"
                index: 4
                baseDelay: root.baseDelay
                label: I18n.t("frameDeep")
                desc: I18n.t("frameDeepDesc")
                HuePick {
                    value: own.d.deep
                    onPicked: hex => Frames.edit({
                            deep: hex
                        })
                }
            }
            SettingRow {
                visible: own.d.tone === "custom"
                index: 4
                baseDelay: root.baseDelay
                label: I18n.t("frameLight")
                desc: I18n.t("frameLightDesc")
                HuePick {
                    value: own.d.light
                    onPicked: hex => Frames.edit({
                            light: hex
                        })
                }
            }
            Repeater {
                model: ["size", "width", "glow", "gems", "speed"]
                SettingRow {
                    id: knob
                    required property string modelData
                    baseDelay: root.baseDelay
                    index: 5
                    label: I18n.t("frame_" + knob.modelData)
                    desc: I18n.t("frame_" + knob.modelData + "Desc")
                    AmountSlider {
                        from: knob.modelData === "speed" ? 20 : 0
                        to: knob.modelData === "speed" ? 300 : 100
                        step: 5
                        value: own.d[knob.modelData] ?? 0
                        onMoved: v => Frames.edit({
                                [knob.modelData]: v
                            })
                    }
                }
            }
            SettingRow {
                index: 6
                baseDelay: root.baseDelay
                label: I18n.t("frameMusic")
                desc: I18n.t("frameMusicDesc")
                Seg {
                    label: I18n.t("frameMusic")
                    options: [true, false].map(v => ({
                                label: I18n.t(v ? "on" : "off"),
                                value: v
                            }))
                    current: own.d.music
                    onPicked: v => Frames.edit({
                            music: v
                        })
                }
            }
            // Copy or remove it.
            Row {
                x: Theme.s5
                topPadding: Theme.s3
                bottomPadding: Theme.s4
                spacing: Theme.s2

                Btn {
                    ends: false
                    text: I18n.t("tagDuplicate")
                    onClicked: Frames.addFrom(own.d)
                }
                Btn {
                    ends: false
                    id: del
                    property string asked: ""
                    readonly property bool armed: del.asked !== "" && del.asked === String(own.d?.id ?? "")
                    Timer {
                        interval: 5000
                        running: del.armed
                        onTriggered: del.asked = ""
                    }
                    text: del.armed ? I18n.t("confirm") : I18n.t("frameDelete")
                    primary: del.armed
                    onClicked: {
                        if (del.armed)
                            Frames.remove(own.d.id);
                        else
                            del.asked = String(own.d?.id ?? "");
                    }
                }
            }
        }
    }

    // A frame to pick, small: still until the pointer is on it.
    component Thumb: Item {
        id: thumb
        property var design: null
        property bool chosen: false
        property string label: ""
        signal picked

        width: 104
        height: 142

        Rectangle {
            anchors.fill: parent
            radius: Theme.rBtn
            color: Theme.alpha(Theme.deepest, 0.5)
            border.width: thumb.chosen ? 2 : 1
            border.color: thumb.chosen ? Theme.khaki : (mouse.containsMouse ? Theme.hoverEdge : Theme.hairline)
        }
        OnPage {
            id: thumbEye
        }
        ProfileArch {
            visible: thumbEye.seen
            x: (thumb.width - width * scale) / 2
            y: 17
            scale: 0.4
            transformOrigin: Item.TopLeft
            design: thumb.design
            bannerUrl: ""
            play: mouse.containsMouse
        }
        Txt {
            anchors.horizontalCenter: parent.horizontalCenter
            y: thumb.height - height - 6
            text: thumb.label
            font.pixelSize: 11
            color: thumb.chosen ? Theme.select : Theme.text2
        }
        MouseArea {
            id: mouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: thumb.picked()
        }
    }
}
