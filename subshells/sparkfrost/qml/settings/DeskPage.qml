pragma ComponentBehavior: Bound

import QtQuick
import "../common"
import "../services"
import "../desktop"

// Settings → On screen: what stands on the desktop, and the player that comes
// over everything. All of it is off until turned on here.
SettingsPage {
    id: root

    property real rowDelay: 0
    pageKey: "desk"
    title: I18n.t("tab_desk")
    desc: I18n.t("deskPageDesc")
    kana: "机"

    function flip(list, key, on) {
        const rest = Array.from(list).filter(k => k !== key);
        return on ? rest.concat([key]) : rest;
    }
    readonly property var hours: Array.from({
        length: 24
    }, (x, h) => ({
                value: h,
                label: I18n.time(new Date(2000, 0, 1, h, 0), false)
            }))

    SettingsSection {
        key: "secDesk"

        // Each one as it is, small: a press puts it on the desktop.
        DeskCards {
            width: parent.width
        }
        SettingRow {
            off: !Settings.o.wgClock
            index: 0
            baseDelay: root.rowDelay
            key: "wgClockShape"
            desc: I18n.t("wgClockShapeDesc")
            ClockShapes {}
        }
        SettingRow {
            index: 1
            baseDelay: root.rowDelay
            key: "wgSize"
            desc: I18n.t("wgSizeDesc")
            ValueSlider {
                from: 70
                to: 160
                step: 5
                value: Settings.o.wgSize
                unit: "%"
                label: I18n.t("wgSize")
                onMoved: v => Settings.o.wgSize = v
            }
        }
        SettingRow {
            index: 2
            baseDelay: root.rowDelay
            last: true
            key: "wgHome"
            desc: I18n.t("wgHomeDesc")
            Btn {
                ends: false
                enabledState: Settings.o.wgClockAt !== "" || Settings.o.wgGitAt !== "" || Settings.o.wgNewsAt !== "" || Settings.o.wgMeAt !== ""
                text: I18n.t("wgHomeDo")
                onClicked: {
                    Settings.o.wgClockAt = "";
                    Settings.o.wgGitAt = "";
                    Settings.o.wgNewsAt = "";
                    Settings.o.wgMeAt = "";
                }
            }
        }
    }

    SettingsSection {
        key: "secMe"

        SettingRow {
            index: 0
            baseDelay: root.rowDelay
            key: "meBanner"
            desc: I18n.t("meBannerDesc")
            ImagePick {
                value: Settings.o.meBanner
                placeholder: I18n.t("meBannerHint")
                onPicked: path => Settings.o.meBanner = path.trim()
            }
        }
        SettingRow {
            off: Settings.o.meBanner === "" && Settings.o.banner === ""
            index: 1
            baseDelay: root.rowDelay
            key: "meBannerY"
            desc: I18n.t("meBannerYDesc")
            ValueSlider {
                from: 0
                to: 100
                step: 5
                value: Settings.o.meBannerY
                unit: "%"
                label: I18n.t("meBannerY")
                onMoved: v => Settings.o.meBannerY = v
            }
        }
        SettingRow {
            index: 2
            baseDelay: root.rowDelay
            key: "meFirst"
            desc: I18n.t("meFirstDesc")
            Seg {
                label: I18n.t("meFirst")
                options: [["notes", I18n.t("me_notes")], ["news", I18n.t("me_news")], ["git", "GitHub"], ["sites", I18n.t("me_sites")], ["last", I18n.t("meLast")]].map(o => ({
                            label: o[1],
                            value: o[0]
                        }))
                current: Settings.o.meFirst
                onPicked: v => Settings.o.meFirst = v
            }
        }
        SettingRow {
            index: 3
            baseDelay: root.rowDelay
            last: true
            key: "meFrame"
            desc: I18n.t("meFrameDesc")
            GitFrames {
                key: "meFrame"
            }
        }
    }

    SettingsSection {
        key: "secGit"

        SettingRow {
            index: 0
            baseDelay: root.rowDelay
            key: "ghName"
            desc: GitHub.way === "gh" ? I18n.t("ghByGh").replace("%1", GitHub.login) : I18n.t("ghNameDesc")
            Column {
                spacing: 10
                GitHubLink {
                    visible: GitHub.way !== "gh"
                    bare: true
                    width: 330
                }
                Row {
                    anchors.horizontalCenter: parent.horizontalCenter
                    spacing: 8
                    Field {
                        id: who
                        secret: true
                        width: 190
                        visible: GitHub.way !== "gh"
                        text: Settings.o.ghName
                        placeholderText: I18n.t("ghNameHint")
                        onAccepted: Settings.o.ghName = who.text.trim()
                        onActiveFocusChanged: if (!who.activeFocus)
                            Settings.o.ghName = who.text.trim()
                    }
                    Btn {
                        ends: false
                        enabledState: GitHub.wanted && !GitHub.busy
                        text: I18n.t(GitHub.busy ? "ghReadingShort" : "ghAgain")
                        onClicked: GitHub.refresh()
                    }
                }
            }
        }
        SettingRow {
            index: 1
            baseDelay: root.rowDelay
            key: "ghPic"
            desc: I18n.t("ghPicDesc")
            ImagePick {
                value: Settings.o.ghPic
                placeholder: I18n.t("ghPicHint")
                onPicked: path => Settings.o.ghPic = path.trim()
            }
        }
        SettingRow {
            index: 2
            baseDelay: root.rowDelay
            last: true
            key: "ghFrame"
            desc: I18n.t("ghFrameDesc")
            GitFrames {}
        }
    }

    SettingsSection {
        key: "secNews"

        SettingRow {
            index: 0
            baseDelay: root.rowDelay
            key: "newsFrom"
            desc: I18n.t("newsFromDesc")
            Flow {
                width: 300
                spacing: 6
                layoutDirection: Qt.RightToLeft
                Repeater {
                    model: News.feeds
                    delegate: Btn {
                        required property var modelData
                        readonly property bool kept: Array.from(Settings.o.newsFrom).includes(modelData.id)
                        ends: false
                        text: modelData.name
                        selected: kept
                        onClicked: Settings.o.newsFrom = root.flip(Settings.o.newsFrom, modelData.id, !kept)
                    }
                }
            }
        }
        SettingRow {
            index: 1
            baseDelay: root.rowDelay
            key: "newsOwn"
            desc: I18n.t("newsOwnDesc")
            Column {
                spacing: 6
                Repeater {
                    model: Settings.o.newsOwn
                    delegate: Row {
                        id: own
                        required property string modelData
                        required property int index
                        spacing: 6
                        Txt {
                            anchors.verticalCenter: parent.verticalCenter
                            width: 300
                            horizontalAlignment: Text.AlignRight
                            elide: Text.ElideMiddle
                            text: own.modelData.replace(/^https:\/\//, "")
                            color: Theme.text2
                        }
                        IconBtn {
                            icon: "trash"
                            iconSize: 16
                            label: I18n.t("remove")
                            onClicked: Settings.o.newsOwn = Array.from(Settings.o.newsOwn).filter((u, i) => i !== own.index)
                        }
                    }
                }
                Row {
                    visible: News.sites.length < News.mostSites
                    spacing: 6
                    Field {
                        id: address
                        width: 250
                        placeholderText: "https://…"
                        onAccepted: adding.clicked()
                    }
                    Btn {
                        id: adding
                        ends: false
                        enabledState: News.valid(address.text)
                        text: I18n.t("add")
                        onClicked: {
                            if (News.addSite(address.text) !== "")
                                address.text = "";
                        }
                    }
                }
            }
        }
        SettingRow {
            index: 2
            baseDelay: root.rowDelay
            key: "newsWords"
            desc: I18n.t("newsWordsDesc")
            Column {
                spacing: 6
                Flow {
                    width: 300
                    spacing: 6
                    layoutDirection: Qt.RightToLeft
                    Repeater {
                        model: Settings.o.newsWords
                        delegate: Btn {
                            required property string modelData
                            ends: false
                            icon: "close"
                            text: modelData
                            Accessible.name: I18n.t("remove") + " " + modelData
                            onClicked: News.dropWord(modelData)
                        }
                    }
                }
                Row {
                    anchors.right: parent.right
                    spacing: 6
                    Field {
                        id: word
                        width: 250
                        placeholderText: I18n.t("nwWordField")
                        onAccepted: wording.clicked()
                    }
                    Btn {
                        id: wording
                        ends: false
                        enabledState: word.text.trim().length > 1
                        text: I18n.t("add")
                        onClicked: {
                            News.addWord(word.text);
                            word.text = "";
                        }
                    }
                }
            }
        }
        SettingRow {
            index: 3
            baseDelay: root.rowDelay
            last: true
            key: "newsPics"
            desc: I18n.t("newsPicsDesc")
            OnOff {
                current: Settings.o.newsPics
                onPicked: v => Settings.o.newsPics = v
            }
        }
    }

    // What to be told of, how loudly and when.
    SettingsSection {
        key: "secHeed"

        SettingRow {
            index: 0
            baseDelay: root.rowDelay
            key: "ntOn"
            desc: I18n.t("ntOnDesc")
            Row {
                spacing: 10
                Btn {
                    ends: false
                    anchors.verticalCenter: parent.verticalCenter
                    visible: Settings.o.ntOn
                    text: I18n.t("ntTry")
                    onClicked: Alerts.sample()
                }
                OnOff {
                    current: Settings.o.ntOn
                    onPicked: v => Settings.o.ntOn = v
                }
            }
        }
        AlertKinds {
            x: 20
            width: parent.width - 40
            visible: Settings.o.ntOn
        }
        SettingRow {
            off: !Settings.o.ntOn
            index: 1
            baseDelay: root.rowDelay
            key: "ntWhen"
            desc: I18n.t("ntWhenDesc")
            Column {
                spacing: 8
                Seg {
                    anchors.right: parent.right
                    label: I18n.t("ntWhen")
                    options: ["always", "hours"].map(k => ({
                                label: I18n.t("ntWhen_" + k),
                                value: k
                            }))
                    current: Settings.o.ntWhen
                    onPicked: v => Settings.o.ntWhen = v
                }
                Row {
                    visible: Settings.o.ntWhen === "hours"
                    anchors.right: parent.right
                    spacing: 8
                    Stepper {
                        width: 130
                        label: I18n.t("ntFrom")
                        options: root.hours
                        current: Settings.o.ntFrom
                        onPicked: v => Settings.o.ntFrom = v
                    }
                    Txt {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "–"
                        color: Theme.text2
                    }
                    Stepper {
                        width: 130
                        label: I18n.t("ntTo")
                        options: root.hours
                        current: Settings.o.ntTo
                        onPicked: v => Settings.o.ntTo = v
                    }
                }
                WeekDays {
                    visible: Settings.o.ntWhen === "hours"
                    anchors.right: parent.right
                    days: Array.from(Settings.o.ntDays).map(Number)
                    onPicked: days => Settings.o.ntDays = days.sort().join("")
                }
            }
        }
        SettingRow {
            off: !Settings.o.ntOn
            index: 2
            baseDelay: root.rowDelay
            key: "ntSound"
            desc: I18n.t("ntSoundDesc")
            SoundPick {
                label: I18n.t("ntSound")
                value: Settings.o.ntSound
                volume: Settings.o.ntVolume
                onPicked: v => Settings.o.ntSound = v
            }
        }
        SettingRow {
            off: !Settings.o.ntOn
            index: 3
            baseDelay: root.rowDelay
            key: "ntVolume"
            ValueSlider {
                from: 10
                to: 100
                step: 5
                value: Settings.o.ntVolume
                unit: "%"
                label: I18n.t("ntVolume")
                onMoved: v => Settings.o.ntVolume = v
            }
        }
        SettingRow {
            off: !Settings.o.ntOn
            index: 4
            baseDelay: root.rowDelay
            last: true
            key: "ntEvery"
            desc: I18n.t("ntEveryDesc")
            Seg {
                label: I18n.t("ntEvery")
                options: [5, 15, 30, 60].map(n => ({
                            label: n + " min",
                            value: n
                        }))
                current: Settings.o.ntEvery
                onPicked: v => Settings.o.ntEvery = v
            }
        }
    }

    SettingsSection {
        key: "secPlayer"

        SettingRow {
            index: 0
            baseDelay: root.rowDelay
            key: "mpOn"
            desc: I18n.t("mpOnDesc")
            Row {
                spacing: 10
                Btn {
                    ends: false
                    anchors.verticalCenter: parent.verticalCenter
                    visible: Settings.o.mpOn
                    text: I18n.t("mpTry")
                    onClicked: MiniPlayer.run("toggle")
                }
                OnOff {
                    current: Settings.o.mpOn
                    onPicked: v => {
                        Settings.o.mpOn = v;
                        MiniPlayer.arm(v);
                    }
                }
            }
        }
        SettingRow {
            off: !Settings.o.mpOn
            index: 1
            baseDelay: root.rowDelay
            key: "mpButtons"
            desc: I18n.t("mpButtonsDesc")
            Row {
                spacing: 6
                Repeater {
                    model: [["shuffle", "shuffle", "shuffle"], ["loop", "repeat", "repeat"], ["volume", "volume", "mpVolume"], ["players", "app", "mpPlayers"]]
                    delegate: IconBtn {
                        id: choice
                        required property var modelData
                        readonly property bool kept: Array.from(Settings.o.mpButtons).includes(choice.modelData[0])
                        icon: choice.modelData[1]
                        label: I18n.t(choice.modelData[2])
                        active: choice.kept
                        opacity: choice.kept ? 1 : 0.45
                        onClicked: Settings.o.mpButtons = root.flip(Settings.o.mpButtons, choice.modelData[0], !choice.kept)
                    }
                }
            }
        }
        SettingRow {
            off: !Settings.o.mpOn
            index: 2
            baseDelay: root.rowDelay
            key: "mpSide"
            desc: I18n.t("mpSideDesc")
            Seg {
                label: I18n.t("mpSide")
                options: [["left", "dkLeft"], ["right", "dkRight"]].map(o => ({
                            label: I18n.t(o[1]),
                            value: o[0]
                        }))
                current: Settings.o.mpSide
                onPicked: v => Settings.o.mpSide = v
            }
        }
        SettingRow {
            off: !Settings.o.mpOn
            index: 3
            baseDelay: root.rowDelay
            key: "mpStay"
            desc: I18n.t("mpStayDesc")
            Seg {
                label: I18n.t("mpStay")
                options: [[3, "3 s"], [6, "6 s"], [12, "12 s"], [0, I18n.t("mpStays")]].map(o => ({
                            label: o[1],
                            value: o[0]
                        }))
                current: Settings.o.mpStay
                onPicked: v => Settings.o.mpStay = v
            }
        }
        SettingRow {
            off: !Settings.o.mpOn
            index: 4
            baseDelay: root.rowDelay
            key: "mpSong"
            desc: I18n.t("mpSongDesc")
            OnOff {
                current: Settings.o.mpSong
                onPicked: v => Settings.o.mpSong = v
            }
        }
        SettingRow {
            index: 5
            baseDelay: root.rowDelay
            key: "mpLink"
            desc: I18n.t("mpLinkDesc")
            Column {
                spacing: 8
                Row {
                    spacing: 10
                    Btn {
                        ends: false
                        anchors.verticalCenter: parent.verticalCenter
                        text: I18n.t("mpLinkGet")
                        onClicked: BrowserLink.prepare()
                    }
                    Txt {
                        visible: text !== ""
                        anchors.verticalCenter: parent.verticalCenter
                        text: BrowserLink.linked ? I18n.t("mpLinkOn") : BrowserLink.failed ? I18n.t("mpLinkNo") : ""
                        font.pixelSize: 12
                        color: BrowserLink.linked ? Theme.gold : Theme.text2
                    }
                }
                Txt {
                    visible: BrowserLink.ready && !BrowserLink.linked
                    width: 410
                    wrapMode: Text.WordWrap
                    elide: Text.ElideNone
                    lineHeight: 1.25
                    text: I18n.t("mpLinkSteps")
                    font.pixelSize: 12
                    color: Theme.text2
                }
            }
        }
        SettingRow {
            off: !Settings.o.mpOn
            index: 6
            baseDelay: root.rowDelay
            last: true
            key: "mpKeys"
            desc: I18n.t(MiniPlayer.binds ? "mpKeysDesc" : "mpKeysOwn")
            Column {
                spacing: 6
                Repeater {
                    model: MiniPlayer.deeds
                    delegate: KeyRow {
                        required property string modelData
                        what: modelData
                    }
                }
            }
        }
    }
}
